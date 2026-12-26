import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/when_label.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/song_list_page.dart';
import 'package:jplayer/src/presentation/widgets/collection_download_button.dart';
import 'package:jplayer/src/presentation/widgets/resume_set_button.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';
import 'package:jplayer/src/presentation/widgets/song_order.dart';
import 'package:jplayer/src/presentation/widgets/sort_view_sheet.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

const _orders = [
  EntityFilter.dateLiked,
  EntityFilter.sortName,
  EntityFilter.dateCreated,
  EntityFilter.albumArtist,
  EntityFilter.random,
];

/// The favourites, laid out as a playlist: cover, Play, Shuffle and every
/// song. Favourite albums, artists and playlists are a line that opens them.
class FavouriteSongsPage extends ConsumerStatefulWidget {
  const FavouriteSongsPage({super.key});

  @override
  ConsumerState<FavouriteSongsPage> createState() => _FavouriteSongsPageState();
}

class _FavouriteSongsPageState extends ConsumerState<FavouriteSongsPage> {
  Filter _filterFor(MediaServerCapabilities capabilities) {
    final chosen = ref.watch(likedSongsSortProvider);
    if (chosen == null) return defaultLikedSongsFilter(capabilities);
    if (chosen.orderBy == EntityFilter.dateLiked &&
        !capabilities.likedTimestamp) {
      return defaultLikedSongsFilter(capabilities);
    }
    return chosen;
  }

  SongListOrder _order(S s, Filter filter, MediaServerCapabilities can) =>
      SongListOrder(
        label: currentSortLabel(s, filter),
        isDefault: false,
        onTap: () => unawaited(
          showOrderSheet<EntityFilter>(
            context,
            title: s.orderSongs,
            choices: [
              for (final order in _orders)
                if (order != EntityFilter.dateLiked || can.likedTimestamp)
                  (
                    value: order,
                    label: sortLabel(s, order),
                    reversible: order != EntityFilter.random,
                  ),
            ],
            selected: filter.orderBy,
            descending: filter.desc,
            descendingByDefault: (order) =>
                order == EntityFilter.dateCreated ||
                order == EntityFilter.dateLiked,
            onChanged: (order, {required descending}) =>
                ref.read(likedSongsSortProvider.notifier).state = Filter(
                  orderBy: order,
                  desc: descending,
                ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    const edgePadding = 20.0;
    final s = S.of(context);
    final capabilities = ref.watch(serverCapabilitiesProvider);
    final filter = _filterFor(capabilities);
    final isOffline = ref.watch(isOfflineProvider);
    final liked = ref.watch(likedSongsPlaylistProvider);
    final online = ref.watch(favouriteSongsListProvider(filter));
    final downloaded = liked == null
        ? null
        : ref.watch(downloadedPlaylistSongsProvider(liked.id));
    // Until the server answers, the downloaded songs are listed: one that is
    // down can keep the page waiting.
    final showDownloaded =
        downloaded != null &&
        (isOffline ||
            (!online.hasValue &&
                (downloaded.valueOrNull?.isNotEmpty ?? false)));
    final songs = showDownloaded
        ? downloaded
        : online.whenData((page) => page.items);
    final loadingRest = !isOffline && !(online.valueOrNull?.complete ?? true);
    final items = songs.valueOrNull ?? const <LibraryItem>[];
    final total = isOffline
        ? null
        : ref.watch(favouriteSongsProvider).valueOrNull?.totalRecordCount;
    final imageService = ref.watch(imageServiceProvider);
    final query = liked == null
        ? ''
        : ref.watch(playlistSearchQueryProvider(liked.id));
    final others = [
      if (ref.watch(favouriteAlbumsProvider).valueOrNull?.length ?? 0
          case final count when count > 0)
        s.albumCount(count),
      if (ref.watch(favouriteArtistsProvider).valueOrNull?.length ?? 0
          case final count when count > 0)
        s.artistCount(count),
      if (ref.watch(favouritePlaylistsProvider).valueOrNull?.length ?? 0
          case final count when count > 0)
        s.playlistCount(count),
    ].join(', ');

    return SongListPage(
      name: s.favourites,
      lines: [
        [
          if (total ?? items.length case final count when count > 0)
            s.songCount(count),
          if (items.length >= (total ?? 0))
            ?lengthLabel(
              s,
              items.fold(Duration.zero, (sum, song) => sum + song.duration),
            ),
        ].join(', '),
      ],
      covers: [if (liked != null) imageService.itemImage(liked)],
      onCoverTap: liked == null
          ? null
          : () => unawaited(showPlaylistCoverEditor(context, liked)),
      isPlayLoading:
          liked != null && ref.watch(setPlaybackProvider) == liked.id,
      belowButtons: [
        if (liked != null) ResumeSetButton(item: liked),
        if (others.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextAction(
              label: others,
              onPressed: () => unawaited(
                context.pushNamed(branchAwareName(context, Routes.favourites)),
              ),
            ),
          ),
      ],
      onSearchChanged: liked == null
          ? null
          : (query) =>
                ref.read(playlistSearchQueryProvider(liked.id).notifier).state =
                    query,
      actions: [
        if (liked != null && items.isNotEmpty)
          ContextMenuButton(
            color: AppPalette.from(context).text,
            header: ContextMenuHeader(
              title: s.favourites,
              subtitle: s.songCount(total ?? items.length),
              image: imageService.itemImage(liked),
            ),
            actionsBuilder: (context) => contextMenuActions(
              context,
              ref,
              liked,
              scope: ContextMenuScope.browse,
            ),
          ),
      ],
      onPlay: () {
        if (liked == null) return;
        ref
            .read(setPlaybackProvider.notifier)
            .playFavouriteSongs(liked)
            .ignore();
      },
      onShuffle: () {
        if (liked == null) return;
        final playback = ref.read(setPlaybackProvider.notifier);
        playback.shufflePlay(liked, playback.favouriteSongs).ignore();
      },
      onLoadMore: isOffline
          ? null
          : () => ref
                .read(favouriteSongsListProvider(filter).notifier)
                .loadMore(),
      order: isOffline ? null : _order(s, filter, capabilities),
      saved: liked == null
          ? null
          : CollectionDownloadButton(
              item: liked,
              songs: () => fetchAllFavouriteSongs(
                ref.read(mediaServerClientProvider),
                libraryId: ref.read(currentLibraryProvider).valueOrNull?.id,
                sort: filter.orderBy.itemSort,
                direction: sortDirectionOf(descending: filter.desc),
              ),
            ),
      slivers: [
        ...songs.when(
          data: (list) => [
            if (list.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: StateMessage(
                  icon: RondoIcons.heart,
                  title: s.noFavouriteSongs,
                  message: isOffline
                      ? s.favouritesNotSaved
                      : s.noFavouriteSongsNote,
                ),
              )
            else if (filterSongsByQuery(list, query) case final shown
                when shown.isEmpty && !loadingRest)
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
                songs: filterSongsByQuery(list, query),
                queue: list,
                subtitleOf: filter.orderBy != EntityFilter.dateLiked
                    ? null
                    : (song) => switch (song.userData.likedAt) {
                        null => null,
                        final date => [
                          if (song.artistLabel.isNotEmpty) song.artistLabel,
                          s.lovedWhen(whenLabel(s, date)),
                        ].join(', '),
                      },
                set: showDownloaded ? liked : null,
                showCover: true,
                edgePadding: edgePadding,
                onItemUpdated: showDownloaded
                    ? (_) {}
                    : ref
                          .read(favouriteSongsListProvider(filter).notifier)
                          .updateItem,
              ),
            if (list.isNotEmpty && loadingRest)
              SliverToBoxAdapter(
                child: SongRowsShimmer(
                  device: device,
                  count: 4,
                  edgePadding: edgePadding,
                ),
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
                onAction: () =>
                    ref.invalidate(favouriteSongsListProvider(filter)),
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
