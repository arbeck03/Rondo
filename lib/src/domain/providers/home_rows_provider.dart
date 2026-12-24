import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';

/// The rows of Home in their usual order. Everything after [onTheWay] is off
/// until it is switched on in Settings, Home, but for [kept].
enum HomeRow {
  leftOff(AppSetting.leftOffHidden),
  comesBack(AppSetting.comesBackHidden),
  newInLibrary(AppSetting.recentlyAddedHidden),
  mixes(AppSetting.generatedPlaylistsDisabled),
  onTheWay(AppSetting.onTheWayHidden),
  kept(AppSetting.pinsEnabled, shownWhen: true),
  genres(AppSetting.homeGenresHidden),
  playlists(AppSetting.homePlaylistsHidden),
  recentlyPlayed(AppSetting.recentlyPlayedHidden),
  favourites(AppSetting.favouritesHidden),
  frequentlyPlayed(AppSetting.frequentlyPlayedHidden),
  recentReleases(AppSetting.recentReleasesHidden);

  const HomeRow(this.setting, {this.shownWhen = false});

  final AppSetting setting;

  /// What [setting] is while the row is shown.
  final bool shownWhen;

  /// [stored] as an order: names it doesn't know are left out, rows it
  /// doesn't have come where they usually are. [leftOff] is always first.
  static List<HomeRow> parse(String stored) {
    final known = values.asNameMap();
    final order = <HomeRow>{
      leftOff,
      for (final name in stored.split(',')) ?known[name],
    }.toList();
    for (final row in values) {
      if (order.contains(row)) continue;
      final before = values
          .take(row.index)
          .toList()
          .reversed
          .firstWhere(order.contains);
      order.insert(order.indexOf(before) + 1, row);
    }
    return order;
  }
}

/// Every row, shown or not, in the chosen order.
final homeRowOrderProvider = Provider<List<HomeRow>>((ref) {
  final stored = ref.watch(appSettingsProvider)[AppSetting.homeRowOrder];
  return HomeRow.parse(stored is String ? stored : '');
});

final ProviderFamily<bool, HomeRow> homeRowShownProvider = Provider.family(
  (ref, row) => ref.watch(settingProvider(row.setting)) == row.shownWhen,
);

extension HomeRowSettings on AppSettingsNotifier {
  void showHomeRow(HomeRow row, {required bool shown}) =>
      setEnabled(row.setting, value: shown == row.shownWhen);

  void setHomeRowOrder(List<HomeRow> order) => setValue(
    AppSetting.homeRowOrder,
    order.map((row) => row.name).join(','),
  );
}
