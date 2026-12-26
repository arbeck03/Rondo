import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';

/// The rows of Home in their usual order (board `HomeV1Full`).
/// [recentlyAdded] and those from [leftOff] on are off until they are switched
/// on in Settings, Home.
enum HomeRow {
  recentlyAdded(AppSetting.recentlyAddedHidden),
  recentReleases(AppSetting.recentReleasesHidden),
  madeForYou(AppSetting.generatedPlaylistsDisabled),
  recentlyPlayed(AppSetting.recentlyPlayedHidden),
  favourites(AppSetting.favouritesHidden),
  playlists(AppSetting.homePlaylistsHidden),
  frequentlyPlayed(AppSetting.frequentlyPlayedHidden),
  leftOff(AppSetting.leftOffHidden),
  comesBack(AppSetting.comesBackHidden),
  onTheWay(AppSetting.onTheWayHidden),
  kept(AppSetting.homeKeptHidden),
  genres(AppSetting.homeGenresHidden);

  const HomeRow(this.hidden);

  final AppSetting hidden;

  /// [stored] as an order: names it doesn't know are left out, rows it
  /// doesn't have come where they usually are.
  static List<HomeRow> parse(String stored) {
    final known = values.asNameMap();
    final order = <HomeRow>{
      for (final name in stored.split(',')) ?known[name],
    }.toList();
    for (final row in values) {
      if (order.contains(row)) continue;
      final before = values
          .take(row.index)
          .toList()
          .reversed
          .where(order.contains)
          .firstOrNull;
      order.insert(before == null ? 0 : order.indexOf(before) + 1, row);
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
  (ref, row) => !ref.watch(settingProvider(row.hidden)),
);

extension HomeRowSettings on AppSettingsNotifier {
  void showHomeRow(HomeRow row, {required bool shown}) =>
      setEnabled(row.hidden, value: !shown);

  void setHomeRowOrder(List<HomeRow> order) => setValue(
    AppSetting.homeRowOrder,
    order.map((row) => row.name).join(','),
  );
}
