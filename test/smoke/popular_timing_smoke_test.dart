// Opt-in timing of what the artist page's popular tracks wait for, on a real
// library: the library's songs of the artist, the MusicBrainz match, the
// Deezer artist and its top tracks.
//
//   RONDO_SMOKE=1 RONDO_TEST_SERVER_ENV=… flutter test test/smoke/popular_timing_smoke_test.dart
//
// Output is limited to artist names, counts and times.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_authenticator.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';

Map<String, String> _readEnv() {
  final path =
      Platform.environment['RONDO_TEST_SERVER_ENV'] ??
      '${Platform.environment['HOME']}/.config/rondo/test-server.env';
  final file = File(path);
  if (!file.existsSync()) return const {};
  return {
    for (final line in file.readAsLinesSync())
      if (line.contains('=') && !line.trimLeft().startsWith('#'))
        line.substring(0, line.indexOf('=')).trim(): line
            .substring(line.indexOf('=') + 1)
            .trim()
            .replaceAll(RegExp(r'''^["']|["']$'''), ''),
  };
}

Future<T> _timed<T>(String label, Future<T> Function() run) async {
  final watch = Stopwatch()..start();
  try {
    return await run();
  } finally {
    // ignore: avoid_print
    print('  $label: ${watch.elapsedMilliseconds} ms');
  }
}

void main() {
  final env = _readEnv();
  final enabled = Platform.environment['RONDO_SMOKE'] == '1';
  final skip = !enabled
      ? 'set RONDO_SMOKE=1 to run'
      : env['RONDO_TEST_SERVER'] == null
      ? 'no test server configured'
      : null;

  test(
    'popular tracks timing',
    () async {
      final serverUrl = env['RONDO_TEST_SERVER']!;
      final session = await SubsonicAuthenticator(Dio()).signIn(
        UserCredentials(
          username: env['RONDO_TEST_USER']!,
          pw: env['RONDO_TEST_PASSWORD']!,
          serverUrl: serverUrl,
        ),
        serverUrl: serverUrl,
      );
      final client = SubsonicClient(
        dio: Dio(),
        baseUrl: serverUrl,
        userId: session.userId,
        token: session.token,
        deviceId: 'rondo-smoke-test',
      );
      final artists = (await client.getArtists(const LibraryQuery())).items;
      final wanted =
          (Platform.environment['RONDO_ARTISTS'] ??
                  'Scorpions,Eminem,Linkin Park,Rammstein,Oxxxymiron')
              .split(',');
      for (final name in wanted) {
        final artist = artists.where((a) => a.name == name).firstOrNull;
        if (artist == null) continue;
        // ignore: avoid_print
        print('$name:');
        final key = libraryArtistKey(artist);
        final songs = await _timed(
          'library songs',
          () => client.getSongsOfSet(
            LibraryQuery(
              artistIds: [artist.id],
              sort: ItemSort.albumOrder,
              limit: 2000,
            ),
          ),
        );
        // ignore: avoid_print
        print(
          '    ${songs.items.length} songs, mbid ${key.musicBrainzId != null}',
        );
        final mb = MusicBrainzCatalogSource(userAgent: 'RondoSmoke/1.0');
        final match = await _timed(
          'MusicBrainz match',
          () => mb.findArtist(artist.name, musicBrainzId: key.musicBrainzId),
        );
        final deezerId = match?.additionalData['deezerId'] as String?;
        // ignore: avoid_print
        print('    deezer link ${deezerId != null}');
        final deezer = DeezerCatalogSource(userAgent: 'RondoSmoke/1.0');
        final id =
            deezerId ??
            (await _timed(
              'Deezer find',
              () => deezer.findArtist(artist.name),
            ))?.id;
        if (id == null) continue;
        final top = await _timed('Deezer top', () => deezer.topTracks(id));
        // ignore: avoid_print
        print('    ${top.length} top tracks');
      }
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
