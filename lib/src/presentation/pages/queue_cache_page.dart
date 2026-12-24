import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/storages/queue_cache_database.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/queue_cache_report_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/storage_settings.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';

class QueueCachePage extends ConsumerWidget {
  const QueueCachePage({super.key});

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    const units = ['KB', 'MB', 'GB'];
    var value = bytes / 1024;
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${value.toStringAsFixed(value >= 10 ? 0 : 1)} ${units[unit]}';
  }

  static String formatAge(DateTime moment) {
    final elapsed = DateTime.now().difference(moment);
    if (elapsed.inMinutes < 1) return 'just now';
    if (elapsed.inMinutes < 60) return '${elapsed.inMinutes}m ago';
    if (elapsed.inHours < 24) return '${elapsed.inHours}h ago';
    return '${elapsed.inDays}d ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final limit = ref.watch(forwardCacheLimitProvider);
    final report = ref.watch(queueCacheReportProvider);
    final playback = ref.watch(playbackProvider);
    final playingIndex = playback.currentMediaIndex;
    final playingId = playingIndex != null
        ? playback.songs.elementAtOrNull(playingIndex)?.id
        : null;
    final entries = report.valueOrNull;
    final used = entries?.fold(0, (sum, e) => sum + e.sizeInBytes) ?? 0;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BackHeader(
              title: s.queueCache,
              actions: [
                RondoIconButton(
                  icon: RondoIcons.refresh,
                  label: s.refreshLabel,
                  onPressed: () => ref.invalidate(queueCacheReportProvider),
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  if (entries != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 8, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                [
                                  limit.isEnabled
                                      ? s.keptOfLimit(
                                          formatBytes(used),
                                          formatBytes(limit.bytes),
                                        )
                                      : s.keptOff(formatBytes(used)),
                                  s.keptSongs(entries.length),
                                ].join(' · '),
                                style: RondoText.caption.copyWith(
                                  color: p.muted,
                                ),
                              ),
                            ),
                            if (entries.isNotEmpty)
                              TextAction(
                                label: s.clearKept,
                                onPressed: () =>
                                    unawaited(confirmClearRecent(context, ref)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (entries == null)
                    SliverToBoxAdapter(
                      child: report.hasError
                          ? StateMessage(
                              icon: RondoIcons.warning,
                              title: s.pageDidntLoad,
                              isError: true,
                              actionLabel: s.tryAgain,
                              onAction: () =>
                                  ref.invalidate(queueCacheReportProvider),
                            )
                          : SongRowsShimmer(
                              device: DeviceType.fromScreenSize(
                                MediaQuery.sizeOf(context),
                              ),
                              count: 7,
                              edgePadding: 20,
                            ),
                    )
                  else if (entries.isEmpty)
                    SliverToBoxAdapter(
                      child: StateMessage(
                        icon: RondoIcons.clock,
                        title: s.nothingKept,
                        message: s.nothingKeptText,
                      ),
                    )
                  else
                    SliverList.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) => _row(
                        s,
                        p,
                        entries[index],
                        isPlaying: entries[index].item.id == playingId,
                      ),
                    ),
                  const SliverBarInset(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    S s,
    AppPalette p,
    CacheDetail entry, {
    required bool isPlaying,
  }) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 60),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: TitleLines(
        title: entry.item.name,
        titleStyle: RondoText.rowTitle.copyWith(
          color: isPlaying ? p.accent : p.text,
        ),
        subtitle: entry.onDisk
            ? s.playedWhen(
                formatBytes(entry.sizeInBytes),
                formatAge(entry.lastUsedDate),
              )
            : s.fileGone,
      ),
    ),
  );
}
