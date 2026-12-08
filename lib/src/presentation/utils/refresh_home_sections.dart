import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/providers.dart';

extension RefreshHomeSections on WidgetRef {
  void refreshHomeSections() {
    if (!read(settingProvider(AppSetting.recentlyAddedHidden))) {
      invalidate(recentlyAddedAlbumsProvider);
    }
    invalidate(homePlaylistsProvider);
    if (!read(settingProvider(AppSetting.frequentlyPlayedHidden))) {
      invalidate(frequentlyPlayedAlbumsProvider);
    }
    if (!read(settingProvider(AppSetting.recentReleasesHidden))) {
      invalidate(recentReleasesProvider);
    }
    if (!read(settingProvider(AppSetting.recentlyPlayedHidden))) {
      invalidate(recentlyPlayedAlbumsProvider);
    }
    if (!read(settingProvider(AppSetting.favouritesHidden))) {
      invalidate(favouriteAlbumsProvider);
      invalidate(favouritePlaylistsProvider);
    }
    if (!read(settingProvider(AppSetting.generatedPlaylistsDisabled))) {
      read(currentDayProvider.notifier).check();
    }
  }
}
