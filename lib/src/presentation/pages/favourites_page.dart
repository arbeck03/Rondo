import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/cover_row.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// The albums, artists and playlists with a heart (board `Favourites`). The
/// songs are a playlist of their own, `FavouriteSongsPage`.
class FavouritesPage extends ConsumerWidget {
  const FavouritesPage({super.key});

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
    final [albums, artists, playlists] = [
      for (final part in loaded) part.valueOrNull ?? const <LibraryItem>[],
    ];
    final empty = albums.isEmpty && artists.isEmpty && playlists.isEmpty;
    final loading = loaded.any((part) => part.isLoading);
    final failed = loaded.any((part) => part.hasError);
    void retry() => ref
      ..invalidate(favouriteAlbumsProvider)
      ..invalidate(favouriteArtistsProvider)
      ..invalidate(favouritePlaylistsProvider);

    final List<Widget> content;
    if (empty && offline) {
      content = [
        _message(
          StateMessage(
            icon: RondoIcons.cloudOff,
            title: s.favourites,
            message: s.offlineFavourites,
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
            ],
          ),
        ),
      ];
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const BackHeader(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: PageTitle(
                      s.favourites,
                      subtitle: empty
                          ? null
                          : [
                              if (albums.isNotEmpty)
                                s.albumCount(albums.length),
                              if (artists.isNotEmpty)
                                s.artistCount(artists.length),
                              if (playlists.isNotEmpty)
                                s.playlistCount(playlists.length),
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
