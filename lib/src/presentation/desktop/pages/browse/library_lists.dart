import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_source.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';

/// Every genre of the library by name, for the menus: the Genres view only
/// loads the pages that scroll into view.
final AutoDisposeFutureProvider<List<LibraryItem>> allGenresProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(deskOfflineProvider)) return const [];
      final client = ref.watch(mediaServerClientProvider);
      final library = (await ref.watch(currentLibraryProvider.future))?.id;
      const page = 500;
      final genres = <LibraryItem>[];
      while (true) {
        final next = await client.getGenres(
          LibraryQuery(
            libraryId: library,
            startIndex: genres.length,
            limit: page,
          ),
        );
        genres.addAll(next.items);
        if (next.items.length < page) break;
      }
      return genres..sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    });

/// Whether Rondo has to sort the songs itself: Subsonic servers list them in
/// an order of their own.
final AutoDisposeProvider<bool> songsSortedHereProvider = Provider.autoDispose(
  (ref) =>
      ref.watch(currentServerTypeProvider) == ServerType.subsonic &&
      !ref.watch(deskOfflineProvider) &&
      ref.watch(filterProvider).orderBy != EntityFilter.random,
);

/// How many of the newest albums are looked at for songs that arrived since
/// the list of all songs was made.
const _newestAlbums = 30;

final AutoDisposeFutureProvider<List<LibraryItem>> _librarySongsNowProvider =
    FutureProvider.autoDispose((ref) async {
      final songs = await ref.watch(librarySongsProvider.future);
      final client = ref.watch(mediaServerClientProvider);
      final library = (await ref.watch(currentLibraryProvider.future))?.id;
      final known = {for (final song in songs) ?song.albumId};
      final added = <LibraryItem>[];
      try {
        final newest = await client.getAlbums(
          LibraryQuery(
            libraryId: library,
            sort: ItemSort.dateCreated,
            direction: SortDirection.descending,
            limit: _newestAlbums,
          ),
        );
        for (final album in newest.items) {
          if (known.contains(album.id)) continue;
          added.addAll((await client.getSongs(album.id)).items);
        }
      } on Object catch (error) {
        debugPrint('[Songs] newest albums unavailable: $error');
      }
      return added.isEmpty ? songs : [...songs, ...added];
    });

/// The library's songs in the chosen order, with the likes of now.
final AutoDisposeFutureProvider<List<LibraryItem>> sortedSongsProvider =
    FutureProvider.autoDispose((ref) async {
      final sort = ref.watch(filterProvider);
      final songs = await ref.watch(_librarySongsNowProvider.future);
      final sorted = BrowseSource.sortLocally(songs, sort);
      final liked = ref.watch(favouriteSongsProvider).valueOrNull;
      if (liked == null || liked.items.length < liked.totalRecordCount) {
        return sorted;
      }
      final ids = {for (final song in liked.items) song.id};
      return [
        for (final song in sorted)
          song.userData.isFavorite == ids.contains(song.id)
              ? song
              : song.copyWith(
                  userData: song.userData.copyWith(
                    isFavorite: ids.contains(song.id),
                  ),
                ),
      ];
    });
