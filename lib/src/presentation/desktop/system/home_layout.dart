import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The rows of Home in the boards' order, and the settings that hide them,
/// which the phone shares.
enum HomeRow {
  recentlyAdded(AppSetting.recentlyAddedHidden),
  madeForYou(AppSetting.generatedPlaylistsDisabled),
  recentReleases(AppSetting.recentReleasesHidden),
  recentlyPlayed(AppSetting.recentlyPlayedHidden),
  favourites(AppSetting.favouritesHidden),
  playlists(AppSetting.homePlaylistsHidden),
  frequentlyPlayed(AppSetting.frequentlyPlayedHidden);

  const HomeRow(this.hiddenBy);

  final AppSetting hiddenBy;

  String label(S s) => switch (this) {
    recentlyAdded => s.recentlyAdded,
    madeForYou => s.madeForYou,
    recentReleases => s.recentReleases,
    recentlyPlayed => s.recentlyPlayed,
    favourites => s.favourites,
    playlists => s.playlists,
    frequentlyPlayed => s.frequentlyPlayed,
  };
}

/// How this computer's Home is laid out: the order of its rows, and the two
/// parts at its top that the phone doesn't have.
@immutable
class HomeLayout {
  const HomeLayout({
    this.rows = HomeRow.values,
    this.drift = true,
    this.leftOff = true,
  });

  final List<HomeRow> rows;
  final bool drift;
  final bool leftOff;

  static const _rowsKey = 'desktop.homeRows';
  static const _driftKey = 'desktop.homeDrift';
  static const _leftOffKey = 'desktop.homeLeftOff';

  // ignore: prefer_constructors_over_static_methods, it reads many keys.
  static HomeLayout read(SharedPreferences prefs) {
    final byName = HomeRow.values.asNameMap();
    final saved = <HomeRow>{
      for (final name in prefs.getStringList(_rowsKey) ?? const <String>[])
        ?byName[name],
    };
    return HomeLayout(
      // A row added in a later version comes last.
      rows: [...saved, ...HomeRow.values.where((row) => !saved.contains(row))],
      drift: prefs.getBool(_driftKey) ?? true,
      leftOff: prefs.getBool(_leftOffKey) ?? true,
    );
  }
}

class HomeLayoutNotifier extends StateNotifier<HomeLayout> {
  HomeLayoutNotifier([this._prefs])
    : super(_prefs == null ? const HomeLayout() : HomeLayout.read(_prefs));

  SharedPreferences? _prefs;

  Future<void> _change(
    Future<void> Function(SharedPreferences prefs) write,
  ) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await write(prefs);
    if (mounted) state = HomeLayout.read(prefs);
  }

  /// Moves the row at [from] to [to], both counted before the move.
  Future<void> move(int from, int to) {
    final rows = [...state.rows];
    final row = rows.removeAt(from);
    rows.insert(to.clamp(0, rows.length), row);
    // Shown at once: the list must not jump back while it is written.
    state = HomeLayout(rows: rows, drift: state.drift, leftOff: state.leftOff);
    return _change(
      (prefs) => prefs.setStringList(HomeLayout._rowsKey, [
        for (final row in rows) row.name,
      ]),
    );
  }

  Future<void> setDrift({required bool value}) =>
      _change((prefs) => prefs.setBool(HomeLayout._driftKey, value));

  Future<void> setLeftOff({required bool value}) =>
      _change((prefs) => prefs.setBool(HomeLayout._leftOffKey, value));

  Future<void> reset() => _change((prefs) async {
    await prefs.remove(HomeLayout._rowsKey);
    await prefs.remove(HomeLayout._driftKey);
    await prefs.remove(HomeLayout._leftOffKey);
  });
}

/// Overridden in `desktopMain` with the preferences it already read.
final homeLayoutProvider =
    StateNotifierProvider<HomeLayoutNotifier, HomeLayout>(
      (ref) => HomeLayoutNotifier(),
    );
