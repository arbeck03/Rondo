// Opt-in: which releases on real artists' Deezer pages are taken for a
// namesake's, going by MusicBrainz alone. Reads only.
//
//   RONDO_SMOKE=1 flutter test test/smoke/namesake_releases_smoke_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/artist/namesake_releases.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:optional_features/catalog.dart';

const _artists = [
  ('BOOKER', '3039afbc-31d8-40e0-bcd6-d5bd8d7a51e1', '4448623'),
];

void main() {
  test(
    'releases of others',
    () async {
      final brainz = MusicBrainzCatalogSource(userAgent: 'RondoSmoke/1.0');
      final deezer = DeezerCatalogSource(userAgent: 'RondoSmoke/1.0');
      for (final (name, mbid, id) in _artists) {
        final (listed, page) = await (
          brainz.albums(mbid),
          deezer.albums(id),
        ).wait;
        final titles = {for (final album in listed) releaseKeyOf(album.title)};
        final known = [
          for (final album in page)
            if (titles.contains(releaseKeyOf(album.title))) album,
        ];
        final doubtful = [
          for (final album in page)
            if (!titles.contains(releaseKeyOf(album.title))) album,
        ];
        final credits = <String, ReleaseCredits>{};
        final asked = [...known.take(30), ...doubtful];
        for (var i = 0; i < asked.length; i += 4) {
          await Future.wait([
            for (final album in asked.skip(i).take(4))
              deezer.credits(album.id).then((found) {
                if (found != null) credits[album.id] = found;
              }),
            Future<void>.delayed(const Duration(milliseconds: 700)),
          ]);
        }
        final others = namesakeReleases(
          name: name,
          artistId: id,
          known: known,
          doubtful: doubtful,
          credits: credits,
        );
        // ignore: avoid_print
        print(
          '$name: ${page.length} on Deezer, ${known.length} known, '
          '${credits.length}/${asked.length} read, ${others.length} of others',
        );
        for (final album in doubtful) {
          // ignore: avoid_print
          print(
            '  ${others.contains(album.id) ? 'OTHER' : 'keep '} '
            '${album.title} | ${credits[album.id]?.label}',
          );
        }
        expect(others, isNotEmpty);
      }
    },
    skip: Platform.environment['RONDO_SMOKE'] == '1' ? null : 'RONDO_SMOKE=1',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
