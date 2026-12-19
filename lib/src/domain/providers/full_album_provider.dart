import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_payload.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// A library album, as the catalogue is asked about it.
typedef LibraryAlbumKey = ({
  String albumId,
  String title,
  String artist,
  String? releaseId,
  int songCount,
});

LibraryAlbumKey libraryAlbumKey(LibraryItem album, {required int songCount}) =>
    (
      albumId: album.id,
      title: album.name,
      artist: album.albumArtist ?? album.artistLabel,
      releaseId: musicBrainzIds(
        album.externalIds[ExternalIdProvider.musicBrainzAlbum],
      ).firstOrNull,
      songCount: songCount,
    );

/// The whole of a library album as the catalogue knows it: the exact
/// MusicBrainz release when the files are tagged with one, else the Deezer
/// album with the same artist and title. Null when neither is found.
final AutoDisposeFutureProviderFamily<CatalogAlbumDetail?, LibraryAlbumKey>
fullAlbumProvider = FutureProvider.autoDispose
    .family<CatalogAlbumDetail?, LibraryAlbumKey>((ref, key) async {
      // Asked for by hand, so not held back by the Discover setting.
      if (ref.watch(isOfflineProvider)) return null;
      final sources = ref.watch(installedCatalogSourcesProvider);
      if (sources.isEmpty) return null;
      final musicBrainz = sources
          .whereType<MusicBrainzCatalogSource>()
          .firstOrNull;
      if (musicBrainz != null && key.releaseId != null) {
        try {
          final detail = await musicBrainz.albumOfRelease(key.releaseId!);
          if (detail != null && detail.tracks.isNotEmpty) return detail;
        } on Object catch (error) {
          debugPrint('[FullAlbum] release lookup failed: $error');
        }
      }
      final search = sources.first;
      final found = closestCatalogAlbum(
        await search.searchAlbums('${key.artist} ${key.title}', limit: 25),
        title: key.title,
        artist: key.artist,
        songCount: key.songCount,
      );
      if (found == null) return null;
      final source = sources.where((s) => s.id == found.source).firstOrNull;
      return source?.album(found.id);
    });

/// The album in [found] that is [title] by [artist]: the same title first,
/// edition notes and all ("Deluxe" has more songs), then the same title
/// without them. Of equals, the smallest one that still holds [songCount]
/// songs.
@visibleForTesting
CatalogAlbum? closestCatalogAlbum(
  List<CatalogAlbum> found, {
  required String title,
  required String artist,
  required int songCount,
}) {
  final byArtist = [
    for (final album in found)
      if (sameArtist(album.artistName ?? '', artist)) album,
  ];
  int tracks(CatalogAlbum album) =>
      (album.additionalData['tracks'] as num?)?.toInt() ?? 0;
  CatalogAlbum? best(Iterable<CatalogAlbum> albums) {
    final list = albums.toList();
    if (list.isEmpty) return null;
    final holding = list.where((a) => tracks(a) >= songCount).toList()
      ..sort((a, b) => tracks(a).compareTo(tracks(b)));
    return holding.firstOrNull ?? list.first;
  }

  final wanted = normalizeCatalogName(title);
  return best(
        byArtist.where((a) => normalizeCatalogName(a.title) == wanted),
      ) ??
      best(byArtist.where((a) => sameAlbum(a.title, title)));
}

/// One row of an album shown whole: the catalogue `track` with the library's
/// `song` of it, or with none when the library lacks it; or a library song
/// the catalogue doesn't list, with no `track`.
typedef FullAlbumRow = ({CatalogTrack? track, LibraryItem? song});

/// [detail]'s tracks in order, each the library's song when [songs] has it;
/// songs the catalogue doesn't list (bonus tracks of another edition) follow
/// at the end.
List<FullAlbumRow> fullAlbumRows(
  CatalogAlbumDetail detail,
  List<LibraryItem> songs,
) {
  final left = [...songs];
  final rows = <FullAlbumRow>[];
  for (final (index, track) in detail.tracks.indexed) {
    final song = _ownedSong(track, index + 1, left);
    if (song != null) left.remove(song);
    rows.add((track: track, song: song));
  }
  return [
    ...rows,
    for (final song in left) (track: null, song: song),
  ];
}

/// The song of [songs] that is [track]: same title (version notes included)
/// and a length within a few seconds; else, the same base title, when only
/// one song has it.
LibraryItem? _ownedSong(
  CatalogTrack track,
  int position,
  List<LibraryItem> songs,
) {
  bool close(LibraryItem song) =>
      track.duration <= Duration.zero ||
      song.duration <= Duration.zero ||
      (song.duration - track.duration).abs() <= const Duration(seconds: 15);

  final titled = [
    for (final song in songs)
      if (sameTitle(song.name, track.title) && close(song)) song,
  ];
  if (titled.isNotEmpty) {
    return titled.firstWhere(
      (song) => song.indexNumber == (track.trackNumber ?? position),
      orElse: () => titled.first,
    );
  }
  final base = foldTitle(track.title).base;
  final loose = [
    for (final song in songs)
      if (base.isNotEmpty && foldTitle(song.name).base == base && close(song))
        song,
  ];
  return loose.length == 1 ? loose.single : null;
}
