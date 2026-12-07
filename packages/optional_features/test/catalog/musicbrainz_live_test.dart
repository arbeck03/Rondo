// Opt-in, read-only check against the real MusicBrainz and Deezer APIs:
//
//   RONDO_SMOKE=1 dart test test/catalog/musicbrainz_live_test.dart
import 'dart:io';

import 'package:optional_features/catalog.dart';
import 'package:test/test.dart';

void main() {
  final skip = Platform.environment['RONDO_SMOKE'] == '1'
      ? false
      : 'set RONDO_SMOKE=1 to call musicbrainz.org and api.deezer.com';

  test(
    'same-name artists stay apart; albums, tracks and previews load',
    () async {
      final source = MusicBrainzCatalogSource(
        userAgent: 'Rondo smoke test (https://github.com/arbeck03/Rondo)',
      );

      // There are several artists called Nirvana; the album titles pick the
      // US band, whose discography must not contain the UK band's albums.
      final nirvana = await source.findArtist(
        'Nirvana',
        albumTitles: ['Nevermind', 'In Utero', 'Bleach'],
      );
      expect(nirvana?.id, '5b11f4ce-a62d-471e-81fc-a69a8278c7da');

      final albums = await source.albums(nirvana!.id);
      final titles = albums.map((album) => album.title).toSet();
      expect(titles, containsAll(['Nevermind', 'In Utero', 'Bleach']));
      expect(titles, isNot(contains('The Story of Simon Simopath')));

      final detail = await source.album(
        albums.firstWhere((album) => album.title == 'Nevermind').id,
      );
      expect(detail!.tracks.length, greaterThanOrEqualTo(12));
      expect(detail.album.upc, isNotNull);
      final previewed = detail.tracks.where((track) => track.hasPreview);
      expect(previewed, isNotEmpty);
      expect((await source.previewUrl(previewed.first.id))?.scheme, 'https');

      final full = await source.artist(nirvana.id);
      expect(full?.pictureUrl, isNotNull);
      final related = await source.relatedArtists(nirvana.id, limit: 3);
      expect(related, isNotEmpty);
      final resolved = await source.albums(related.first.id);
      expect(resolved, isNotEmpty);
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
