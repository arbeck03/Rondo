import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Every liked song, a page at a time, as the phone's Liked songs.
class DeskFavouriteSongsPage extends ConsumerStatefulWidget {
  const DeskFavouriteSongsPage({super.key});

  @override
  ConsumerState<DeskFavouriteSongsPage> createState() =>
      _DeskFavouriteSongsPageState();
}

class _DeskFavouriteSongsPageState
    extends ConsumerState<DeskFavouriteSongsPage> {
  int _askedAt = -1;

  Filter get _filter =>
      defaultLikedSongsFilter(ref.watch(serverCapabilitiesProvider));

  void _more(ItemsPage page) {
    final length = page.items.length;
    if (length < page.currentPage * page.totalPerPage || _askedAt == length) {
      return;
    }
    _askedAt = length;
    final filter = _filter;
    scheduleMicrotask(
      () => unawaited(
        ref.read(favouriteSongsListProvider(filter).notifier).loadMore(),
      ),
    );
  }

  Future<void> _like(LibraryItem song) async {
    final updated = await toggleFavourite(ref, song);
    ref.read(favouriteSongsListProvider(_filter).notifier).updateItem(updated);
    ref.invalidate(favouriteSongsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final filter = _filter;
    final state = ref.watch(favouriteSongsListProvider(filter));
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    final liked = ref.watch(likedSongsPlaylistProvider);
    final songs = state.valueOrNull?.items ?? const <LibraryItem>[];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DeskMetrics.contentSide,
            DeskMetrics.contentTop,
            DeskMetrics.contentSide,
            24,
          ),
          sliver: SliverToBoxAdapter(
            child: DeskPageHeader(
              title: s.likedSongs,
              actions: [
                if (liked != null && songs.isNotEmpty) ...[
                  PillButton(
                    label: s.play,
                    icon: DeskIcons.play,
                    onPressed: () => unawaited(playItem(context, ref, liked)),
                  ),
                  PillButton(
                    label: s.shuffle,
                    icon: DeskIcons.shuffle,
                    style: PillStyle.primary,
                    onPressed: () {
                      final playback = ref.read(setPlaybackProvider.notifier);
                      unawaited(
                        playback.shufflePlay(liked, playback.favouriteSongs),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DeskMetrics.contentSide,
            0,
            DeskMetrics.contentSide,
            DeskMetrics.contentBottom,
          ),
          sliver: switch (state) {
            AsyncData() when songs.isEmpty => SliverToBoxAdapter(
              child: DeskEmptyState(
                icon: DeskIcons.heart,
                title: s.noFavouritesYet,
              ),
            ),
            AsyncData(:final value) => SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: SongTableHeader(
                    titleLabel: s.title,
                    columns: [SongColumn(label: s.album, width: 220)],
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 6)),
                SliverFixedExtentList.builder(
                  itemExtent: 58,
                  itemCount: songs.length,
                  itemBuilder: (context, index) {
                    if (index >= songs.length - 20) _more(value);
                    final song = songs[index];
                    return SongTableColumns(
                      columns: [SongColumn(label: s.album, width: 220)],
                      child: SongRow(
                        playing: song.id == playing,
                        data: SongRowData(
                          number: '${index + 1}',
                          title: song.name,
                          artist: ItemText.artist(song),
                          duration: formatDuration(song.duration),
                          image: images.itemImageOrNull(song, size: 80),
                          values: [song.albumName ?? ''],
                          favourite: song.userData.isFavorite,
                        ),
                        onPressed: () => playSong(ref, song, songs),
                        onFavourite: () => unawaited(_like(song)),
                        onMenu: (position) => unawaited(
                          showItemMenu(
                            context,
                            ref,
                            song,
                            position: position,
                            onLike: _like,
                          ),
                        ),
                        favouriteLabel: song.userData.isFavorite
                            ? s.removeFromFavourites
                            : s.addToFavourites,
                        menuLabel: s.optionsFor(song.name),
                      ),
                    );
                  },
                ),
              ],
            ),
            AsyncError() => SliverToBoxAdapter(
              child: ref.watch(isOfflineProvider)
                  ? DeskEmptyState(
                      icon: DeskIcons.offline,
                      title: s.favouritesNeedConnection,
                    )
                  : DeskSectionError(
                      onRetry: () =>
                          ref.invalidate(favouriteSongsListProvider(filter)),
                    ),
            ),
            _ => const SliverToBoxAdapter(child: SizedBox(height: 200)),
          },
        ),
      ],
    );
  }
}
