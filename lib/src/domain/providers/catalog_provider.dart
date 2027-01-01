import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/http/user_agent.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_payload.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/catalog_cache_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:optional_features/catalog.dart';

export 'package:optional_features/catalog.dart';

/// A library artist; `musicBrainzId` is the server's, when it has one, and
/// lets the catalogue find the artist without guessing from the name.
typedef LibraryArtistKey = ({
  String artistId,
  String name,
  String? musicBrainzId,
});

typedef SimilarArtist = ({CatalogArtist artist, LibraryItem? owned});

LibraryArtistKey libraryArtistKey(LibraryItem artist) => (
  artistId: artist.id,
  name: artist.name,
  musicBrainzId: musicBrainzIds(
    artist.externalIds[ExternalIdProvider.musicBrainzArtist],
  ).firstOrNull,
);

const similarArtistsLimit = 20;
const noMatchRetryAfter = Duration(days: 7);

final installedCatalogSourcesProvider = Provider<List<CatalogSource>>((ref) {
  final cache = ref.watch(catalogCacheDatabaseProvider);
  unawaited(_pruneQuietly(cache));
  return catalogSources(cache: cache, userAgent: rondoUserAgent());
});

final catalogAvailableProvider = Provider<bool>(
  (ref) => ref.watch(installedCatalogSourcesProvider).isNotEmpty,
);

final catalogSourcesProvider = Provider<List<CatalogSource>>((ref) {
  if (ref.watch(isOfflineProvider)) return const [];
  if (!ref.watch(settingProvider(AppSetting.catalogDiscovery))) {
    return const [];
  }
  return ref.watch(installedCatalogSourcesProvider);
});

final ProviderFamily<CatalogSource?, String> catalogSourceProvider =
    Provider.family<CatalogSource?, String>(
      (ref, id) => ref
          .watch(catalogSourcesProvider)
          .where((source) => source.id == id)
          .firstOrNull,
    );

final ProviderFamily<CatalogBrand?, String> catalogBrandProvider =
    Provider.family<CatalogBrand?, String>(
      (ref, id) => ref
          .watch(installedCatalogSourcesProvider)
          .where((source) => source.id == id)
          .firstOrNull
          ?.brand,
    );

final AutoDisposeFutureProviderFamily<List<String>, String>
libraryAlbumTitlesProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, artistId) async {
      if (ref.watch(currentUserProvider) == null) return const [];
      final albums = await ref.watch(artistAlbumsProvider(artistId).future);
      return [for (final album in albums) album.name];
    });

final AutoDisposeFutureProviderFamily<CatalogKey?, LibraryArtistKey>
catalogMatchProvider = FutureProvider.autoDispose
    .family<CatalogKey?, LibraryArtistKey>((ref, key) async {
      final source = ref.watch(catalogSourcesProvider).firstOrNull;
      if (source == null) return null;
      if (ref.watch(currentUserProvider) == null) return null;

      final links = ref.watch(catalogCacheDatabaseProvider);
      final link = await _readLink(links, key.artistId, source.id);
      if (link != null) {
        final catalogId = link.catalogId;
        if (catalogId != null) return (source: source.id, id: catalogId);
        if (DateTime.now().difference(link.checkedAt) < noMatchRetryAfter) {
          return null;
        }
      }

      final titles = await ref.watch(
        libraryAlbumTitlesProvider(key.artistId).future,
      );
      final match = await source.findArtist(
        key.name,
        albumTitles: titles,
        musicBrainzId: key.musicBrainzId,
      );
      await _saveLink(links, key.artistId, source.id, match?.id);
      return match?.key;
    });

/// The catalogue's full record of an artist, with the photo and fans that
/// search results may lack.
final AutoDisposeFutureProviderFamily<CatalogArtist?, CatalogKey>
catalogArtistProvider = FutureProvider.autoDispose
    .family<CatalogArtist?, CatalogKey>((ref, key) async {
      final source = ref.watch(catalogSourceProvider(key.source));
      return source?.artist(key.id);
    });

final AutoDisposeFutureProviderFamily<List<SimilarArtist>, LibraryArtistKey>
similarArtistsProvider = FutureProvider.autoDispose
    .family<List<SimilarArtist>, LibraryArtistKey>((ref, key) async {
      final match = await ref.watch(catalogMatchProvider(key).future);
      if (match == null) return const [];
      return ref.watch(catalogRelatedArtistsProvider(match).future);
    });

final AutoDisposeFutureProviderFamily<List<SimilarArtist>, CatalogKey>
catalogRelatedArtistsProvider = FutureProvider.autoDispose
    .family<List<SimilarArtist>, CatalogKey>((ref, key) async {
      final source = ref.watch(catalogSourceProvider(key.source));
      if (source == null) return const [];

      final related = await source.relatedArtists(
        key.id,
        limit: similarArtistsLimit,
      );
      if (ref.watch(currentUserProvider) == null) {
        return [for (final artist in related) (artist: artist, owned: null)];
      }

      final client = ref.watch(mediaServerClientProvider);
      final owned = await Future.wait(
        related.map((artist) => libraryArtistNamed(client, artist.name)),
      );
      return [
        for (var i = 0; i < related.length; i++)
          (artist: related[i], owned: owned[i]),
      ];
    });

/// The artist name shared by most or all [albums] (at least 75% of those with
/// an artist name), or null when albums come from mixed artists.
String? dominantCatalogArtist(Iterable<CatalogAlbum> albums) {
  final counts = <String, int>{};
  final names = <String, String>{};
  var total = 0;
  for (final album in albums) {
    final raw = album.artistName?.trim();
    if (raw == null || raw.isEmpty) continue;
    final key = normalizeCatalogName(raw);
    if (key.isEmpty) continue;
    total++;
    counts[key] = (counts[key] ?? 0) + 1;
    names.putIfAbsent(key, () => raw);
  }
  if (total == 0) return null;
  final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
  return top.value / total >= 0.75 ? names[top.key] : null;
}

final AutoDisposeFutureProvider<List<CatalogArtist>>
catalogArtistSearchProvider = FutureProvider.autoDispose<List<CatalogArtist>>(
  (ref) async {
    final sources = ref.watch(catalogSourcesProvider);
    final source = sources.firstOrNull;
    if (source == null) return const [];
    final query = ref.watch(searchProvider)?.trim() ?? '';
    if (query.isEmpty) return const [];
    final deezer = sources.whereType<DeezerCatalogSource>().firstOrNull;
    // Deezer ranks artists by popularity (fan count) and returns full
    // discographies & photos; MusicBrainz ranks purely by text score and can
    // put obscure namesakes or sparse entries ahead of major artists.
    final primary = deezer ?? source;
    List<CatalogArtist> artists;
    try {
      artists = await primary.searchArtists(query);
    } on Object {
      artists = const [];
    }
    final key = searchKey(query);
    var hasMatch = artists.any(
      (artist) => nameMatch(key, artist.name) >= 0.45,
    );
    if (!hasMatch && primary != source) {
      try {
        final fallback = await source.searchArtists(query);
        if (fallback.isNotEmpty) {
          artists = [...artists, ...fallback];
          hasMatch = artists.any(
            (artist) => nameMatch(key, artist.name) >= 0.45,
          );
        }
      } on Object {
        // Keep whatever primary returned.
      }
    }
    if (hasMatch) return artists;
    // When artist search missed a typo that album search caught (e.g. all
    // returned albums belong to one artist), look that artist up directly so
    // the artist always appears first.
    final albums = await ref.watch(catalogAlbumSearchProvider.future);
    final dominant = dominantCatalogArtist(albums);
    if (dominant == null) return artists;
    final dominantKey = normalizeCatalogName(dominant);
    if (artists.any((a) => normalizeCatalogName(a.name) == dominantKey)) {
      return artists;
    }
    try {
      final recovered = await primary.searchArtists(dominant, limit: 10);
      final matched = [
        for (final artist in recovered)
          if (normalizeCatalogName(artist.name) == dominantKey) artist,
      ];
      if (matched.isNotEmpty) return [...matched, ...artists];
    } on Object {
      // Keep whatever artist search originally returned.
    }
    return artists;
  },
);

List<SimilarArtist> catalogArtistsOutsideLibrary(
  List<CatalogArtist> found,
  Iterable<LibraryItem> library,
) {
  final owned = {for (final item in library) normalizeCatalogName(item.name)};
  final seen = <CatalogKey>{};
  // Artists who share a name are different artists, so each is kept.
  return [
    for (final artist in found)
      if (normalizeCatalogName(artist.name) case final name
          when name.isNotEmpty && !owned.contains(name) && seen.add(artist.key))
        (artist: artist, owned: null),
  ];
}

final AutoDisposeFutureProvider<List<CatalogAlbum>> catalogAlbumSearchProvider =
    FutureProvider.autoDispose<List<CatalogAlbum>>((ref) async {
      final source = ref.watch(catalogSourcesProvider).firstOrNull;
      if (source == null) return const [];
      final query = ref.watch(searchProvider)?.trim() ?? '';
      if (query.isEmpty) return const [];
      return source.searchAlbums(query);
    });

/// The albums in [found] that the library doesn't have, one per edition.
///
/// A library album covers a catalogue album when their titles match after
/// dropping edition words ("Deluxe", "Remastered 2011", bracketed notes) and
/// their artists match, or either artist is unknown.
List<CatalogAlbum> catalogAlbumsOutsideLibrary(
  List<CatalogAlbum> found,
  Iterable<LibraryItem> library,
) {
  final owned = <String, Set<String>>{};
  for (final item in library) {
    final title = normalizeCatalogName(catalogEditionlessTitle(item.name));
    if (title.isEmpty) continue;
    final artist = item.albumArtist ?? item.artistLabel;
    (owned[title] ??= {}).add(normalizeCatalogName(artist));
  }
  final seen = <String>{};
  return [
    for (final album in found)
      if (normalizeCatalogName(catalogEditionlessTitle(album.title))
          case final title when title.isNotEmpty)
        if (normalizeCatalogName(album.artistName ?? '') case final artist)
          if (!_owns(owned[title], artist) && seen.add('$artist/$title')) album,
  ];
}

bool _owns(Set<String>? artists, String artist) {
  if (artists == null) return false;
  return artist.isEmpty || artists.contains('') || artists.contains(artist);
}

final _editionSuffix = RegExp(
  r'\s*(?:[\(\[][^\)\]]*[\)\]]|-\s*[^-]*\b(?:remaster(?:ed)?|deluxe|edition|version|anniversary|expanded|bonus)\b[^-]*)\s*$',
  caseSensitive: false,
);

/// [title] without trailing edition notes: "OK Computer (Remastered)" and
/// "OK Computer - 20th Anniversary Edition" both become "OK Computer".
String catalogEditionlessTitle(String title) {
  var current = title.trim();
  while (true) {
    final next = current.replaceFirst(_editionSuffix, '').trim();
    if (next == current || next.isEmpty) return current;
    current = next;
  }
}

final AutoDisposeFutureProviderFamily<List<CatalogAlbum>, CatalogKey>
catalogAlbumsProvider = FutureProvider.autoDispose
    .family<List<CatalogAlbum>, CatalogKey>((ref, key) async {
      final source = ref.watch(catalogSourceProvider(key.source));
      return source == null ? const [] : source.albums(key.id);
    });

final AutoDisposeFutureProviderFamily<CatalogAlbumDetail?, CatalogKey>
catalogAlbumProvider = FutureProvider.autoDispose
    .family<CatalogAlbumDetail?, CatalogKey>((ref, key) async {
      final source = ref.watch(catalogSourceProvider(key.source));
      return source?.album(key.id);
    });

const Set<CatalogReleaseType> missingAlbumTypes = {
  CatalogReleaseType.album,
  CatalogReleaseType.ep,
};

final AutoDisposeFutureProviderFamily<List<CatalogAlbum>, LibraryArtistKey>
missingAlbumsProvider = FutureProvider.autoDispose
    .family<List<CatalogAlbum>, LibraryArtistKey>((ref, key) async {
      final match = await ref.watch(catalogMatchProvider(key).future);
      if (match == null) return const [];
      final titles = await ref.watch(
        libraryAlbumTitlesProvider(key.artistId).future,
      );
      final albums = await ref.watch(catalogAlbumsProvider(match).future);
      return missingAlbums(albums, ownedTitles: titles);
    });

List<CatalogAlbum> missingAlbums(
  List<CatalogAlbum> albums, {
  required Iterable<String> ownedTitles,
}) {
  final owned = {for (final title in ownedTitles) normalizeCatalogName(title)};
  final seen = <String>{};
  final missing = <CatalogAlbum>[];
  for (final album in albums) {
    if (!missingAlbumTypes.contains(album.releaseType)) continue;
    final title = normalizeCatalogName(album.title);
    final base = normalizeCatalogName(_baseTitle(album.title));
    if (owned.contains(title) || owned.contains(base)) continue;
    if (!seen.add(base)) continue;
    missing.add(album);
  }
  return missing..sort(newestCatalogAlbumFirst);
}

int newestCatalogAlbumFirst(CatalogAlbum a, CatalogAlbum b) {
  final left = a.releaseDate;
  final right = b.releaseDate;
  if (left == null && right == null) return 0;
  if (left == null || right == null) return left == null ? 1 : -1;
  return right.compareTo(left);
}

String _baseTitle(String title) =>
    title.replaceAll(RegExp(r'\s*[\(\[][^\)\]]*[\)\]]\s*$'), '').trim();

/// The artist called [name]: the library's, or else the one of [source] (or
/// [fallbackSources]). When [catalogArtistId] is known (e.g. from a Deezer
/// album record), it resolves that exact artist directly before falling back
/// to a name search.
Future<({LibraryItem? owned, CatalogArtist? catalog})> artistPageNamed(
  MediaServerClient client,
  CatalogSource? source,
  String name, {
  String? catalogArtistId,
  List<CatalogSource> fallbackSources = const [],
}) async {
  final owned = await libraryArtistNamed(client, name);
  if (owned != null) return (owned: owned, catalog: null);

  final sources = <CatalogSource>[
    ?source,
    for (final s in fallbackSources)
      if (s.id != source?.id) s,
  ];
  // Prefer Deezer when multiple sources are available and no explicit primary
  // source was passed.
  if (source == null && sources.length > 1) {
    sources.sort(
      (a, b) => (a is DeezerCatalogSource ? 0 : 1) -
          (b is DeezerCatalogSource ? 0 : 1),
    );
  }

  if (catalogArtistId != null &&
      catalogArtistId.isNotEmpty &&
      source != null) {
    try {
      final exact = await source.artist(catalogArtistId);
      if (exact != null) return (owned: null, catalog: exact);
    } on Object {
      // Fall through to search by name.
    }
  }

  final wanted = normalizeCatalogName(name);
  final queryKey = searchKey(name);
  for (final candidateSource in sources) {
    try {
      final found = await candidateSource.searchArtists(name);
      if (found.isEmpty) continue;
      final exact = [
        for (final artist in found)
          if (normalizeCatalogName(artist.name) == wanted) artist,
      ];
      if (exact.isNotEmpty) {
        exact.sort((a, b) => b.fans.compareTo(a.fans));
        return (owned: null, catalog: exact.first);
      }
      final close = [
        for (final artist in found)
          if (nameMatch(queryKey, artist.name) >= 0.65) artist,
      ];
      if (close.isNotEmpty) {
        close.sort((a, b) => b.fans.compareTo(a.fans));
        return (owned: null, catalog: close.first);
      }
    } on Object {
      continue;
    }
  }
  return (owned: null, catalog: null);
}

Future<LibraryItem?> libraryArtistNamed(
  MediaServerClient client,
  String name,
) async {
  final wanted = normalizeCatalogName(name);
  if (wanted.isEmpty) return null;
  // Navidrome ranks joint credits ("Artist, Guest") above the artist itself,
  // so a prolific artist can sit 25 results down: read on page by page.
  // When duplicate artists share the exact name, prefer the one with the
  // largest discography (most albums, then songs).
  const pageSize = 100;
  LibraryItem? best;
  int richness(LibraryItem item) =>
      (item.albumCount ?? 0) * 1000 + (item.songCount ?? 0);
  try {
    for (var start = 0; start < 5 * pageSize; start += pageSize) {
      final page = await client.searchArtists(
        SearchQuery(term: name, limit: pageSize, startIndex: start),
      );
      for (final item in page.items) {
        if (normalizeCatalogName(item.name) != wanted) continue;
        if (best == null || richness(item) > richness(best)) {
          best = item;
        }
      }
      if (page.items.length < pageSize) break;
    }
    return best;
  } on Object {
    return best;
  }
}

Future<CatalogArtistLink?> _readLink(
  CatalogCacheDatabase links,
  String artistId,
  String source,
) async {
  try {
    return await links.artistLink(artistId, source);
  } on Object catch (error) {
    debugPrint('[Catalog] could not read artist link: $error');
    return null;
  }
}

Future<void> _saveLink(
  CatalogCacheDatabase links,
  String artistId,
  String source,
  String? catalogId,
) async {
  try {
    await links.saveArtistLink(artistId, source, catalogId: catalogId);
  } on Object catch (error) {
    debugPrint('[Catalog] could not save artist link: $error');
  }
}

Future<void> _pruneQuietly(CatalogCacheDatabase cache) async {
  try {
    await cache.prune();
  } on Object catch (error) {
    debugPrint('[Catalog] could not prune the cache: $error');
  }
}
