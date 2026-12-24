import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/downloads/download_folder.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/queue_cache_database_provider.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/downloads_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/utils/refresh_home_sections.dart';

/// The size of the songs cached ahead, read again as the cache changes.
final AutoDisposeFutureProvider<int> _cacheBytesProvider =
    FutureProvider.autoDispose<int>((ref) {
      ref.watch(forwardCacheProvider);
      return ref.read(queueCacheDatabaseProvider).totalBytes();
    });

Map<StreamQuality, String> streamQualityLabels(S s) => {
  StreamQuality.original: s.qualityOriginal,
  for (final quality in StreamQuality.values)
    if (quality != StreamQuality.original) quality: s.kbps(quality.maxBitRate!),
};

/// `D-SetConnection`: network, cache, downloads and sync. A computer has no
/// metered network to tell apart, so there is one streaming quality.
class ConnectionSection extends ConsumerWidget {
  const ConnectionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final quality = streamQualityLabels(s);
    final cacheOn = ref.watch(forwardCacheLimitProvider).isEnabled;
    final cacheBytes = ref.watch(_cacheBytesProvider).valueOrNull;
    final downloads = ref.watch(downloadedSongsProvider).valueOrNull ?? [];
    final activity = ref.watch(downloadActivityProvider);
    final root = DownloadPaths.root;
    final moving = ref.watch(downloadFolderMovingProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          label: s.network,
          note: s.streamQualityNote,
          children: [
            DeskSettingSwitch(
              setting: AppSetting.offlineModeToggle,
              title: s.showOfflineSwitch,
              subtitle: s.showOfflineSwitchHint,
            ),
            DeskEnumSetting<StreamQuality>(
              title: s.streamingQuality,
              setting: AppSetting.streamQualityWifi,
              value: streamQualityWifiProvider,
              options: quality,
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.cache,
          children: [
            DeskEnumSetting<ForwardCacheLimit>(
              title: s.cacheLimit,
              setting: AppSetting.forwardCacheLimit,
              value: forwardCacheLimitProvider,
              options: {
                ForwardCacheLimit.off: s.off,
                ForwardCacheLimit.mb500: '500 MB',
                ForwardCacheLimit.gb1: '1 GB',
                ForwardCacheLimit.gb2: '2 GB',
                ForwardCacheLimit.gb4: '4 GB',
                ForwardCacheLimit.gb8: '8 GB',
              },
            ),
            if (cacheOn)
              DeskEnumSetting<ForwardCacheWindow>(
                title: s.cacheAhead,
                setting: AppSetting.forwardCacheWindow,
                value: forwardCacheWindowProvider,
                options: {
                  for (final window in ForwardCacheWindow.values)
                    window: s.minutesShort(window.minutes),
                },
              ),
            DeskSettingsRow(
              title: s.emptyCache,
              subtitle: cacheBytes == null
                  ? null
                  : s.usedSize(downloadSize(cacheBytes)),
              trailing: DeskRowButton(
                label: s.empty,
                onPressed: cacheBytes == 0
                    ? null
                    : () => unawaited(_emptyCache(context, ref)),
              ),
            ),
            DeskSettingsRow(
              title: s.clearImageCache,
              trailing: DeskRowButton(
                label: s.clear,
                onPressed: () => unawaited(_clearImages(context)),
              ),
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.onThisComputer,
          children: [
            DeskSettingsRow(
              title: s.downloadLocation,
              subtitle: moving
                  ? s.movingDownloads
                  : root == null
                  ? null
                  : DownloadFolder.display(root),
              trailing: DeskRowButton(
                label: s.changeFolder,
                onPressed: root == null || moving
                    ? null
                    : () => unawaited(
                        changeDownloadFolder(
                          context,
                          ref,
                          bytes: downloads.fold(
                            0,
                            (sum, song) => sum + song.sizeInBytes,
                          ),
                          busy:
                              activity.jobs.isNotEmpty ||
                              activity.songs.isNotEmpty,
                        ),
                      ),
              ),
            ),
            DeskEnumSetting<StreamQuality>(
              title: s.downloadQuality,
              subtitle: s.downloadQualityHint,
              setting: AppSetting.downloadQuality,
              value: downloadQualityProvider,
              options: quality,
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.sync,
          children: [
            DeskEnumSetting<ContentUpdateInterval>(
              title: s.contentUpdateInterval,
              subtitle: s.contentUpdateIntervalHint,
              setting: AppSetting.contentUpdateInterval,
              value: contentUpdateIntervalProvider,
              options: {
                ContentUpdateInterval.min1: s.minutesLong(1),
                ContentUpdateInterval.min5: s.minutesLong(5),
                ContentUpdateInterval.min15: s.minutesLong(15),
                ContentUpdateInterval.min30: s.minutesLong(30),
                ContentUpdateInterval.never: s.never,
              },
            ),
            const DeskSettingSwitch(
              setting: AppSetting.queueSync,
              title: 'Continue on another device',
              subtitle:
                  'Saves what you play on your server. Rondo on your other '
                  'devices offers to go on from there.',
            ),
            const DeskSettingSwitch(
              setting: AppSetting.keepLikes,
              title: 'Keep likes when files are replaced',
              subtitle:
                  'When a better file takes the place of a song on your '
                  'server, the new one gets your like.',
            ),
            DeskSettingsRow(
              title: s.refreshNow,
              trailing: DeskRowButton(
                label: s.refresh,
                onPressed: () {
                  ref.refreshHomeSections();
                  showDeskToast(context, s.homeRefreshed);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _emptyCache(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    final confirmed = await confirmDesk(
      context,
      title: s.emptyCacheQuestion,
      message: s.emptyCacheMessage,
      confirmLabel: s.empty,
      cancelLabel: s.cancel,
    );
    if (!confirmed) return;
    await ref.read(forwardCacheProvider.notifier).purge();
    if (context.mounted) showDeskToast(context, s.cacheEmptied);
  }

  Future<void> _clearImages(BuildContext context) async {
    final s = S.of(context);
    final confirmed = await confirmDesk(
      context,
      title: s.clearImageCacheQuestion,
      message: s.clearImageCacheMessage,
      confirmLabel: s.clear,
      cancelLabel: s.cancel,
    );
    if (!confirmed) return;
    await ArtworkCache.instance.emptyCache();
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    if (context.mounted) showDeskToast(context, s.imageCacheCleared);
  }
}
