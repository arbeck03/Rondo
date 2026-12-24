import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/utils/when_label.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/cover_row.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Everything with a heart (board `Favourites`): how much there is, Play and
/// Shuffle for the songs, then albums, artists, playlists and the newest
/// songs.
class FavouritesPage extends ConsumerWidget {
  const FavouritesPage({super.key});

  static const _songsShown = 20;

  void _openSongs(BuildContext context) => unawaited(
    context.pushNamed(branchAwareName(context, Routes.favouriteSongs)),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final offline = ref.watch(isOfflineProvider);
    final loaded = [
      ref.watch(favouriteAlbumsProvider),
      ref.watch(favouriteArtistsProvider),
      ref.watch(favouritePlaylistsProvider),
    ];
    final songsPage = ref.watch(favouriteSongsProvider);
    final [albums, artists, playlists] = [
      for (final part in loaded) part.valueOrNull ?? const <LibraryItem>[],
    ];
    final songs = songsPage.valueOrNull?.items ?? const <LibraryItem>[];
    final total = songsPage.valueOrNull?.totalRecordCount ?? 0;
    final songCount = total > songs.length ? total : songs.length;
    final parts = [...loaded, songsPage];
    final empty =
        albums.isEmpty && artists.isEmpty && playlists.isEmpty && songs.isEmpty;
    final loading = parts.any((part) => part.isLoading);
    final failed = parts.any((part) => part.hasError);
    final liked = ref.watch(likedSongsPlaylistProvider);
    final playback = ref.read(setPlaybackProvider.notifier);

    void retry() => ref
      ..invalidate(favouriteAlbumsProvider)
      ..invalidate(favouriteArtistsProvider)
      ..invalidate(favouritePlaylistsProvider)
      ..invalidate(favouriteSongsProvider);

    final List<Widget> content;
    if (empty && offline) {
      content = [
        _message(
          StateMessage(
            icon: RondoIcons.cloudOff,
            title: s.favourites,
            message: s.offlineFavourites,
            actionLabel: s.savedOnThisPhone,
            onAction: () => _openSongs(context),
          ),
        ),
      ];
    } else if (empty && loading) {
      content = [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: SectionsShimmer(
              device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
              cardRows: 2,
            ),
          ),
        ),
      ];
    } else if (empty && failed) {
      content = [
        _message(
          StateMessage(
            icon: RondoIcons.warning,
            title: s.couldNotLoadFavourites,
            isError: true,
            actionLabel: s.tryAgain,
            onAction: retry,
          ),
        ),
      ];
    } else if (empty) {
      content = [
        _message(
          StateMessage(
            icon: RondoIcons.heart,
            title: s.noFavourites,
            message: s.noFavouritesNote,
          ),
        ),
      ];
    } else {
      content = [
        if (songs.isNotEmpty && liked != null)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: ButtonPair(
                first: PrimaryButton(
                  label: s.play,
                  icon: RondoIcons.play,
                  busy: ref.watch(setPlaybackProvider) == liked.id,
                  onPressed: () => playback.playFavouriteSongs(liked).ignore(),
                ),
                second: SecondaryButton(
                  label: s.shuffle,
                  icon: RondoIcons.shuffle,
                  expand: true,
                  onPressed: () => playback
                      .shufflePlay(liked, playback.favouriteSongs)
                      .ignore(),
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CoverRow(title: s.albums, items: albums, size: 140),
              ArtistRow(title: s.artists, artists: artists),
              CoverRow(
                title: s.playlists,
                items: playlists,
                size: 140,
                showArtist: false,
              ),
              if (songs.isNotEmpty)
                SectionHeader(
                  s.songs,
                  actionLabel: s.seeAll,
                  onAction: () => _openSongs(context),
                ),
            ],
          ),
        ),
        SongListSliver(
          songs: songs,
          limit: _songsShown,
          queue: songs,
          set: liked,
          showCover: true,
          edgePadding: 20,
          subtitleOf: (song) => switch (song.userData.likedAt) {
            null => null,
            final date => [
              if (song.artistLabel.isNotEmpty) song.artistLabel,
              s.lovedWhen(whenLabel(s, date)),
            ].join(', '),
          },
          onItemUpdated: (_) => ref.invalidate(favouriteSongsProvider),
        ),
      ];
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackHeader(
              actions: [
                if (liked != null && songs.isNotEmpty)
                  ContextMenuButton(
                    color: p.text,
                    header: ContextMenuHeader(
                      title: s.favouriteSongs,
                      subtitle: s.songCount(songCount),
                      artwork: const LikedArt(),
                    ),
                    actionsBuilder: (context) => contextMenuActions(
                      context,
                      ref,
                      liked,
                      scope: ContextMenuScope.browse,
                    ),
                  ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: PageTitle(
                      s.favourites,
                      subtitle: empty
                          ? null
                          : [
                              if (songCount > 0)
                                withThousands(s.songCount(songCount)),
                              if (albums.isNotEmpty)
                                s.albumCount(albums.length),
                              if (artists.isNotEmpty)
                                s.artistCount(artists.length),
                            ].join(', '),
                    ),
                  ),
                  ...content,
                  const SliverBarInset(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(Widget child) =>
      SliverFillRemaining(hasScrollBody: false, child: child);
}
