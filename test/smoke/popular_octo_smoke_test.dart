// Opt-in: how long the Octo lookup of each Deezer popular track takes, and
// how many are found, with an empty ID cache (a fresh install).
//
//   RONDO_SMOKE=1 RONDO_TEST_SERVER_ENV=… RONDO_OCTO_URL=https://… \
//     flutter test test/smoke/popular_octo_smoke_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/octo_resolver.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, String> _readEnv() {
  final file = File(Platform.environment['RONDO_TEST_SERVER_ENV'] ?? '');
  if (!file.existsSync()) return const {};
  return {
    for (final line in file.readAsLinesSync())
      if (line.contains('='))
        line.substring(0, line.indexOf('=')).trim(): line
            .substring(line.indexOf('=') + 1)
            .trim()
            .replaceAll(RegExp(r'''^["']|["']$'''), ''),
  };
}

void main() {
  final env = _readEnv();
  final octoUrl = Platform.environment['RONDO_OCTO_URL'];
  final skip = Platform.environment['RONDO_SMOKE'] != '1' || octoUrl == null
      ? 'set RONDO_SMOKE=1 and RONDO_OCTO_URL'
      : null;

  test(
    'popular tracks through Octo',
    () async {
      SharedPreferences.setMockInitialValues({});
      final client = OctoClient(
        baseUrl: octoUrl!,
        credentials: SubsonicCredentials.fromPassword(
          username: env['RONDO_TEST_USER']!,
          password: env['RONDO_TEST_PASSWORD']!,
        ),
      );
      final resolver = OctoResolver(
        client: client,
        cache: OctoIdCache(scope: 'smoke'),
      );
      final deezer = DeezerCatalogSource(userAgent: 'RondoSmoke/1.0');
      final ids = (Platform.environment['RONDO_DEEZER_ARTISTS'] ?? '4937924')
          .split(',');
      for (final artistId in ids) {
        final top = await deezer.topTracks(artistId);
        var found = 0;
        var total = 0;
        for (final entry in top.take(15)) {
          final watch = Stopwatch()..start();
          final detail =
              await deezer.album(entry.album.id) ??
              CatalogAlbumDetail(album: entry.album, tracks: [entry.track]);
          final albumMs = watch.elapsedMilliseconds;
          final wanted =
              detail.tracks.where((t) => t.id == entry.track.id).firstOrNull ??
              entry.track;
          final tracks = detail.tracks.contains(wanted)
              ? detail
              : CatalogAlbumDetail(album: entry.album, tracks: [entry.track]);
          final queries = ExternalPlaybackNotifier.queriesOf(tracks);
          final index = tracks.tracks.indexOf(wanted);
          String? id;
          Object? error;
          try {
            final result = await resolver.resolveAlbum(
              album: tracks.album.title,
              albumArtist: tracks.album.artistName ?? '',
              tracks: queries,
              pressed: queries[index].key,
            );
            id = result[queries[index].key];
          } on Object catch (e) {
            error = e;
          }
          total++;
          if (id != null) found++;
          // ignore: avoid_print
          print(
            '  ${id == null ? 'MISS' : 'ok  '} ${watch.elapsedMilliseconds} ms '
            '(deezer album $albumMs) ${entry.track.title} / '
            '${entry.album.title}${error == null ? '' : ' ERROR $error'}',
          );
        }
        // ignore: avoid_print
        print('artist $artistId: $found of $total found');
      }
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
