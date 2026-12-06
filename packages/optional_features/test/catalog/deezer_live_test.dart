// Opt-in, read-only check against the real Deezer API:
//
//   RONDO_SMOKE=1 dart test test/catalog/deezer_live_test.dart
import 'dart:io';

import 'package:optional_features/catalog.dart';
import 'package:test/test.dart';

void main() {
  final skip = Platform.environment['RONDO_SMOKE'] == '1'
      ? false
      : 'set RONDO_SMOKE=1 to call api.deezer.com';

  test('search, artist, albums, album detail and preview work', () async {
    final source = DeezerCatalogSource(userAgent: 'Rondo smoke test');

    final artist = await source.findArtist(
      'Radiohead',
      albumTitles: ['OK Computer', 'Kid A'],
    );
    expect(artist?.name, 'Radiohead');

    final albums = await source.albums(artist!.id);
    expect(albums.length, greaterThan(10));

    final found = await source.searchAlbums('Radiohead OK Computer', limit: 5);
    final detail = await source.album(found.first.id);
    expect(detail?.album.upc, isNotNull);
    expect(detail!.tracks, isNotEmpty);

    final preview = await source.previewUrl(detail.tracks.first.id);
    expect(preview?.scheme, 'https');

    expect(await source.relatedArtists(artist.id, limit: 5), isNotEmpty);
  }, skip: skip);
}
