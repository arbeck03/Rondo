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
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/downloads_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/storage_bar.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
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

/// How songs sound over the network, what is kept here, and how often Rondo
/// looks at the server. A computer has no metered network to tell apart, so
/// there is one streaming quality.
class QualitySection extends ConsumerWidget {
  const QualitySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final quality = streamQualityLabels(s);
    final cacheOn = ref.watch(forwardCacheLimitProvider).isEnabled;
    final cacheBytes = ref.watch(_cacheBytesProvider).valueOrNull;
    final downloads = ref.watch(downloadedSongsProvider).valueOrNull ?? [];
    final activity = ref.watch(downloadActivityProvider);
    final root = DownloadPaths.root;
    final moving = ref.watch(downloadFolderMovingProvider);
    final saved = downloads.fold(0, (sum, song) => sum + song.sizeInBytes);
    final cached = cacheBytes ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          note: s.streamQualityNote,
          children: [
            DeskEnumSetting<StreamQuality>(
              title: s.streamingQuality,
              setting: AppSetting.streamQualityWifi,
              value: streamQualityWifiProvider,
              options: quality,
            ),
            DeskEnumSetting<StreamQuality>(
              title: s.savedSongs,
              subtitle: s.downloadQualityHint,
              setting: AppSetting.downloadQuality,
              value: downloadQualityProvider,
              options: quality,
            ),
            DeskEnumSetting<ForwardCacheLimit>(
              title: s.nextSongsReady,
              subtitle: s.nextSongsReadyHint,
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
            DeskSettingSwitch(
              setting: AppSetting.offlineModeToggle,
              title: s.showOfflineSwitch,
              subtitle: s.showOfflineSwitchHint,
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.storage,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.usedSize(downloadSize(saved + cached)),
                    style: DeskText.playing.copyWith(color: palette.text),
                  ),
                  const SizedBox(height: 14),
                  DeskStorageBar(parts: [saved, cached]),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 22,
                    runSpacing: 6,
                    children: [
                      DeskStorageLegend(
                        index: 0,
                        label: s.savedSongs,
                        bytes: saved,
                      ),
                      if (cached > 0)
                        DeskStorageLegend(
                          index: 1,
                          label: s.nextSongsShort,
                          bytes: cached,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            DeskSettingsRow(
              title: s.keepItIn,
              subtitle: moving
                  ? s.movingDownloads
                  : root == null
                  ? null
                  : DownloadFolder.display(root),
              trailing: DeskRowButton(
                label: s.changeFolder,
                icon: DeskIcons.folder,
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
            DeskSettingsRow(
              title: s.nextSongsShort,
              subtitle: cacheBytes == null
                  ? null
                  : cacheBytes == 0
                  ? s.nothingKeptYet
                  : s.usedSize(downloadSize(cacheBytes)),
              trailing: DeskRowButton(
                label: s.clear,
                onPressed: cacheBytes == 0
                    ? null
                    : () => unawaited(_emptyCache(context, ref)),
              ),
            ),
            DeskSettingsRow(
              title: s.covers,
              subtitle: s.coversLoadAgain,
              trailing: DeskRowButton(
                label: s.clear,
                onPressed: () => unawaited(_clearImages(context)),
              ),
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
            DeskSettingSwitch(
              setting: AppSetting.queueSync,
              title: s.continueElsewhere,
              subtitle: s.continueElsewhereHint,
            ),
            DeskSettingSwitch(
              setting: AppSetting.keepLikes,
              title: s.keepLikes,
              subtitle: s.keepLikesHint,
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
