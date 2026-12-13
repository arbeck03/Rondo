import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';

/// Albums downloaded whole, plus every album that has at least one song on
/// the phone (a single song, or one picked up by a playlist such as Liked
/// Songs), most recent first.
final downloadedAlbumsProvider = FutureProvider<List<DownloadedAlbum>>((
  ref,
) async {
  ref.watch(downloadsRevisionProvider);
  final database = ref.watch(downloadDatabaseProvider);
  final (albums, songs) = await (
    database.getDownloadedAlbums(),
    database.getCompletedSongs(),
  ).wait;
  return mergeDownloadedAlbums(albums, songs);
});

List<DownloadedAlbum> mergeDownloadedAlbums(
  List<DownloadedAlbum> albums,
  List<DownloadedSong> songs,
) {
  final whole = {for (final album in albums) album.item.id};
  final partial = groupBy(
    songs.where((song) {
      final albumId = song.item.albumId;
      return albumId != null && albumId.isNotEmpty && !whole.contains(albumId);
    }),
    (song) => song.item.albumId!,
  );
  return [
    ...albums,
    for (final MapEntry(key: id, value: albumSongs) in partial.entries)
      _albumOf(id, albumSongs),
  ]..sort((a, b) => b.downloadDate.compareTo(a.downloadDate));
}

DownloadedAlbum _albumOf(String id, List<DownloadedSong> songs) {
  final first = songs.first.item;
  return DownloadedAlbum(
    item: LibraryItem(
      id: id,
      name: first.albumName ?? '',
      kind: ItemKind.album,
      albumArtist: first.albumArtist,
      albumArtists: first.albumArtists,
      artists: first.albumArtists.isNotEmpty
          ? first.albumArtists
          : first.artists,
      productionYear: first.productionYear,
      // The songs carry the album's cover.
      images: ImageRefs(
        primary: first.images.albumPrimary ?? first.images.primary,
      ),
    ),
    sizeInBytes: songs.map((song) => song.sizeInBytes).sum,
    downloadDate: songs.map((song) => song.downloadDate).max,
  );
}
