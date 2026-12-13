import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Liked albums, playlists, artists and songs, as on the phone.
class DeskFavouritesPage extends ConsumerStatefulWidget {
  const DeskFavouritesPage({super.key});

  @override
  ConsumerState<DeskFavouritesPage> createState() => _DeskFavouritesPageState();
}

class _DeskFavouritesPageState extends ConsumerState<DeskFavouritesPage> {
  final _all = <ItemList>{};

  Future<void> _like(LibraryItem item) async {
    await toggleFavourite(ref, item);
    ref
      ..invalidate(favouriteAlbumsProvider)
      ..invalidate(favouriteArtistsProvider)
      ..invalidate(favouritePlaylistsProvider)
      ..invalidate(favouriteSongsProvider);
  }

  void _menu(LibraryItem item, Offset position) => unawaited(
    showItemMenu(context, ref, item, position: position, onLike: _like),
  );

  void _shuffle() {
    final liked = ref.read(likedSongsPlaylistProvider);
    if (liked == null) return;
    final playback = ref.read(setPlaybackProvider.notifier);
    unawaited(playback.shufflePlay(liked, playback.favouriteSongs));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final offline = ref.watch(isOfflineProvider);
    final albums = ref.watch(favouriteAlbumsProvider).valueOrNull ?? const [];
    final artists = ref.watch(favouriteArtistsProvider).valueOrNull ?? const [];
    final playlists =
        ref.watch(favouritePlaylistsProvider).valueOrNull ?? const [];
    final songs =
        ref.watch(favouriteSongsProvider).valueOrNull ?? const LibraryPage();
    final loading =
        ref.watch(favouriteAlbumsProvider).isLoading ||
        ref.watch(favouriteArtistsProvider).isLoading ||
        ref.watch(favouriteSongsProvider).isLoading;
    final empty =
        albums.isEmpty &&
        artists.isEmpty &&
        playlists.isEmpty &&
        songs.items.isEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1040;
        final artistsBlock = artists.isEmpty
            ? null
            : _artists(
                s,
                artists,
                limit: wide && !_all.contains(ItemList.artists) ? 4 : null,
              );
        final songsBlock = songs.items.isEmpty ? null : _songs(s, songs);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                DeskMetrics.contentTop,
                DeskMetrics.contentSide,
                DeskMetrics.contentBottom,
              ),
              sliver: SliverList.list(
                children: [
                  DeskPageHeader(
                    title: s.favourites,
                    actions: [
                      if (songs.items.isNotEmpty)
                        PillButton(
                          label: s.shuffleFavourites,
                          icon: DeskIcons.shuffle,
                          style: PillStyle.primary,
                          onPressed: _shuffle,
                        ),
                    ],
                  ),
                  if (empty && !loading)
                    Padding(
                      padding: const EdgeInsets.only(top: 80),
                      child: DeskEmptyState(
                        icon: offline ? DeskIcons.offline : DeskIcons.heart,
                        title: offline
                            ? s.favouritesNeedConnection
                            : s.noFavouritesYet,
                        message: offline ? null : s.noFavouritesMessage,
                      ),
                    ),
                  if (albums.isNotEmpty)
                    _covers(s, ItemList.albums, s.albums, albums),
                  if (playlists.isNotEmpty)
                    _covers(s, ItemList.playlists, s.playlists, playlists),
                  if (wide && artistsBlock != null && songsBlock != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 32,
                      children: [
                        SizedBox(width: 520, child: artistsBlock),
                        Expanded(child: songsBlock),
                      ],
                    )
                  else ...[
                    ?artistsBlock,
                    ?songsBlock,
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _seeAll(S s, ItemList list, {required bool overflows}) {
    if (!overflows && !_all.contains(list)) return const SizedBox.shrink();
    final all = _all.contains(list);
    return DeskTextButton(
      label: all ? s.seeLess : s.seeAll,
      onPressed: () => setState(() => all ? _all.remove(list) : _all.add(list)),
    );
  }

  Widget _covers(S s, ItemList list, String title, List<LibraryItem> items) {
    final images = ref.watch(imageServiceProvider);
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailSectionTitle(
            title,
            action: _seeAll(
              s,
              list,
              overflows: coversOverflow(constraints.maxWidth, items.length),
            ),
          ),
          CoverRow(
            count: items.length,
            all: _all.contains(list),
            builder: (context, index) {
              final item = items[index];
              return DeskMediaCard(
                title: item.name,
                subtitle: ItemText.cardSubtitle(s, item),
                image: images.itemImageOrNull(item, size: 336),
                onPressed: () => openItem(context, item),
                onSecondaryTap: (position) => _menu(item, position),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _artists(S s, List<LibraryItem> artists, {int? limit}) {
    final images = ref.watch(imageServiceProvider);
    final shown = limit == null ? artists : artists.take(limit).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailSectionTitle(
          s.artists,
          action: _seeAll(
            s,
            ItemList.artists,
            overflows: limit != null && artists.length > limit,
          ),
        ),
        Wrap(
          spacing: 20,
          runSpacing: 22,
          children: [
            for (final artist in shown)
              SizedBox(
                width: 112,
                child: DeskMediaCard(
                  title: artist.name,
                  subtitle: s.artist,
                  circle: true,
                  image: images.itemImageOrNull(artist, size: 224),
                  onPressed: () => openItem(context, artist),
                  onSecondaryTap: (position) => _menu(artist, position),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _songs(S s, LibraryPage page) {
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    final total = page.totalRecordCount > page.items.length
        ? page.totalRecordCount
        : page.items.length;
    final shown = page.items.take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailSectionTitle(
          s.songs,
          action: total > shown.length
              ? DeskTextButton(
                  label: s.showAllSongs(total),
                  onPressed: () => context.go('/favourites/songs'),
                )
              : null,
        ),
        for (final song in shown)
          SongRow(
            playing: song.id == playing,
            data: SongRowData(
              title: song.name,
              artist: ItemText.artist(song),
              duration: formatDuration(song.duration),
              image: images.itemImageOrNull(song, size: 80),
              favourite: song.userData.isFavorite,
            ),
            onPressed: () => playSong(ref, song, page.items),
            onFavourite: () => unawaited(_like(song)),
            onMenu: (position) => _menu(song, position),
            favouriteLabel: song.userData.isFavorite
                ? s.removeFromFavourites
                : s.addToFavourites,
            menuLabel: s.optionsFor(song.name),
          ),
      ],
    );
  }
}
