import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/is_song_downloaded_provider.dart';
import 'package:jplayer/src/presentation/widgets/downloaded_icon.dart';

/// Downloaded, downloading or waiting to, for one track; nothing otherwise.
class SongDownloadMark extends ConsumerWidget {
  const SongDownloadMark({required this.songId, this.size = 14, super.key});

  final String songId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloaded =
        ref.watch(isSongDownloadedProvider(songId)).valueOrNull ?? false;
    final task = ref.watch(songDownloadTaskProvider(songId));
    final queued = ref.watch(
      queuedDownloadsProvider.select((ids) => ids.contains(songId)),
    );
    if (downloaded) return DownloadedIcon(size: size);

    Widget ring(double? value) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(
          value: value,
          strokeWidth: 2,
          backgroundColor: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.24),
        ),
      ),
    );

    if (task == null) return queued ? ring(0) : const SizedBox.shrink();
    return ValueListenableBuilder<DownloadStatus>(
      valueListenable: task.status,
      builder: (context, status, _) {
        if (status == DownloadStatus.completed) {
          return DownloadedIcon(size: size);
        }
        if (!task.isDownloadingNow) {
          return queued ? ring(0) : const SizedBox.shrink();
        }
        return ValueListenableBuilder<double?>(
          valueListenable: task.progress,
          builder: (context, progress, _) => ring(progress),
        );
      },
    );
  }
}
