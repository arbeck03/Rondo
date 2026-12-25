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
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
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

  void _play() {
    final liked = ref.read(likedSongsPlaylistProvider);
    if (liked != null) unawaited(playItem(context, ref, liked));
  }

  void _shuffle() {
    final liked = ref.read(likedSongsPlaylistProvider);
    if (liked == null) return;
    final playback = ref.read(setPlaybackProvider.notifier);
    unawaited(playback.shufflePlay(liked, playback.favouriteSongs));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final offline = ref.watch(deskOfflineProvider);
    var albums = ref.watch(favouriteAlbumsProvider).valueOrNull ?? const [];
    var artists = ref.watch(favouriteArtistsProvider).valueOrNull ?? const [];
    var playlists =
        ref.watch(favouritePlaylistsProvider).valueOrNull ?? const [];
    var songs =
        ref.watch(favouriteSongsProvider).valueOrNull ?? const LibraryPage();
    if (offline) {
      // Only what can be played without the server.
      final saved = {
        for (final album
            in ref.watch(downloadedAlbumsProvider).valueOrNull ?? const [])
          album.item.id,
        for (final playlist
            in ref.watch(downloadedPlaylistsProvider).valueOrNull ?? const [])
          playlist.item.id,
      };
      final savedSongs = ref.watch(savedSongIdsProvider);
      albums = [...albums.where((album) => saved.contains(album.id))];
      playlists = [...playlists.where((list) => saved.contains(list.id))];
      artists = const [];
      final here = [
        ...songs.items.where((song) => savedSongs.contains(song.id)),
      ];
      songs = LibraryPage(items: here, totalRecordCount: here.length);
    }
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
        final wide = constraints.maxWidth >= 900;
        final artistsBlock = artists.isEmpty ? null : _artists(s, artists);
        final songTotal = songs.totalRecordCount > songs.items.length
            ? songs.totalRecordCount
            : songs.items.length;
        final songsBlock = songs.items.isEmpty
            ? null
            : _songs(
                s,
                songs,
                alone: albums.isEmpty && artists.isEmpty && playlists.isEmpty,
              );
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                DeskMetrics.contentTop,
                DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
                DeskMetrics.contentBottom,
              ),
              sliver: SliverList.list(
                children: [
                  DeskPageHeader(
                    title: s.favourites,
                    subtitle: empty
                        ? null
                        : [
                            if (songTotal > 0)
                              s.countSongs(songTotal, '$songTotal'),
                            if (albums.isNotEmpty)
                              s.countAlbums(albums.length, '${albums.length}'),
                            if (artists.isNotEmpty)
                              s.countArtists(
                                artists.length,
                                '${artists.length}',
                              ),
                          ].join(', '),
                    actions: [
                      if (songs.items.isNotEmpty) ...[
                        PillButton(
                          label: s.play,
                          icon: DeskIcons.play,
                          style: PillStyle.primary,
                          height: 44,
                          onPressed: _play,
                        ),
                        PillButton(
                          label: s.shuffle,
                          icon: DeskIcons.shuffle,
                          height: 44,
                          onPressed: _shuffle,
                        ),
                      ],
                    ],
                  ),
                  if (empty && !loading)
                    Padding(
                      padding: const EdgeInsets.only(top: 80),
                      child: DeskEmptyState(
                        icon: offline ? DeskIcons.offline : DeskIcons.heart,
                        title: offline ? s.noFavouritesHere : s.noFavouritesYet,
                        message: offline ? null : s.noFavouritesMessage,
                        actionLabel: offline ? null : s.goToYourLibrary,
                        actionIcon: DeskIcons.browse,
                        onAction: () => context.go(DeskSection.browse.path),
                      ),
                    ),
                  if (albums.isNotEmpty)
                    _covers(s, ItemList.albums, s.albums, albums),
                  if (playlists.isNotEmpty)
                    _covers(s, ItemList.playlists, s.playlists, playlists),
                  if (wide && artistsBlock != null && songsBlock != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 44,
                      children: [
                        Expanded(child: songsBlock),
                        SizedBox(width: 260, child: artistsBlock),
                      ],
                    )
                  else ...[
                    ?songsBlock,
                    ?artistsBlock,
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// A section title with See all while there is more to show.
  Widget _title(S s, ItemList list, String title, {required bool overflows}) {
    final all = _all.contains(list);
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 6),
      child: DeskSectionHeader(
        title: title,
        actionLabel: overflows || all ? (all ? s.seeLess : s.seeAll) : null,
        onAction: () =>
            setState(() => all ? _all.remove(list) : _all.add(list)),
      ),
    );
  }

  Widget _covers(S s, ItemList list, String title, List<LibraryItem> items) {
    final images = ref.watch(imageServiceProvider);
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(
            s,
            list,
            title,
            overflows: coversOverflow(constraints.maxWidth, items.length),
          ),
          CoverRow(
            count: items.length,
            all: _all.contains(list),
            builder: (context, index) {
              final item = items[index];
              return DeskMediaCard(
                title: item.name,
                subtitle: ItemText.cardSubtitle(s, item),
                image: images.itemImageOrNull(item, size: 400),
                cover: drawnCover(ref, item),
                playing: ref.watch(playingFromProvider(item.id)),
                onPlay: () => unawaited(playItem(context, ref, item)),
                playLabel: s.playItem(item.name),
                onPressed: () => openItem(context, item),
                onSecondaryTap: (position) => _menu(item, position),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _artists(S s, List<LibraryItem> artists) {
    const few = 6;
    final images = ref.watch(imageServiceProvider);
    final all = _all.contains(ItemList.artists);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(
          s,
          ItemList.artists,
          s.artists,
          overflows: artists.length > few,
        ),
        for (final artist in all ? artists : artists.take(few))
          Transform.translate(
            offset: const Offset(-10, 0),
            child: DeskMediaRow(
              title: artist.name,
              circle: true,
              image: images.itemImageOrNull(artist, size: 132),
              playing: ref.watch(playingFromProvider(artist.id)),
              onPressed: () => openItem(context, artist),
              onSecondaryTap: (position) => _menu(artist, position),
            ),
          ),
      ],
    );
  }

  Widget _songs(S s, LibraryPage page, {required bool alone}) {
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    final saved = ref.watch(savedSongIdsProvider);
    final shown = page.items.take(alone ? 30 : 6).toList();
    final columns = [
      SongColumn(label: s.artist, width: 170, artist: true, hideBelow: 560),
      SongColumn(label: s.album, width: 170, hideBelow: 700),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 6),
          child: DeskSectionHeader(
            title: s.songs,
            actionLabel: s.seeAll,
            onAction: () => context.go(likedSongsPath),
          ),
        ),
        SongTableHeader(
          titleLabel: s.title,
          columns: columns,
          numbers: false,
          durationLabel: s.time,
        ),
        for (final song in shown)
          SongTableColumns(
            columns: columns,
            child: SongRow(
              playing: song.id == playing,
              data: SongRowData(
                title: song.name,
                artist: ItemText.artist(song),
                duration: formatDuration(song.duration),
                image: images.itemImageOrNull(song, size: 80),
                values: [ItemText.artist(song), song.albumName ?? ''],
                favourite: song.userData.isFavorite,
                downloaded: saved.contains(song.id),
              ),
              onPressed: () => playSong(
                ref,
                song,
                page.items,
                source: ref.read(likedSongsPlaylistProvider),
              ),
              onFavourite: () => unawaited(_like(song)),
              onMenu: (position) => _menu(song, position),
              favouriteLabel: song.userData.isFavorite
                  ? s.removeFromFavourites
                  : s.addToFavourites,
              menuLabel: s.optionsFor(song.name),
            ),
          ),
      ],
    );
  }
}
