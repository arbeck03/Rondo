import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The most favourite albums, artists and playlists that are read.
const favouritesLimit = 500;

/// How many favourite songs the Favourites page and Home ask for.
const favouriteSongsPreview = 100;

LibraryItem likedSongsPlaylistFor(String userId) =>
    UserPlaylist.likedSongs.itemFor(userId);

bool isLikedSongsId(String id) => EphemeralPlaylistId.isLikedSongs(id);

final favouritesChangedProvider = StateProvider<int>((ref) => 0);

void markFavouritesChanged(Ref ref) =>
    ref.read(favouritesChangedProvider.notifier).state++;

final Provider<LibraryItem?> likedSongsPlaylistProvider = Provider((ref) {
  final userId = ref.watch(currentUserProvider)?.userId;
  return userId == null ? null : likedSongsPlaylistFor(userId);
});

const _favouriteFilter = {ItemFilterFlag.favorite};
const allFavouritesPageSize = 200;

EntityFilter likedSongsSortField(MediaServerCapabilities capabilities) =>
    capabilities.likedTimestamp
    ? EntityFilter.dateLiked
    : EntityFilter.dateCreated;

Filter defaultLikedSongsFilter(MediaServerCapabilities capabilities) =>
    Filter(orderBy: likedSongsSortField(capabilities), desc: true);

Future<List<LibraryItem>> fetchAllFavouriteSongs(
  MediaServerClient client, {
  String? libraryId,
  ItemSort? sort,
  SortDirection direction = SortDirection.descending,
}) async {
  final order = sort ?? likedSongsSortField(client.capabilities).itemSort;
  final stable = order != ItemSort.random;
  final songs = <LibraryItem>[];
  final seen = <String>{};
  var startIndex = 0;
  while (true) {
    final page = await client.getAllSongs(
      LibraryQuery(
        libraryId: libraryId,
        sort: stable ? order : ItemSort.dateCreated,
        direction: stable ? direction : SortDirection.descending,
        filters: _favouriteFilter,
        startIndex: startIndex,
        limit: allFavouritesPageSize,
      ),
    );
    var added = 0;
    for (final song in page.items) {
      if (seen.add(song.id)) {
        songs.add(song);
        added++;
      }
    }
    startIndex += page.items.length;
    if (added == 0 || page.items.length < allFavouritesPageSize) break;
    if (page.totalRecordCount > 0 && startIndex >= page.totalRecordCount) {
      break;
    }
  }
  return songs;
}

List<LibraryItem> mergeLikedOrder(
  List<String> localIds,
  List<LibraryItem> songs,
) {
  final local = localIds.toSet();
  final byId = {for (final song in songs) song.id: song};
  return [
    for (final song in songs)
      if (!local.contains(song.id)) song,
    for (final id in localIds)
      if (byId[id] case final song?) song,
  ];
}

final AutoDisposeFutureProvider<List<LibraryItem>> favouriteAlbumsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null) return const [];

      final page = await api.getAlbums(
        LibraryQuery(
          libraryId: ref.watch(currentLibraryProvider).valueOrNull?.id,
          filters: _favouriteFilter,
          limit: favouritesLimit,
        ),
      );
      return page.items;
    });

final AutoDisposeFutureProvider<List<LibraryItem>> favouriteArtistsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null) return const [];

      final page = await api.getArtists(
        const LibraryQuery(filters: _favouriteFilter, limit: favouritesLimit),
      );
      return page.items;
    });

final AutoDisposeFutureProvider<List<LibraryItem>> favouritePlaylistsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null) return const [];

      if (!ref.watch(serverCapabilitiesProvider).playlistFavourites) {
        return const [];
      }

      final page = await api.getPlaylists(
        const LibraryQuery(filters: _favouriteFilter, limit: favouritesLimit),
      );
      return page.items;
    });

final AutoDisposeProvider<AsyncValue<List<LibraryItem>>>
homeFavouritesProvider = Provider.autoDispose((ref) {
  final playlists = ref.watch(favouritePlaylistsProvider);
  final albums = ref.watch(favouriteAlbumsProvider);
  for (final part in [playlists, albums]) {
    if (part.hasError && !part.isLoading) {
      return AsyncError(part.error!, part.stackTrace ?? StackTrace.empty);
    }
  }
  if (playlists.hasValue && albums.hasValue) {
    return AsyncData([...playlists.requireValue, ...albums.requireValue]);
  }
  return const AsyncLoading();
});

final AutoDisposeFutureProvider<LibraryPage> favouriteSongsProvider =
    FutureProvider.autoDispose((ref) async {
      if (ref.watch(isOfflineProvider)) throw const OfflineException();
      final api = ref.watch(mediaServerClientProvider);
      final userId = ref.watch(currentUserProvider)?.userId;
      if (userId == null) return const LibraryPage();

      return api.getAllSongs(
        LibraryQuery(
          libraryId: ref.watch(currentLibraryProvider).valueOrNull?.id,
          filters: _favouriteFilter,
          limit: favouriteSongsPreview,
          sort: ref.watch(serverCapabilitiesProvider).likedTimestamp
              ? ItemSort.dateLiked
              : ItemSort.name,
          direction: ref.watch(serverCapabilitiesProvider).likedTimestamp
              ? SortDirection.descending
              : SortDirection.ascending,
        ),
      );
    });

/// Liked songs loaded so far; [complete] once every page has arrived.
class LikedSongsPage {
  const LikedSongsPage({this.items = const [], this.complete = false});

  final List<LibraryItem> items;
  final bool complete;

  LikedSongsPage copyWith({List<LibraryItem>? items, bool? complete}) =>
      LikedSongsPage(
        items: items ?? this.items,
        complete: complete ?? this.complete,
      );
}

/// Where a load of the Liked songs got to; a rebuild starts a new one, so a
/// load still running for the old filter can't move the new one's place.
class _LikedCursor {
  var nextIndex = 0;
  var loading = false;
  final seen = <String>{};
}

/// Shows the first [firstPageSize] liked songs at once, then keeps fetching
/// the rest in the background, so scrolling never waits at a page break.
class FavouriteSongsNotifier
    extends AutoDisposeFamilyAsyncNotifier<LikedSongsPage, Filter> {
  static const firstPageSize = 100;
  static const restPageSize = 500;

  late MediaServerClient _api;
  String? _libraryId;
  String? _userId;
  var _generation = 0;
  _LikedCursor _cursor = _LikedCursor();

  @override
  FutureOr<LikedSongsPage> build(Filter arg) async {
    if (ref.watch(isOfflineProvider)) throw const OfflineException();
    _api = ref.watch(mediaServerClientProvider);
    _libraryId = ref.watch(currentLibraryProvider).valueOrNull?.id;
    _userId = ref.watch(currentUserProvider)?.userId;
    final generation = ++_generation;
    ref.onDispose(() => _generation++);
    final cursor = _cursor = _LikedCursor();
    if (_userId == null) return const LikedSongsPage(complete: true);

    // A random order can't be paged: each request would shuffle anew.
    final random = arg.orderBy.itemSort == ItemSort.random;
    final (items, complete) = await _fetch(
      cursor,
      random ? 1 << 20 : firstPageSize,
    );
    if (!complete && !random) {
      unawaited(Future(() => _loadRest(generation)));
    }
    return LikedSongsPage(items: items, complete: complete || random);
  }

  /// Fetches the next page; the bool says whether it was the last one.
  Future<(List<LibraryItem>, bool)> _fetch(
    _LikedCursor cursor,
    int limit,
  ) async {
    final page = await _api.getAllSongs(
      LibraryQuery(
        libraryId: _libraryId,
        sort: arg.orderBy.itemSort,
        direction: sortDirectionOf(descending: arg.desc),
        filters: _favouriteFilter,
        startIndex: cursor.nextIndex,
        limit: limit,
      ),
    );
    cursor.nextIndex += page.items.length;
    final fresh = [
      for (final song in page.items)
        if (cursor.seen.add(song.id)) song,
    ];
    final last =
        fresh.isEmpty ||
        page.items.length < limit ||
        (page.totalRecordCount > 0 &&
            cursor.nextIndex >= page.totalRecordCount);
    return (fresh, last);
  }

  Future<void> _loadRest(int generation) async {
    final cursor = _cursor;
    if (cursor.loading || generation != _generation) return;
    cursor.loading = true;
    try {
      while (generation == _generation) {
        final current = state.valueOrNull;
        if (current == null || current.complete) return;
        final (items, last) = await _fetch(cursor, restPageSize);
        if (generation != _generation) return;
        final latest = state.valueOrNull ?? current;
        state = AsyncData(
          latest.copyWith(items: [...latest.items, ...items], complete: last),
        );
        if (last) return;
      }
    } on Object catch (error) {
      // Keep what is shown; scrolling to the end tries again.
      debugPrint('[LikedSongs] loading more failed: $error');
    } finally {
      cursor.loading = false;
    }
  }

  /// Resumes background loading if it stopped on an error.
  Future<void> loadMore() => _loadRest(_generation);

  void updateItem(LibraryItem updated) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.id == updated.id) updated else item,
        ],
      ),
    );
  }
}

final favouriteSongsListProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      FavouriteSongsNotifier,
      LikedSongsPage,
      Filter
    >(FavouriteSongsNotifier.new);

/// The sort chosen on the Liked songs page, kept between visits; null until
/// the user picks one (the page then uses [defaultLikedSongsFilter]).
class LikedSongsSortNotifier extends StateNotifier<Filter?> {
  LikedSongsSortNotifier(this._prefs, this._key)
    : super(decodeLikedSongsSort(_prefs?.getString(_key)));

  final SharedPreferences? _prefs;
  final String _key;

  @override
  set state(Filter? value) {
    super.state = value;
    final prefs = _prefs;
    if (prefs == null) return;
    unawaited(
      value == null
          ? prefs.remove(_key)
          : prefs.setString(
              _key,
              '${value.orderBy.name}:${value.desc ? 'desc' : 'asc'}',
            ),
    );
  }
}

Filter? decodeLikedSongsSort(String? raw) {
  if (raw == null) return null;
  final parts = raw.split(':');
  final field = EntityFilter.values.asNameMap()[parts.first];
  if (field == null) return null;
  return Filter(orderBy: field, desc: parts.length > 1 && parts[1] == 'desc');
}

final StateNotifierProvider<LikedSongsSortNotifier, Filter?>
likedSongsSortProvider = StateNotifierProvider<LikedSongsSortNotifier, Filter?>(
  (ref) {
    final liked = ref.watch(likedSongsPlaylistProvider);
    return LikedSongsSortNotifier(
      ref.watch(sharedPreferencesProvider).valueOrNull,
      playlistSortKey(
        ref.watch(currentServerIdProvider),
        liked?.id ?? 'liked-songs',
      ),
    );
  },
);
