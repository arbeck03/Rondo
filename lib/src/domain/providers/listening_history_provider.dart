import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/downloaded_songs_provider.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Everything played on this phone, with the albums of the library.
@immutable
class ListeningHistory {
  const ListeningHistory({this.plays = const [], this.albums = const {}});

  /// Oldest first, in the phone's time zone.
  final List<PlayedSong> plays;
  final Map<String, HistoryAlbum> albums;

  DateTime? get since => plays.firstOrNull?.at;

  ListeningJournal journal(DateTime from, DateTime to) => ListeningJournal(
    from: from,
    to: to,
    plays: plays,
    albums: albums,
  );
}

/// The time now; tests set it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The albums of the library, by id.
final libraryAlbumsProvider = FutureProvider<Map<String, HistoryAlbum>>((
  ref,
) async {
  try {
    return albumsOf(await ref.watch(librarySongsProvider.future));
  } on Object catch (error) {
    debugPrint('[History] library unavailable: $error');
    return const {};
  }
});

class ListeningHistoryNotifier extends AsyncNotifier<ListeningHistory> {
  /// Copies of played songs that are no longer in the library, read once.
  final Map<String, LibraryItem> _gone = {};

  @override
  Future<ListeningHistory> build() async {
    ref.watch(playHistoryChangedProvider);
    final database = ref.watch(playHistoryDatabaseProvider);
    final albums = await ref.watch(libraryAlbumsProvider.future);
    final byId = <String, LibraryItem>{
      for (final album in albums.values)
        for (final song in album.songs) song.id: song,
    };
    final rows = await database.playsSince(
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    final missing = {
      for (final row in rows)
        if (!byId.containsKey(row.songId) && !_gone.containsKey(row.songId))
          row.songId,
    }.toList();
    if (missing.isNotEmpty) {
      final found = <String, LibraryItem>{};
      for (var start = 0; start < missing.length; start += 400) {
        found.addAll(
          await database.playedSongsByIds(
            missing.sublist(start, math.min(missing.length, start + 400)),
          ),
        );
      }
      // A replaced file gets a new id: its plays belong to the song that is
      // there now.
      final index = LibraryIndex(byId.values);
      for (final MapEntry(key: id, value: song) in found.entries) {
        final key = index.keyOf(song);
        _gone[id] = (key == null ? null : index.songOfKey(key)) ?? song;
      }
    }
    return ListeningHistory(
      albums: albums,
      plays: [
        for (final row in rows)
          if (byId[row.songId] ?? _gone[row.songId] case final song?)
            (song: song, at: row.playedAt.toLocal()),
      ]..sort((a, b) => a.at.compareTo(b.at)),
    );
  }
}

final listeningHistoryProvider =
    AsyncNotifierProvider<ListeningHistoryNotifier, ListeningHistory>(
      ListeningHistoryNotifier.new,
    );

/// Countries where winter is in July.
const _southern = {
  'AR', 'AU', 'BO', 'BW', 'CL', 'LS', 'MG', 'MU', 'MZ', 'NA', 'NZ', 'PE', //
  'PY', 'SZ', 'UY', 'ZA', 'ZM', 'ZW',
};

/// The albums due another listen, worked out once a day and then kept.
class ComesBackNotifier extends AsyncNotifier<List<ComeBack>> {
  static const _dueKey = 'due';
  static const _withKey = 'with';

  /// How many albums that go with today's listening join the list.
  static const _withLimit = 2;

  @override
  Future<List<ComeBack>> build() async {
    final day = ref.watch(currentDayProvider);
    final userId = ref.watch(currentUserProvider.select((u) => u?.userId));
    if (userId == null) return const [];
    final key = 'comes_back.${ref.watch(currentServerIdProvider)}.$userId';
    final prefs = await ref.watch(sharedPreferencesProvider.future);

    var due = <ComeBack>[];
    var goes = <ComeBack>[];
    var known = false;
    try {
      if (jsonDecode(prefs.getString(key) ?? '{}')
          case final Map<String, dynamic> stored when stored['day'] == day) {
        due = _read(stored[_dueKey]);
        goes = _read(stored[_withKey]);
        known = true;
      }
    } on Object catch (error) {
      debugPrint('[ComesBack] stored list unreadable: $error');
    }
    if (known && goes.isNotEmpty) return _merge(due, goes);

    final history = await ref.watch(listeningHistoryProvider.future);
    if (history.plays.isEmpty) return const [];
    final now = ref.read(clockProvider)();
    final country = WidgetsBinding.instance.platformDispatcher.locale;
    final rules = ComesBackRules(
      albums: history.albums,
      plays: history.plays,
      now: now,
      southern: _southern.contains(country.countryCode),
    );
    if (!known) due = arrangeComeBacks(rules.due());
    final today = DateTime(now.year, now.month, now.day);
    goes = rules
        .goesWith([
          for (final play in history.plays)
            if (!play.at.isBefore(today)) play.song,
        ])
        .take(_withLimit)
        .toList();
    // Without the library nothing can be due: look again next time.
    if (history.albums.isNotEmpty) {
      await prefs.setString(
        key,
        jsonEncode({
          'day': day,
          _dueKey: [for (final entry in due) entry.toJson()],
          _withKey: [for (final entry in goes) entry.toJson()],
        }),
      );
    }
    return _merge(due, goes);
  }

  static List<ComeBack> _read(Object? stored) => [
    for (final entry in stored! as List)
      ComeBack.fromJson((entry as Map).cast<String, dynamic>()),
  ];

  static List<ComeBack> _merge(List<ComeBack> due, List<ComeBack> goes) {
    final shown = {for (final entry in due) entry.album.id};
    return [
      ...due,
      for (final entry in goes)
        if (shown.add(entry.album.id)) entry,
    ];
  }
}

final allComeBacksProvider =
    AsyncNotifierProvider<ComesBackNotifier, List<ComeBack>>(
      ComesBackNotifier.new,
    );

/// The albums of [ids] that are on this phone from the first song to the last.
Future<Set<String>> wholeSavedAlbums(Ref ref, Iterable<String> ids) async {
  final albums = await ref.watch(libraryAlbumsProvider.future);
  final saved = <String, int>{};
  for (final song in await ref.watch(downloadedSongsProvider.future)) {
    final id = song.item.albumId;
    if (id != null) saved[id] = (saved[id] ?? 0) + 1;
  }
  return {
    for (final id in ids)
      if ((saved[id] ?? 0) >= (albums[id]?.length ?? 1)) id,
  };
}

/// The albums due another listen; offline only the ones on this phone.
final comesBackProvider = FutureProvider<List<ComeBack>>((ref) async {
  final all = await ref.watch(allComeBacksProvider.future);
  if (all.isEmpty || !ref.watch(isOfflineProvider)) return all;
  final ids = await wholeSavedAlbums(ref, all.map((entry) => entry.album.id));
  return [
    for (final entry in all)
      if (ids.contains(entry.album.id)) entry,
  ];
});
