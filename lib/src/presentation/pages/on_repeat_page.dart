import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/collection_download_button.dart';
import 'package:jplayer/src/presentation/widgets/song_list_page.dart';
import 'package:jplayer/src/presentation/widgets/resume_set_button.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class OnRepeatPage extends ConsumerWidget {
  const OnRepeatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    const edgePadding = 20.0;
    final s = S.of(context);
    final isOffline = ref.watch(isOfflineProvider);
    final onRepeat = ref.watch(onRepeatPlaylistProvider);
    final songs = ref.watch(onRepeatSongsProvider);
    final items = songs.valueOrNull ?? const <LibraryItem>[];
    final query = ref.watch(
      playlistSearchQueryProvider(EphemeralPlaylistId.onRepeatPrefix),
    );
    final shown = filterSongsByQuery(items, query);
    final imageService = ref.watch(imageServiceProvider);

    return SongListPage(
      name: UserPlaylist.onRepeat.name,
      lines: [
        [
          if (items.isNotEmpty) s.songCount(items.length),
          ?lengthLabel(
            s,
            items.fold(Duration.zero, (sum, song) => sum + song.duration),
          ),
        ].join(', '),
        s.mostPlayedLately,
      ],
      covers: [if (onRepeat != null) imageService.itemImage(onRepeat)],
      onCoverTap: onRepeat == null
          ? null
          : () => unawaited(
              showPlaylistCoverEditor(context, onRepeat, songs: items),
            ),
      isPlayLoading:
          onRepeat != null && ref.watch(setPlaybackProvider) == onRepeat.id,
      belowButtons: [
        if (onRepeat != null) ResumeSetButton(item: onRepeat),
      ],
      onPlay: () {
        if (onRepeat == null || items.isEmpty) return;
        ref
            .read(setPlaybackProvider.notifier)
            .playSongs(onRepeat, items)
            .ignore();
      },
      onShuffle: () {
        if (onRepeat == null || items.isEmpty) return;
        ref
            .read(setPlaybackProvider.notifier)
            .shufflePlay(onRepeat, () async => items)
            .ignore();
      },
      onSearchChanged: (next) =>
          ref
                  .read(
                    playlistSearchQueryProvider(
                      EphemeralPlaylistId.onRepeatPrefix,
                    ).notifier,
                  )
                  .state =
              next,
      saved: onRepeat == null
          ? null
          : CollectionDownloadButton(
              item: onRepeat,
              songs: () =>
                  ref.read(playlistSongsSourceProvider).songsOf(onRepeat.id),
            ),
      slivers: [
        ...songs.when(
          data: (list) => [
            if (list.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: StateMessage(
                  icon: RondoIcons.clock,
                  title: s.nothingPlayedLately,
                  message: s.playSomeMusic,
                ),
              )
            else if (shown.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: StateMessage(
                  icon: RondoIcons.search,
                  title: s.noSongsMatchTitle,
                  message: s.tryAnotherWord,
                ),
              )
            else
              SongListSliver(
                songs: shown,
                queue: list,
                set: isOffline ? onRepeat : null,
                showCover: true,
                edgePadding: edgePadding,
                onItemUpdated: ref
                    .read(onRepeatSongsProvider.notifier)
                    .updateItem,
              ),
          ],
          error: (error, stackTrace) => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: StateMessage(
                icon: RondoIcons.warning,
                title: s.couldNotLoadSongs,
                isError: true,
                actionLabel: s.tryAgain,
                onAction: () => ref.invalidate(onRepeatSongsProvider),
              ),
            ),
          ],
          loading: () => [
            SliverToBoxAdapter(
              child: SongRowsShimmer(
                device: device,
                count: 8,
                edgePadding: edgePadding,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
