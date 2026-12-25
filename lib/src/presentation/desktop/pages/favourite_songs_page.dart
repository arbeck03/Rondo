import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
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
  Filter get _filter {
    final capabilities = ref.watch(serverCapabilitiesProvider);
    final chosen = ref.watch(likedSongsSortProvider);
    if (chosen == null ||
        chosen.orderBy == EntityFilter.dateLiked &&
            !capabilities.likedTimestamp) {
      return defaultLikedSongsFilter(capabilities);
    }
    return chosen;
  }

  Future<void> _like(LibraryItem song) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final updated = await toggleFavourite(ref, song);
    container.invalidate(favouriteSongsProvider);
    if (!mounted) return;
    ref.read(favouriteSongsListProvider(_filter).notifier).updateItem(updated);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final filter = _filter;
    final state = ref.watch(favouriteSongsListProvider(filter));
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    final saved = ref.watch(savedSongIdsProvider);
    final offline = ref.watch(deskOfflineProvider);
    final songs = [
      for (final song in state.valueOrNull?.items ?? const <LibraryItem>[])
        // Offline, only what can be played without the server.
        if (!offline || saved.contains(song.id)) song,
    ];
    final columns = [
      SongColumn(label: s.artist, width: 170, artist: true, hideBelow: 640),
      SongColumn(label: s.album, width: 180, hideBelow: 760),
      SongColumn(
        label: s.plays,
        width: 48,
        numeric: true,
        hideBelow: ItemText.anyPlays(songs) ? 900 : double.infinity,
      ),
      SongColumn(label: s.format, width: 88, hideBelow: 900),
    ];
    final liked = ref.watch(likedSongsPlaylistProvider);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DeskMetrics.contentSide,
            DeskMetrics.contentTop,
            DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
            24,
          ),
          sliver: SliverToBoxAdapter(
            child: DeskPageHeader(
              title: s.likedSongs,
              actions: [
                if (!offline)
                  _SortSelect(
                    filter: filter,
                    likedTimestamp: ref
                        .watch(serverCapabilitiesProvider)
                        .likedTimestamp,
                    onChanged: (next) =>
                        ref.read(likedSongsSortProvider.notifier).state = next,
                  ),
                if (liked != null && songs.isNotEmpty) ...[
                  PillButton(
                    label: s.play,
                    icon: DeskIcons.play,
                    style: PillStyle.primary,
                    onPressed: () => unawaited(playItem(context, ref, liked)),
                  ),
                  PillButton(
                    label: s.shuffle,
                    icon: DeskIcons.shuffle,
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
            DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
            DeskMetrics.contentBottom,
          ),
          sliver: switch (state) {
            AsyncData() when songs.isEmpty => SliverToBoxAdapter(
              child: DeskEmptyState(
                icon: offline ? DeskIcons.offline : DeskIcons.heart,
                title: offline ? s.noFavouritesHere : s.noFavouritesYet,
              ),
            ),
            AsyncData(:final value) => SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: SongTableHeader(
                    titleLabel: s.title,
                    columns: columns,
                    durationLabel: s.time,
                  ),
                ),
                SliverFixedExtentList.builder(
                  itemExtent: SongRow.heightOf(context),
                  itemCount: songs.length,
                  itemBuilder: (context, index) {
                    final song = songs[index];
                    return SongTableColumns(
                      columns: columns,
                      child: SongRow(
                        playing: song.id == playing,
                        data: SongRowData(
                          number: '${index + 1}',
                          title: song.name,
                          artist: ItemText.artist(song),
                          duration: formatDuration(song.duration),
                          image: images.itemImageOrNull(song, size: 80),
                          values: [
                            ItemText.artist(song),
                            song.albumName ?? '',
                            ItemText.plays(song),
                            ItemText.format(song),
                          ],
                          favourite: song.userData.isFavorite,
                          downloaded: saved.contains(song.id),
                        ),
                        onPressed: () => playSong(
                          ref,
                          song,
                          songs,
                          source: ref.read(likedSongsPlaylistProvider),
                        ),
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
                if (!value.complete)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            AsyncError() => SliverToBoxAdapter(
              child: offline
                  ? DeskEmptyState(
                      icon: DeskIcons.offline,
                      title: s.noFavouritesHere,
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

/// The Liked songs sort, kept between visits like the phone's.
class _SortSelect extends StatelessWidget {
  const _SortSelect({
    required this.filter,
    required this.likedTimestamp,
    required this.onChanged,
  });

  final Filter filter;
  final bool likedTimestamp;
  final ValueChanged<Filter> onChanged;

  static String label(S s, EntityFilter field) => switch (field) {
    EntityFilter.dateLiked => s.sortDateLiked,
    EntityFilter.dateCreated => s.sortDateAdded,
    EntityFilter.albumArtist => s.sortAlbumArtist,
    EntityFilter.random => s.sortRandom,
    _ => s.sortName,
  };

  static const List<EntityFilter> _fields = [
    EntityFilter.dateLiked,
    EntityFilter.sortName,
    EntityFilter.dateCreated,
    EntityFilter.albumArtist,
    EntityFilter.random,
  ];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Builder(
      builder: (anchor) => QuietButton(
        icon: DeskIcons.sort,
        label: label(s, filter.orderBy),
        onPressed: () => unawaited(
          showDeskMenu(
            anchor,
            position: menuAnchorBelow(anchor),
            entries: [
              DeskMenuHeader(s.sortBy),
              for (final field in _fields)
                if (field != EntityFilter.dateLiked || likedTimestamp)
                  DeskMenuItem(
                    label: label(s, field),
                    checked: field == filter.orderBy,
                    onSelected: () {
                      if (field == filter.orderBy) return;
                      onChanged(
                        Filter(
                          orderBy: field,
                          desc:
                              field == EntityFilter.dateCreated ||
                              field == EntityFilter.dateLiked,
                        ),
                      );
                    },
                  ),
              if (filter.orderBy != EntityFilter.random) ...[
                const DeskMenuDivider(),
                DeskMenuHeader(s.order),
                DeskMenuItem(
                  label: s.ascending,
                  checked: !filter.desc,
                  onSelected: () => onChanged(filter.copyWith(desc: false)),
                ),
                DeskMenuItem(
                  label: s.descending,
                  checked: filter.desc,
                  onSelected: () => onChanged(filter.copyWith(desc: true)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
