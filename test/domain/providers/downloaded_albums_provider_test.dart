import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/downloaded_albums_provider.dart';

void main() {
  DownloadedSong song(String id, {String? albumId, int day = 1}) =>
      DownloadedSong(
        item: LibraryItem(
          id: id,
          name: id,
          kind: ItemKind.song,
          albumId: albumId,
          albumName: albumId == null ? null : 'Album $albumId',
          albumArtist: 'Artist',
          images: ImageRefs(primary: albumId == null ? null : 'al-$albumId'),
        ),
        filePath: '/music/$id.flac',
        sizeInBytes: 10,
        downloadDate: DateTime(2026, 12, day),
      );

  test('- shows albums of single songs next to whole albums', () {
    final whole = DownloadedAlbum(
      item: const LibraryItem(id: 'a', name: 'Whole', kind: ItemKind.album),
      sizeInBytes: 100,
      downloadDate: DateTime(2026, 12, 2),
    );
    final merged = mergeDownloadedAlbums(
      [whole],
      [
        song('s1', albumId: 'a'),
        song('s2', albumId: 'b', day: 3),
        song('s3', albumId: 'b'),
        song('s4'),
      ],
    );

    expect(merged.map((album) => album.item.id), ['b', 'a']);
    final partial = merged.first;
    expect(partial.item.name, 'Album b');
    expect(partial.item.kind, ItemKind.album);
    expect(partial.item.albumArtist, 'Artist');
    expect(partial.sizeInBytes, 20);
    expect(partial.downloadDate, DateTime(2026, 12, 3));
    expect(partial.item.images.hasCover, isTrue);
    expect(partial.item.images.primary, 'al-b');
  });
}
