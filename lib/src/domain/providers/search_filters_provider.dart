import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/audio/audio_stream_profile.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/downloaded_songs_provider.dart';
import 'package:jplayer/src/domain/providers/search_items_providers.dart';
import 'package:jplayer/src/domain/providers/search_ranking_provider.dart';

/// The type tabs above search results (`B-SearchFiltered`).
enum SearchScope {
  all('All', null),
  playlists('Playlists', ItemList.playlists),
  albums('Albums', ItemList.albums),
  artists('Artists', ItemList.artists),
  songs('Songs', ItemList.songs);

  const SearchScope(this.label, this.category);

  final String label;

  /// The one result list this tab shows; null for All.
  final ItemList? category;

  String noun(int count) => switch (this) {
    SearchScope.all => count == 1 ? 'result' : 'results',
    SearchScope.playlists => count == 1 ? 'playlist' : 'playlists',
    SearchScope.albums => count == 1 ? 'album' : 'albums',
    SearchScope.artists => count == 1 ? 'artist' : 'artists',
    SearchScope.songs => count == 1 ? 'song' : 'songs',
  };
}

/// When a song or album came out, for the filter sheet's Released row.
enum ReleaseDecade {
  any('Any'),
  d2020s('2020s'),
  d2010s('2010s'),
  d2000s('2000s'),
  older('Older');

  const ReleaseDecade(this.label);

  final String label;

  bool contains(int? year) => switch (this) {
    ReleaseDecade.any => true,
    _ when year == null || year <= 0 => false,
    ReleaseDecade.d2020s => year >= 2020,
    ReleaseDecade.d2010s => year >= 2010 && year < 2020,
    ReleaseDecade.d2000s => year >= 2000 && year < 2010,
    ReleaseDecade.older => year < 2000,
  };
}

/// The search filters (`B-SearchFilterSheet`). Filtering happens on the
/// phone, over the results the server sent.
@immutable
class SearchFilters {
  const SearchFilters({
    this.downloaded = false,
    this.favourites = false,
    this.lossless = false,
    this.genre,
    this.released = ReleaseDecade.any,
  });

  final bool downloaded;
  final bool favourites;
  final bool lossless;
  final String? genre;
  final ReleaseDecade released;

  bool get isActive => count > 0;

  int get count =>
      (downloaded ? 1 : 0) +
      (favourites ? 1 : 0) +
      (lossless ? 1 : 0) +
      (genre == null ? 0 : 1) +
      (released == ReleaseDecade.any ? 0 : 1);

  /// Short names of the active filters, in the order the sheet lists them.
  List<String> get labels => [
    if (downloaded) 'Downloaded',
    if (favourites) 'Favourites',
    if (lossless) 'Lossless',
    ?genre,
    if (released != ReleaseDecade.any) released.label,
  ];

  SearchFilters copyWith({
    bool? downloaded,
    bool? favourites,
    bool? lossless,
    String? Function()? genre,
    ReleaseDecade? released,
  }) => SearchFilters(
    downloaded: downloaded ?? this.downloaded,
    favourites: favourites ?? this.favourites,
    lossless: lossless ?? this.lossless,
    genre: genre == null ? this.genre : genre(),
    released: released ?? this.released,
  );

  /// Whether any item of [category] could pass: artists have no genre, year
  /// or format, playlists only a download state.
  bool allows(ItemList category) => switch (category) {
    ItemList.songs => true,
    ItemList.albums => !lossless,
    ItemList.artists =>
      !downloaded &&
          !lossless &&
          genre == null &&
          released == ReleaseDecade.any,
    ItemList.playlists =>
      !favourites &&
          !lossless &&
          genre == null &&
          released == ReleaseDecade.any,
    ItemList.genres => !isActive,
  };

  bool matches(LibraryItem item, DownloadedIds downloads) {
    if (!isActive) return true;
    final category = switch (item.kind) {
      ItemKind.song => ItemList.songs,
      ItemKind.album => ItemList.albums,
      ItemKind.artist => ItemList.artists,
      ItemKind.playlist => ItemList.playlists,
      _ => ItemList.genres,
    };
    if (!allows(category)) return false;
    if (downloaded && !downloads.contains(item)) return false;
    if (favourites && !item.userData.isFavorite) return false;
    if (lossless && !isLosslessItem(item)) return false;
    final genre = this.genre?.toLowerCase();
    if (genre != null && !item.genres.any((g) => g.toLowerCase() == genre)) {
      return false;
    }
    return released.contains(item.productionYear);
  }

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.downloaded == downloaded &&
      other.favourites == favourites &&
      other.lossless == lossless &&
      other.genre == genre &&
      other.released == released;

  @override
  int get hashCode =>
      Object.hash(downloaded, favourites, lossless, genre, released);
}

bool isLosslessItem(LibraryItem item) => item.audioSources.any(
  (source) =>
      losslessCodecs.contains(source.codec?.toLowerCase()) ||
      losslessCodecs.contains(source.container?.toLowerCase()),
);

/// The ids of what is on the phone, for the Downloaded filter.
@immutable
class DownloadedIds {
  const DownloadedIds({
    this.songs = const {},
    this.albums = const {},
    this.playlists = const {},
  });

  final Set<String> songs;
  final Set<String> albums;
  final Set<String> playlists;

  bool contains(LibraryItem item) => switch (item.kind) {
    ItemKind.song => songs.contains(item.id),
    ItemKind.album => albums.contains(item.id),
    ItemKind.playlist => playlists.contains(item.id),
    _ => false,
  };
}

final downloadedIdsProvider = Provider<DownloadedIds>((ref) {
  final songs = ref.watch(downloadedSongsProvider).valueOrNull ?? const [];
  final collections = ref.watch(downloadedCollectionsProvider).valueOrNull;
  return DownloadedIds(
    songs: {for (final song in songs) song.item.id},
    albums: collections?.albums ?? const {},
    playlists: collections?.playlists ?? const {},
  );
});

final searchFiltersProvider = StateProvider<SearchFilters>(
  (ref) => const SearchFilters(),
);

final searchScopeProvider = StateProvider<SearchScope>(
  (ref) => SearchScope.all,
);

/// One result list after the filters, most likely pick first: what shows,
/// with its scores, and how many results the filters hid.
typedef FilteredSearchItems = ({
  List<LibraryItem> shown,
  List<RankedItem> ranked,
  int hidden,
});

final AutoDisposeProviderFamily<AsyncValue<FilteredSearchItems>, ItemList>
filteredSearchItemsProvider = Provider.autoDispose
    .family<AsyncValue<FilteredSearchItems>, ItemList>((ref, category) {
      final filters = ref.watch(searchFiltersProvider);
      final downloads = ref.watch(downloadedIdsProvider);
      final ranker = ref.watch(searchRankerProvider);
      return ref.watch(searchItemsProvider(category)).whenData((page) {
        final kept = !filters.isActive
            ? page.items
            : [
                for (final item in page.items)
                  if (filters.matches(item, downloads)) item,
              ];
        final ranked = ranker.rank(kept);
        return (
          shown: [for (final entry in ranked) entry.item],
          ranked: ranked,
          hidden: page.items.length - kept.length,
        );
      });
    });
