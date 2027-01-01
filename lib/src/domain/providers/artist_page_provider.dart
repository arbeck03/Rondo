import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/artist/namesake_releases.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/catalog_cache_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The most songs read for an artist's numbers and for matching popular
/// tracks to the library.
const artistSongsLimit = 2000;

/// How many popular tracks are queued at a time while the queue fills.
const _fillChunk = 5;

/// The artist's own releases, newest first.
final AutoDisposeFutureProviderFamily<List<LibraryItem>, String>
artistAlbumsProvider = FutureProvider.autoDispose
    .family<List<LibraryItem>, String>((ref, artistId) async {
      final page = await ref
          .watch(mediaServerClientProvider)
          .getAlbums(
            LibraryQuery(
              sort: ItemSort.releaseDate,
              direction: SortDirection.descending,
              artistIds: [artistId],
            ),
          );
      return page.items;
    });

/// Other artists' releases the artist appears on, newest first.
final AutoDisposeFutureProviderFamily<List<LibraryItem>, String>
artistAppearsOnProvider = FutureProvider.autoDispose
    .family<List<LibraryItem>, String>((ref, artistId) async {
      final page = await ref
          .watch(mediaServerClientProvider)
          .getAlbums(
            LibraryQuery(
              sort: ItemSort.releaseDate,
              direction: SortDirection.descending,
              appearsOnArtistId: artistId,
            ),
          );
      return page.items;
    });

/// Every song of the artist in the library.
final AutoDisposeFutureProviderFamily<List<LibraryItem>, String>
artistSongsProvider = FutureProvider.autoDispose
    .family<List<LibraryItem>, String>((ref, artistId) async {
      final page = await ref
          .watch(mediaServerClientProvider)
          .getSongsOfSet(
            LibraryQuery(
              artistIds: [artistId],
              sort: ItemSort.albumOrder,
              limit: artistSongsLimit,
            ),
          );
      return page.items;
    });

/// The name the artist's Deezer ID is kept under beside the catalogue links.
/// The same as Deezer's own link when Deezer is the catalogue.
const _deezerLink = DeezerCatalogSource.sourceId;

Future<String?> _savedDeezerId(Ref ref, String artistId) async {
  try {
    final link = await ref
        .read(catalogCacheDatabaseProvider)
        .artistLink(artistId, _deezerLink);
    return link?.catalogId;
  } on Object {
    return null;
  }
}

Future<void> _keepDeezerId(
  CatalogCacheDatabase links,
  String artistId,
  String id,
) async {
  try {
    await links.saveArtistLink(artistId, _deezerLink, catalogId: id);
  } on Object catch (error) {
    debugPrint('[Artist] could not keep the Deezer ID: ${error.runtimeType}');
  }
}

/// The first of [lookups] to give an ID; null when none does. A lookup that
/// fails counts as one without an answer.
@visibleForTesting
Future<String?> firstIdOf(List<Future<String?>> lookups) {
  final first = Completer<String?>();
  var open = lookups.length;
  void done(String? id) {
    open--;
    if (first.isCompleted) return;
    if (id != null || open == 0) first.complete(id);
  }

  for (final lookup in lookups) {
    unawaited(lookup.then(done, onError: (Object _) => done(null)));
  }
  return first.future;
}

/// The artist's Deezer ID, kept for good once it is certain: the Deezer link
/// of the MusicBrainz artist, or the only Deezer artist of that name when the
/// two have an album in common, whichever is known first. Else the Deezer
/// artist with the same name and the most albums in common, which is a guess
/// and not kept.
final AutoDisposeFutureProviderFamily<String?, LibraryArtistKey>
deezerArtistIdProvider = FutureProvider.autoDispose
    .family<String?, LibraryArtistKey>((ref, key) async {
      final deezer = ref
          .watch(catalogSourcesProvider)
          .whereType<DeezerCatalogSource>()
          .firstOrNull;
      if (deezer == null) return null;
      final links = ref.watch(catalogCacheDatabaseProvider);
      if (await _savedDeezerId(ref, key.artistId) case final id?) return id;

      var gone = false;
      ref.onDispose(() => gone = true);
      final titles = ref.watch(
        libraryAlbumTitlesProvider(key.artistId).future,
      );
      final match = ref.watch(catalogMatchProvider(key).future);

      Future<String?> byLink() async {
        final found = await match;
        if (found == null || gone) return null;
        if (found.source == DeezerCatalogSource.sourceId) return found.id;
        final artist = await ref.watch(catalogArtistProvider(found).future);
        final id = artist?.additionalData['deezerId'];
        return id is String ? id : null;
      }

      Future<String?>? guess;
      Future<String?> byName() async {
        final albumTitles = await titles;
        final known = await deezer.artistKnownBy(
          key.name,
          albumTitles: albumTitles,
        );
        if (known != null) return known.id;
        // Start the album-overlap guess in parallel with MusicBrainz so we
        // don't wait for a second round of Deezer calls if MusicBrainz has no
        // Deezer link. Still gated on `await linked` below.
        guess = deezer
            .findArtist(key.name, albumTitles: albumTitles)
            .then((found) => found?.id, onError: (Object _) => null);
        return null;
      }

      final linked = byLink();
      final certain = await firstIdOf([linked, byName()]);
      if (certain != null) {
        await _keepDeezerId(links, key.artistId, certain);
        return certain;
      }
      // Without MusicBrainz's answer a guess would be a blind one.
      await linked;
      if (guess case final pending?) return pending;
      final found = await deezer.findArtist(
        key.name,
        albumTitles: await titles,
      );
      return found?.id;
    });

/// Everything on the artist's Deezer page, newest first, without compilations
/// (Deezer lists other artists' compilations the artist is on).
final AutoDisposeFutureProviderFamily<List<CatalogAlbum>, LibraryArtistKey>
_deezerPageProvider = FutureProvider.autoDispose
    .family<List<CatalogAlbum>, LibraryArtistKey>((ref, key) async {
      final deezer = _deezerOf(ref);
      if (deezer == null) return const [];
      final id = await ref.watch(deezerArtistIdProvider(key).future);
      if (id == null) return const [];
      return _deezerReleases(deezer, id);
    });

/// What the artist's releases are called, from the library and MusicBrainz;
/// null when MusicBrainz can't say, as the library alone is no discography.
final AutoDisposeFutureProviderFamily<Set<String>?, LibraryArtistKey>
_ownTitlesProvider = FutureProvider.autoDispose
    .family<Set<String>?, LibraryArtistKey>((ref, key) async {
      final library = ref.watch(
        libraryAlbumTitlesProvider(key.artistId).future,
      );
      final match = await ref.watch(catalogMatchProvider(key).future);
      if (match == null || match.source == DeezerCatalogSource.sourceId) {
        return null;
      }
      final listed = await ref.watch(catalogAlbumsProvider(match).future);
      return {
        for (final title in await library) releaseKeyOf(title),
        for (final album in listed) releaseKeyOf(album.title),
      }..remove('');
    });

/// How many releases are asked about at a time, and how long that takes at
/// least: Deezer answers 50 requests in 5 seconds, and a tapped song needs
/// some of them.
const _creditsAtOnce = 4;
const _creditsPause = Duration(milliseconds: 700);

/// The releases on the artist's Deezer page that are a namesake's, by ID: see
/// [namesakeReleases]. What it asks of Deezer is kept, so this takes its time
/// only once.
final AutoDisposeFutureProviderFamily<Set<String>, LibraryArtistKey>
namesakeReleasesProvider = FutureProvider.autoDispose
    .family<Set<String>, LibraryArtistKey>((ref, key) async {
      final deezer = _deezerOf(ref);
      if (deezer == null) return const {};
      var gone = false;
      ref.onDispose(() => gone = true);
      final idOf = ref.watch(deezerArtistIdProvider(key).future);
      final pageOf = ref.watch(_deezerPageProvider(key).future);
      final titles = await ref.watch(_ownTitlesProvider(key).future);
      final id = await idOf;
      if (id == null || titles == null) return const {};

      final known = <CatalogAlbum>[];
      final doubtful = <CatalogAlbum>[];
      for (final album in await pageOf) {
        (titles.contains(releaseKeyOf(album.title)) ? known : doubtful).add(
          album,
        );
      }
      if (doubtful.isEmpty || known.length < namesakeMinimumKnown) {
        return const {};
      }
      // Let popular tracks finish their single Deezer request before this
      // runs dozens of per-album credit lookups against the same rate limit.
      try {
        await ref.watch(_artistTopTracksProvider(key).future);
      } on Object {
        // Continue filtering releases even if top tracks failed.
      }
      if (gone) return const {};
      final credits = <String, ReleaseCredits>{};
      final asked = [...known.take(_knownAsked), ...doubtful];
      for (var i = 0; i < asked.length && !gone; i += _creditsAtOnce) {
        final watch = Stopwatch()..start();
        await Future.wait([
          for (final album in asked.skip(i).take(_creditsAtOnce))
            () async {
              final found = await deezer.credits(album.id);
              if (found != null) credits[album.id] = found;
            }(),
        ]);
        // Answers that were kept come at once and need no pause.
        if (watch.elapsedMilliseconds > 40) {
          final left = _creditsPause - watch.elapsed;
          if (left > Duration.zero) await Future<void>.delayed(left);
        }
      }
      return namesakeReleases(
        name: key.name,
        artistId: id,
        known: known,
        doubtful: doubtful,
        credits: credits,
      );
    });

/// The artist's labels are all there in this many of their releases.
const _knownAsked = 30;

/// The artist's releases on Deezer, newest first, without compilations and
/// without a namesake's. Those known to be the artist's come first; the rest
/// follow once they have been told apart. Everything, when nothing tells.
final AutoDisposeFutureProviderFamily<List<CatalogAlbum>, LibraryArtistKey>
deezerReleasesProvider = FutureProvider.autoDispose
    .family<List<CatalogAlbum>, LibraryArtistKey>((ref, key) async {
      final namesakes = ref.watch(namesakeReleasesProvider(key));
      final page = ref.watch(_deezerPageProvider(key).future);
      final own = ref
          .watch(_ownTitlesProvider(key).future)
          .then<Set<String>?>((titles) => titles)
          .onError((_, _) => null);
      final releases = await page;
      if (namesakes.hasError) return releases;
      if (namesakes.valueOrNull case final ids?) {
        return [
          for (final album in releases)
            if (!ids.contains(album.id)) album,
        ];
      }
      final titles = await own;
      if (titles == null) return releases;
      return [
        for (final album in releases)
          if (titles.contains(releaseKeyOf(album.title))) album,
      ];
    });

DeezerCatalogSource? _deezerOf(Ref ref) => ref
    .watch(catalogSourcesProvider)
    .whereType<DeezerCatalogSource>()
    .firstOrNull;

Future<List<CatalogAlbum>> _deezerReleases(
  DeezerCatalogSource deezer,
  String id,
) async {
  final albums = await deezer.albums(id);
  return [
    for (final album in albums)
      if (album.releaseType != CatalogReleaseType.compilation) album,
  ]..sort(newestCatalogAlbumFirst);
}

/// The Deezer ID of an artist the library lacks: its own when Deezer is the
/// catalogue, the Deezer link of the MusicBrainz artist, else the Deezer
/// artist with the same name and the most releases in common.
final AutoDisposeFutureProviderFamily<String?, CatalogKey>
catalogDeezerArtistIdProvider = FutureProvider.autoDispose
    .family<String?, CatalogKey>((ref, key) async {
      final deezer = _deezerOf(ref);
      if (deezer == null) return null;
      if (key.source == DeezerCatalogSource.sourceId) return key.id;
      if (key.id.startsWith(MusicBrainzCatalogSource.deezerPrefix)) {
        return key.id.substring(MusicBrainzCatalogSource.deezerPrefix.length);
      }
      final artist = await ref.watch(catalogArtistProvider(key).future);
      if (artist == null) return null;
      if (artist.additionalData['deezerId'] case final String id) return id;
      List<CatalogAlbum> releases;
      try {
        releases = await ref.watch(catalogAlbumsProvider(key).future);
      } on Object {
        releases = const [];
      }
      final found = await deezer.findArtist(
        artist.name,
        albumTitles: [for (final album in releases) album.title],
      );
      return found?.id;
    });

/// The releases on Deezer of an artist the library lacks, newest first,
/// without compilations.
final AutoDisposeFutureProviderFamily<List<CatalogAlbum>, CatalogKey>
catalogDeezerReleasesProvider = FutureProvider.autoDispose
    .family<List<CatalogAlbum>, CatalogKey>((ref, key) async {
      final deezer = _deezerOf(ref);
      if (deezer == null) return const [];
      final id = await ref.watch(catalogDeezerArtistIdProvider(key).future);
      if (id == null) return const [];
      return _deezerReleases(deezer, id);
    });

/// The releases of an artist the library lacks, as the catalogue lists them,
/// each with Deezer's cover where Deezer has the release: the Cover Art
/// Archive has no picture for many MusicBrainz releases. Also merges any
/// Deezer releases missing from MusicBrainz so artists with sparse MusicBrainz
/// entries still show their full discography.
final AutoDisposeProviderFamily<AsyncValue<List<CatalogAlbum>>, CatalogKey>
catalogArtistReleasesProvider = Provider.autoDispose
    .family<AsyncValue<List<CatalogAlbum>>, CatalogKey>((ref, key) {
      final releases = ref.watch(catalogAlbumsProvider(key));
      if (key.source == DeezerCatalogSource.sourceId) return releases;
      final deezer =
          ref.watch(catalogDeezerReleasesProvider(key)).valueOrNull ??
          const <CatalogAlbum>[];
      return releases.whenData((list) => _mergeCatalogReleases(list, deezer));
    });

List<CatalogAlbum> _mergeCatalogReleases(
  List<CatalogAlbum> primary,
  List<CatalogAlbum> deezer,
) {
  final covered = withDeezerCovers(primary, deezer);
  if (deezer.isEmpty) return covered;
  final seen = {for (final album in covered) releaseKeyOf(album.title)}
    ..remove('');
  final extra = <CatalogAlbum>[];
  for (final album in deezer) {
    final key = releaseKeyOf(album.title);
    if (key.isEmpty || !seen.add(key)) continue;
    extra.add(album);
  }
  if (extra.isEmpty) return covered;
  return [...covered, ...extra]..sort(newestCatalogAlbumFirst);
}

/// [releases] with the cover of the Deezer release of the same title (else
/// the same release in another edition) from [deezer].
@visibleForTesting
List<CatalogAlbum> withDeezerCovers(
  List<CatalogAlbum> releases,
  List<CatalogAlbum> deezer,
) {
  if (releases.isEmpty || deezer.isEmpty) return releases;
  final exact = <String, String>{};
  final edition = <String, String>{};
  // Newest first, so the oldest release of a title wins: the original
  // rather than a later reissue.
  for (final album in deezer) {
    final url = album.coverUrl;
    if (url == null || url.isEmpty) continue;
    exact[normalizeCatalogName(album.title)] = url;
    edition[releaseKeyOf(album.title)] = url;
  }
  return [
    for (final album in releases)
      switch (exact[normalizeCatalogName(album.title)] ??
          edition[releaseKeyOf(album.title)]) {
        final url? when url != album.coverUrl => CatalogAlbum(
          source: album.source,
          id: album.id,
          title: album.title,
          releaseType: album.releaseType,
          coverUrl: url,
          releaseDate: album.releaseDate,
          artistName: album.artistName,
          upc: album.upc,
          url: album.url,
          additionalData: album.additionalData,
        ),
        _ => album,
      },
  ];
}

/// Deezer's most played tracks of its artist, by ID: the list kept from last
/// time at once, however old, and made anew once today's is another one.
final AutoDisposeFutureProviderFamily<List<CatalogTopTrack>, String>
deezerTopTracksProvider = FutureProvider.autoDispose
    .family<List<CatalogTopTrack>, String>((ref, id) async {
      final deezer = _deezerOf(ref);
      if (deezer == null) return const [];
      var gone = false;
      ref.onDispose(() => gone = true);
      final saved = await deezer.savedTopTracks(id);
      if (saved == null) return deezer.topTracks(id);

      Future<void> refresh() async {
        String order(List<CatalogTopTrack> tracks) =>
            tracks.map((top) => top.track.id).join(',');
        try {
          final now = await deezer.topTracks(id);
          if (now.isEmpty || order(now) == order(saved.tracks)) return;
          // Only when it was kept: else this would go round for ever.
          final kept = await deezer.savedTopTracks(id);
          if (!gone && (kept?.fresh ?? false)) ref.invalidateSelf();
        } on Object catch (error) {
          // The kept list stays.
          debugPrint('[Artist] Deezer top tracks failed: ${error.runtimeType}');
        }
      }

      if (!saved.fresh) unawaited(refresh());
      return saved.tracks;
    });

/// The popular tracks of an artist the library lacks: Deezer's most played,
/// none of them owned.
final AutoDisposeFutureProviderFamily<ArtistPopular, CatalogKey>
catalogPopularProvider = FutureProvider.autoDispose
    .family<ArtistPopular, CatalogKey>((ref, key) async {
      final deezer = _deezerOf(ref);
      final id = deezer == null
          ? null
          : await ref.watch(catalogDeezerArtistIdProvider(key).future);
      final top = id == null
          ? const <CatalogTopTrack>[]
          : await ref.watch(deezerTopTracksProvider(id).future);
      return (
        tracks: popularTracks(top, const []),
        source: PopularSource.deezer,
      );
    });

/// Clears cached data for a library artist and invalidates every provider
/// feeding their page (albums, songs, popular tracks, latest release, similar
/// artists, and covers), returning once the core sections have reloaded.
Future<void> refreshLibraryArtist(
  WidgetRef ref,
  LibraryArtistKey key,
) async {
  final cache = ref.read(catalogCacheDatabaseProvider);
  final existingDeezerId = ref.read(deezerArtistIdProvider(key)).valueOrNull;
  final existingMatch = ref.read(catalogMatchProvider(key)).valueOrNull;
  try {
    if (existingDeezerId != null) {
      await cache.deleteCatalogArtistCache(
        DeezerCatalogSource.sourceId,
        existingDeezerId,
      );
    }
    if (existingMatch != null) {
      await cache.deleteCatalogArtistCache(
        existingMatch.source,
        existingMatch.id,
      );
    }
    await cache.deleteArtistLinks(key.artistId);
  } on Object catch (error) {
    debugPrint('[Artist] cache clear failed on refresh: $error');
  }

  ref
    ..invalidate(artistAlbumsProvider(key.artistId))
    ..invalidate(artistAppearsOnProvider(key.artistId))
    ..invalidate(artistSongsProvider(key.artistId))
    ..invalidate(libraryAlbumTitlesProvider(key.artistId))
    ..invalidate(catalogMatchProvider(key))
    ..invalidate(deezerArtistIdProvider(key))
    ..invalidate(_deezerPageProvider(key))
    ..invalidate(_ownTitlesProvider(key))
    ..invalidate(namesakeReleasesProvider(key))
    ..invalidate(deezerReleasesProvider(key))
    ..invalidate(_artistTopTracksProvider(key))
    ..invalidate(artistPopularProvider(key))
    ..invalidate(similarArtistsProvider(key))
    ..invalidate(artistReleaseCoversProvider(key))
    ..invalidate(preparedPopularProvider(key));
  if (existingDeezerId != null) {
    ref.invalidate(deezerTopTracksProvider(existingDeezerId));
  }
  if (existingMatch != null) {
    ref
      ..invalidate(catalogArtistProvider(existingMatch))
      ..invalidate(catalogAlbumsProvider(existingMatch))
      ..invalidate(catalogRelatedArtistsProvider(existingMatch));
  }

  await Future.wait([
    ref.read(artistAlbumsProvider(key.artistId).future).catchError((_) => const <LibraryItem>[]),
    ref.read(artistAppearsOnProvider(key.artistId).future).catchError((_) => const <LibraryItem>[]),
    ref.read(artistPopularProvider(key).future).catchError((_) => (tracks: const <PopularTrack>[], source: PopularSource.server)),
    ref.read(deezerReleasesProvider(key).future).catchError((_) => const <CatalogAlbum>[]),
  ]);
}

/// Clears cached data for a catalog artist and invalidates every provider
/// feeding their page (profile, releases, popular tracks, latest release, and
/// similar artists), returning once the core sections have reloaded.
Future<void> refreshCatalogArtist(
  WidgetRef ref,
  CatalogKey key,
) async {
  final cache = ref.read(catalogCacheDatabaseProvider);
  final existingDeezerId =
      ref.read(catalogDeezerArtistIdProvider(key)).valueOrNull ??
      (key.source == DeezerCatalogSource.sourceId ? key.id : null);
  try {
    await cache.deleteCatalogArtistCache(key.source, key.id);
    if (existingDeezerId != null) {
      await cache.deleteCatalogArtistCache(
        DeezerCatalogSource.sourceId,
        existingDeezerId,
      );
    }
  } on Object catch (error) {
    debugPrint('[Artist] catalog cache clear failed on refresh: $error');
  }

  ref
    ..invalidate(catalogArtistProvider(key))
    ..invalidate(catalogAlbumsProvider(key))
    ..invalidate(catalogDeezerArtistIdProvider(key))
    ..invalidate(catalogDeezerReleasesProvider(key))
    ..invalidate(catalogArtistReleasesProvider(key))
    ..invalidate(catalogPopularProvider(key))
    ..invalidate(catalogRelatedArtistsProvider(key))
    ..invalidate(preparedCatalogPopularProvider(key));
  if (existingDeezerId != null) {
    ref.invalidate(deezerTopTracksProvider(existingDeezerId));
  }

  await Future.wait([
    ref.read(catalogArtistProvider(key).future).catchError((_) => null),
    ref.read(catalogAlbumsProvider(key).future).catchError((_) => const <CatalogAlbum>[]),
    ref.read(catalogPopularProvider(key).future).catchError((_) => (tracks: const <PopularTrack>[], source: PopularSource.deezer)),
  ]);
}

/// What stands for an artist the library lacks where a library item is
/// wanted: the popular tracks' set, the list pages. Its ID goes to no server.
LibraryItem catalogArtistItem(CatalogArtist artist) => LibraryItem(
  id: 'catalog-artist:${artist.source}:${artist.id}',
  name: artist.name,
  kind: ItemKind.artist,
);

/// What a cover picture is known by: Navidrome names an album's cover
/// `al-<album id>_<picture version>`, so two albums showing one picture share
/// the version.
String? _pictureOf(LibraryItem album) {
  final id = album.images.primary;
  if (id == null || id.isEmpty) return null;
  final cut = id.lastIndexOf('_');
  return id.startsWith('al-') && cut > 0 ? id.substring(cut + 1) : id;
}

/// The artist's releases that show the same picture as another of them:
/// the server's stand-in for a release without a cover of its own (Navidrome
/// takes an image of the artist's folder for them).
@visibleForTesting
Set<String> releasesWithSharedCover(Iterable<LibraryItem> albums) {
  final byPicture = <String, List<String>>{};
  for (final album in albums) {
    final picture = _pictureOf(album);
    if (picture != null) byPicture.putIfAbsent(picture, () => []).add(album.id);
  }
  return {
    for (final ids in byPicture.values)
      if (ids.toSet().length > 1) ...ids,
  };
}

/// A better cover for each release whose own is shared with another
/// release: a song's own picture (embedded in the file), else the cover
/// Deezer has for the release.
@visibleForTesting
Map<String, Uri> betterReleaseCovers({
  required List<LibraryItem> albums,
  required List<LibraryItem> songs,
  required List<CatalogAlbum> deezer,
  required Uri? Function(LibraryItem song) songArt,
}) {
  final shared = releasesWithSharedCover(albums);
  if (shared.isEmpty) return const {};
  final ownArt = <String, LibraryItem>{};
  for (final song in songs) {
    final albumId = song.albumId;
    final art = song.images.primary;
    if (albumId == null || !shared.contains(albumId) || art == null) continue;
    // `al-…` is the album's picture again; anything else is the file's own.
    if (art.startsWith('al-')) continue;
    ownArt.putIfAbsent(albumId, () => song);
  }
  final exact = <String, String>{};
  final edition = <String, String>{};
  for (final album in deezer.reversed) {
    final url = album.coverUrl;
    if (url == null || url.isEmpty) continue;
    exact[normalizeCatalogName(album.title)] = url;
    edition[releaseKeyOf(album.title)] = url;
  }
  return {
    for (final album in albums)
      if (shared.contains(album.id))
        if (_better(album, ownArt, exact, edition, songArt) case final uri?)
          album.id: uri,
  };
}

Uri? _better(
  LibraryItem album,
  Map<String, LibraryItem> ownArt,
  Map<String, String> exact,
  Map<String, String> edition,
  Uri? Function(LibraryItem song) songArt,
) {
  if (ownArt[album.id] case final song?) {
    if (songArt(song) case final uri?) return uri;
  }
  final url =
      exact[normalizeCatalogName(album.name)] ??
      edition[releaseKeyOf(album.name)];
  return url == null ? null : Uri.tryParse(url);
}

/// Better covers for the artist's own releases, by album ID: see
/// [betterReleaseCovers]. Empty until the releases are in.
final AutoDisposeProviderFamily<Map<String, Uri>, LibraryArtistKey>
artistReleaseCoversProvider = Provider.autoDispose
    .family<Map<String, Uri>, LibraryArtistKey>((ref, key) {
      final albums = ref.watch(artistAlbumsProvider(key.artistId)).valueOrNull;
      if (albums == null) return const {};
      if (releasesWithSharedCover(albums).isEmpty) return const {};
      final songs =
          ref.watch(artistSongsProvider(key.artistId)).valueOrNull ??
          const <LibraryItem>[];
      final deezer = ref.watch(catalogSourcesProvider).isEmpty
          ? const <CatalogAlbum>[]
          : ref.watch(deezerReleasesProvider(key)).valueOrNull ??
                const <CatalogAlbum>[];
      final images = ref.read(imageServiceProvider);
      return betterReleaseCovers(
        albums: albums,
        songs: songs,
        deezer: deezer,
        songArt: images.ownArtUri,
      );
    });

/// One release on the artist page: the library's, or one only Deezer has.
typedef ArtistRelease = ({LibraryItem? owned, CatalogAlbum? missing});

/// What a release is known by across editions: "Homework (25th Anniversary
/// Edition)" and "Homework" are the same release.
String releaseKeyOf(String title) =>
    normalizeCatalogName(catalogEditionlessTitle(title));

/// The library's copy of [album], any edition of it.
LibraryItem? libraryCopyOf(CatalogAlbum album, List<LibraryItem> owned) {
  final key = releaseKeyOf(album.title);
  if (key.isEmpty) return null;
  return owned.where((item) => releaseKeyOf(item.name) == key).firstOrNull;
}

/// The releases of [deezer] the library has no edition of, each once (the
/// first edition), newest first.
List<CatalogAlbum> releasesOutsideLibrary(
  List<CatalogAlbum> deezer,
  List<LibraryItem> owned,
) {
  final have = {for (final item in owned) releaseKeyOf(item.name)};
  final first = <String, CatalogAlbum>{};
  for (final album in deezer) {
    final key = releaseKeyOf(album.title);
    if (key.isEmpty || have.contains(key)) continue;
    final seen = first[key];
    if (seen == null || _earlier(album, seen)) first[key] = album;
  }
  return first.values.toList()..sort(newestCatalogAlbumFirst);
}

bool _earlier(CatalogAlbum a, CatalogAlbum b) {
  final left = a.releaseDate;
  final right = b.releaseDate;
  if (left == null) return false;
  return right == null || left.isBefore(right);
}

/// One popular track: Deezer's record of it with the library's copy, or only
/// one of the two.
@immutable
class PopularTrack {
  const PopularTrack({this.top, this.song})
    : assert(top != null || song != null, 'a track needs a source');

  /// Deezer's track and its album; null for the server's own top songs.
  final CatalogTopTrack? top;

  /// The library's song, when it has it.
  final LibraryItem? song;

  bool get inLibrary => song != null;

  String get title => song?.name ?? top!.track.title;

  String get albumTitle => song?.albumName ?? top?.album.title ?? '';

  Duration get duration {
    final own = song?.duration ?? Duration.zero;
    return own > Duration.zero ? own : top?.track.duration ?? Duration.zero;
  }

  /// The key a lookup in progress is shown under.
  String get key => top != null
      ? '${top!.track.source}:${top!.track.id}'
      : 'song:${song!.id}';
}

/// Where the popular tracks came from.
enum PopularSource { deezer, server }

typedef ArtistPopular = ({List<PopularTrack> tracks, PopularSource source});

/// The artist's most played tracks on Deezer; null when Deezer doesn't know
/// the artist.
final AutoDisposeFutureProviderFamily<List<CatalogTopTrack>?, LibraryArtistKey>
_artistTopTracksProvider = FutureProvider.autoDispose
    .family<List<CatalogTopTrack>?, LibraryArtistKey>((ref, key) async {
      final id = await ref.watch(deezerArtistIdProvider(key).future);
      return id == null
          ? null
          : await ref.watch(deezerTopTracksProvider(id).future);
    });

/// The artist's popular tracks: Deezer's most played, each matched to the
/// library's copy; the server's top songs when Deezer can't be asked or
/// doesn't know the artist.
final AutoDisposeFutureProviderFamily<ArtistPopular, LibraryArtistKey>
artistPopularProvider = FutureProvider.autoDispose
    .family<ArtistPopular, LibraryArtistKey>((ref, key) async {
      // Matched to the library once its songs are in, which can take a while
      // for an artist with many albums: the list is shown before that.
      final songs = ref.watch(currentUserProvider) == null
          ? const <LibraryItem>[]
          : ref.watch(artistSongsProvider(key.artistId)).valueOrNull ??
                const <LibraryItem>[];
      final deezer = ref
          .watch(catalogSourcesProvider)
          .whereType<DeezerCatalogSource>()
          .firstOrNull;
      if (deezer != null) {
        try {
          final namesakes =
              ref.watch(namesakeReleasesProvider(key)).valueOrNull ??
              const <String>{};
          final top = await ref.watch(_artistTopTracksProvider(key).future);
          if (top != null && top.isNotEmpty) {
            return (
              tracks: popularTracks([
                for (final entry in top)
                  if (!namesakes.contains(entry.album.id)) entry,
              ], songs),
              source: PopularSource.deezer,
            );
          }
        } on Object catch (error) {
          debugPrint('[Artist] Deezer top tracks failed: ${error.runtimeType}');
        }
      }
      final top = await ref
          .read(mediaServerClientProvider)
          .getTopSongs(
            LibraryItem(
              id: key.artistId,
              name: key.name,
              kind: ItemKind.artist,
            ),
            limit: 50,
          );
      return (
        tracks: [for (final song in top) PopularTrack(song: song)],
        source: PopularSource.server,
      );
    });

/// How many popular tracks have their albums looked up on Octo while the
/// artist page is open.
const preparedPopularCount = 10;

/// Looks up on Octo the albums of the artist's first popular tracks the
/// library lacks while the page is open, so that a tap need not wait for it.
/// Watched by the page.
final AutoDisposeFutureProviderFamily<void, LibraryArtistKey>
preparedPopularProvider = FutureProvider.autoDispose
    .family<void, LibraryArtistKey>((ref, key) async {
      if (!ref.watch(octoProvider.select((octo) => octo.isReady))) return;
      var cancelled = false;
      ref.onDispose(() => cancelled = true);
      final popular = await ref.watch(artistPopularProvider(key).future);
      if (cancelled || popular.source != PopularSource.deezer) return;
      // Until the library's songs are in, each track is looked for on the
      // server first. When they are, the list is made anew and this starts
      // over, asking nothing it already knows.
      final matched =
          ref.read(currentUserProvider) == null ||
          ref.read(artistSongsProvider(key.artistId)).hasValue;
      await ref
          .read(popularPlaybackProvider.notifier)
          .prepare(popular.tracks, () => cancelled, matched: matched);
    });

/// [preparedPopularProvider] for an artist the library lacks.
final AutoDisposeFutureProviderFamily<void, CatalogKey>
preparedCatalogPopularProvider = FutureProvider.autoDispose
    .family<void, CatalogKey>((ref, key) async {
      if (!ref.watch(octoProvider.select((octo) => octo.isReady))) return;
      var cancelled = false;
      ref.onDispose(() => cancelled = true);
      final popular = await ref.watch(catalogPopularProvider(key).future);
      if (cancelled) return;
      await ref
          .read(popularPlaybackProvider.notifier)
          .prepare(popular.tracks, () => cancelled);
    });

/// [top] without repeats of one song (a single and its album cut), each
/// with the library's copy from [songs] when there is one.
@visibleForTesting
List<PopularTrack> popularTracks(
  List<CatalogTopTrack> top,
  List<LibraryItem> songs,
) {
  final seen = <String>{};
  final used = <String>{};
  final tracks = <PopularTrack>[];
  for (final entry in top) {
    final base = foldTitle(entry.track.title).base;
    if (base.isNotEmpty && !seen.add(base)) continue;
    final song = ownedSongOf(entry.track, songs, exclude: used);
    if (song != null) used.add(song.id);
    tracks.add(PopularTrack(top: entry, song: song));
  }
  return tracks;
}

/// The song of [songs] that is [track]: the same title, version notes and
/// all, and about as long; else the one song with its base title.
@visibleForTesting
LibraryItem? ownedSongOf(
  CatalogTrack track,
  List<LibraryItem> songs, {
  Set<String> exclude = const {},
}) {
  bool close(LibraryItem song) =>
      track.duration <= Duration.zero ||
      song.duration <= Duration.zero ||
      (song.duration - track.duration).abs() <= const Duration(seconds: 15);
  final free = [
    for (final song in songs)
      if (!exclude.contains(song.id) && close(song)) song,
  ];
  final exact = free.where((song) => sameTitle(song.name, track.title));
  if (exact.isNotEmpty) return exact.first;
  final base = foldTitle(track.title).base;
  if (base.isEmpty) return null;
  final loose = [
    for (final song in free)
      if (foldTitle(song.name).base == base) song,
  ];
  // The same song on several albums is still the one song.
  final titles = {for (final song in loose) foldTitle(song.name).key};
  return titles.length == 1 ? loose.first : null;
}

/// Plays an artist's popular tracks: the library's copies from the media
/// server, the rest through Octo. The state is the [PopularTrack.key] being
/// looked up, if one is.
class PopularPlaybackNotifier extends StateNotifier<String?> {
  PopularPlaybackNotifier(this._ref) : super(null);

  final Ref _ref;
  var _request = 0;

  bool get _octo => _ref.read(octoProvider).isReady;

  /// Whether [track] can be played as a whole song now.
  bool canPlay(PopularTrack track) => track.inLibrary || _octo;

  /// Starts [tracks] at [index] as soon as that one is found, then fills in
  /// the others around it in order. Tracks only Deezer has are skipped
  /// without Octo.
  Future<void> play(
    LibraryItem artist,
    List<PopularTrack> tracks,
    int index,
  ) async {
    final pressed = tracks[index];
    if (!canPlay(pressed)) return;
    final request = ++_request;
    final set = popularSetOf(artist);
    final playback = _ref.read(playbackProvider.notifier);

    if (!_octo || tracks.every((track) => track.inLibrary)) {
      final songs = [
        for (final track in tracks)
          if (track.song case final song?) song,
      ];
      await playback.play(pressed.song!, songs, set);
      return;
    }

    state = pressed.key;
    final LibraryItem first;
    int? generation;
    var filling = false;
    try {
      final found = await _itemOf(pressed, quiet: false);
      if (found == null || request != _request) return;
      first = found;
      generation = await playback.play(
        first,
        [first],
        set,
        fillBefore: index > 0,
        fillAfter: index + 1 < tracks.length,
      );
      if (generation == null || request != _request) return;
      filling = true;
    } finally {
      if (request == _request && mounted) state = null;
      if (!filling && generation != null) playback.cancelFill(generation);
    }
    await _fill(tracks, index, first, generation);
  }

  Future<void> _fill(
    List<PopularTrack> tracks,
    int index,
    LibraryItem anchor,
    int generation,
  ) async {
    final playback = _ref.read(playbackProvider.notifier);
    bool stale() => !mounted || playback.queueGeneration != generation;
    final queued = {anchor.id};
    final after = tracks.skip(index + 1).iterator;
    final before = tracks.take(index).toList().reversed.iterator;
    var first = anchor;

    /// The next [count] tracks that can be played, and whether there are more.
    Future<(List<LibraryItem>, bool)> resolve(
      Iterator<PopularTrack> from,
      int count,
    ) async {
      final items = <LibraryItem>[];
      while (items.length < count) {
        if (stale() || !from.moveNext()) return (items, false);
        final item = await _itemOf(from.current, quiet: true);
        if (item != null && queued.add(item.id)) items.add(item);
      }
      return (items, true);
    }

    Future<void> addAfter(QueueFill fill, int count) async {
      final (items, more) = await resolve(after, count);
      await playback.completeQueue(
        anchor,
        generation: generation,
        after: items,
      );
      fill.after = more;
    }

    Future<void> addBefore(QueueFill fill, int count) async {
      final (items, more) = await resolve(before, count);
      await playback.completeQueue(
        first,
        generation: generation,
        before: items.reversed.toList(),
      );
      fill.before = more;
      final songs = {
        for (final song in _ref.read(playbackProvider).songs) song.id,
      };
      first =
          items.where((item) => songs.contains(item.id)).lastOrNull ?? first;
    }

    try {
      await playback.fillQueue(generation, (fill) async {
        fill
          ..after = index + 1 < tracks.length
          ..before = index > 0;
        // The songs "next" and "previous" lead to come first.
        await addAfter(fill, 1);
        await addBefore(fill, 1);
        while (fill.after && !stale()) {
          await addAfter(fill, _fillChunk);
        }
        while (fill.before && !stale()) {
          await addBefore(fill, _fillChunk);
        }
      });
    } on Object catch (error) {
      debugPrint('[Artist] filling the queue failed: ${error.runtimeType}');
    }
  }

  /// Whether the library has [top], asked with what Deezer's list says of it.
  Future<LibraryCheck> _checkOf(CatalogTopTrack top) => checkLibrary(
    _ref,
    CatalogAlbumDetail(album: top.album, tracks: [top.track]),
    [0],
  );

  /// Looks up on Octo, one after another, the first [preparedPopularCount] of
  /// [tracks] the library lacks, and warms each one's stream. Stops once
  /// [cancelled] says so or a track is pressed, so a tap never waits behind
  /// more than the one request under way.
  /// Unless they are [matched] to the library already, each is looked for
  /// there first.
  Future<void> prepare(
    List<PopularTrack> tracks,
    bool Function() cancelled, {
    bool matched = true,
  }) async {
    final request = _request;
    bool stop() => cancelled() || !mounted || request != _request || !_octo;
    final albums = <CatalogKey>{};
    final wanted = tracks.take(preparedPopularCount);
    for (final track in wanted) {
      final top = track.top;
      if (track.inLibrary || top == null || albums.contains(top.album.key)) {
        continue;
      }
      if (stop()) return;
      final session = _ref.read(octoProvider.notifier).session;
      if (session == null) return;
      final (library, (detail, wanted)) = await (
        matched ? Future.value(const LibraryCheck()) : _checkOf(top),
        _albumOf(top),
      ).wait;
      if (stop()) return;
      if (!library.isExternal(top.track.key)) continue;
      albums.add(top.album.key);
      final album = detail.album;
      try {
        final queries = ExternalPlaybackNotifier.queriesOf(detail);
        await session.resolver.prepare(
          album: album.title,
          albumArtist: album.artistName ?? '',
          tracks: queries,
          octoId: octoIdOf(album),
          search: false,
        );
        // Warm this track's first byte, the one a tap here would play.
        final index = detail.tracks.indexWhere((t) => t.key == wanted.key);
        if (index >= 0) {
          final id = await session.resolver.cached(queries[index]);
          if (id != null && !library.songs.containsKey(id)) {
            unawaited(
              session.relay.prefetch(
                ExternalPlaybackNotifier.externalSong(
                  id,
                  album,
                  queries[index],
                ),
              ),
            );
          }
        }
      } on Object catch (error) {
        // The tap will try again, and say so if it fails too.
        debugPrint(
          '[Artist] preparing popular tracks failed: '
          '${error.runtimeType}',
        );
        return;
      }
    }
  }

  /// The Octo item for a track the library lacks, for its menu; says why
  /// when there is none.
  Future<LibraryItem?> externalItemOf(PopularTrack track) async {
    if (track.song case final song?) return song;
    final request = ++_request;
    state = track.key;
    try {
      return await _itemOf(track, quiet: false);
    } finally {
      if (request == _request && mounted) state = null;
    }
  }

  /// The queue item for [track]: the library's song, else the Octo one.
  Future<LibraryItem?> _itemOf(
    PopularTrack track, {
    required bool quiet,
  }) async {
    if (track.song case final song?) return song;
    final top = track.top;
    if (top == null || !_octo) return null;
    final external = _ref.read(externalPlaybackProvider.notifier);
    final (check, (detail, wanted)) = await (
      _checkOf(top),
      _albumOf(top),
    ).wait;
    if (check.owned[top.track.key] case final song?) return song;
    // One that could not be made is made again, never taken for a no.
    final library = check.unchecked.isEmpty ? check : null;
    return quiet
        ? external.quietItemFor(detail, wanted, library: library)
        : external.itemFor(detail, wanted, library: library);
  }

  /// [top]'s whole album, for Octo to find it by, with the track as the album
  /// lists it; the track alone when the album can't be read.
  Future<(CatalogAlbumDetail, CatalogTrack)> _albumOf(
    CatalogTopTrack top,
  ) async {
    final alone = CatalogAlbumDetail(album: top.album, tracks: [top.track]);
    final source = _ref.read(
      installedCatalogSourcesProvider.select(
        (sources) => sources.where((s) => s.id == top.album.source).firstOrNull,
      ),
    );
    if (source == null) return (alone, top.track);
    try {
      final detail = await source.album(top.album.id);
      if (detail == null) return (alone, top.track);
      final track =
          detail.tracks.where((t) => t.id == top.track.id).firstOrNull ??
          detail.tracks
              .where(
                (t) =>
                    sameTitle(t.title, top.track.title) &&
                    (t.duration - top.track.duration).abs() <=
                        const Duration(seconds: 5),
              )
              .firstOrNull;
      return track == null ? (alone, top.track) : (detail, track);
    } on Object {
      return (alone, top.track);
    }
  }

  /// The set the popular tracks play from. Its ID is Rondo's own and goes to
  /// no server.
  static LibraryItem popularSetOf(LibraryItem artist) => LibraryItem(
    id: 'popular:${artist.id}',
    name: '${artist.name} · Popular',
    kind: ItemKind.playlist,
    octoExternal: true,
  );
}

final popularPlaybackProvider =
    StateNotifierProvider<PopularPlaybackNotifier, String?>(
      PopularPlaybackNotifier.new,
    );
