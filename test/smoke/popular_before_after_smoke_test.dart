// Opt-in: what the popular tracks wait for, the old way beside the new, with
// nothing remembered (a first visit). Reads only.
//
//   RONDO_SMOKE=1 RONDO_TEST_SERVER_ENV=… [RONDO_OCTO_URL=https://…] \\
//     flutter test test/smoke/popular_before_after_smoke_test.dart
//
// Output is limited to artist and song names, counts and times.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/octo_resolver.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_authenticator.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _env = () {
  final file = File(Platform.environment['RONDO_TEST_SERVER_ENV'] ?? '');
  if (!file.existsSync()) return const <String, String>{};
  return {
    for (final line in file.readAsLinesSync())
      if (line.contains('=') && !line.trimLeft().startsWith('#'))
        line.substring(0, line.indexOf('=')).trim(): line
            .substring(line.indexOf('=') + 1)
            .trim()
            .replaceAll(RegExp(r'''^["']|["']$'''), ''),
  };
}();

// ignore: avoid_print
void _say(String line) => print(line);

Future<(T, int)> _timed<T>(Future<T> Function() run) async {
  final watch = Stopwatch()..start();
  final value = await run();
  return (value, watch.elapsedMilliseconds);
}

int _median(List<int> values) => ([...values]..sort())[values.length ~/ 2];

void main() {
  final skip = Platform.environment['RONDO_SMOKE'] != '1' || _env.isEmpty
      ? 'set RONDO_SMOKE=1 and RONDO_TEST_SERVER_ENV'
      : null;
  final octoUrl = Platform.environment['RONDO_OCTO_URL'];

  test(
    'the Deezer ID',
    () async {
      final url = _env['RONDO_TEST_SERVER']!;
      final session = await SubsonicAuthenticator(Dio()).signIn(
        UserCredentials(
          username: _env['RONDO_TEST_USER']!,
          pw: _env['RONDO_TEST_PASSWORD']!,
          serverUrl: url,
        ),
        serverUrl: url,
      );
      final client = SubsonicClient(
        dio: Dio(),
        baseUrl: url,
        userId: session.userId,
        token: session.token,
        deviceId: 'rondo-smoke-test',
      );
      final all = (await client.getArtists(const LibraryQuery())).items;
      final step = (all.length / 12).ceil();
      final sample = [
        for (var i = step ~/ 2; i < all.length; i += step) all[i],
      ];
      final before = <int>[];
      final after = <int>[];
      var certain = 0;
      var wrong = 0;
      for (final artist in sample) {
        final key = libraryArtistKey(artist);
        final (page, titlesMs) = await _timed(
          () => client.getAlbums(
            LibraryQuery(artistIds: [artist.id], limit: 200),
          ),
        );
        final titles = [for (final album in page.items) album.name];
        final (match, linkMs) = await _timed(
          () => MusicBrainzCatalogSource(userAgent: 'RondoSmoke/1.0')
              .findArtist(
                key.name,
                albumTitles: titles,
                musicBrainzId: key.musicBrainzId,
              )
              .then<CatalogArtist?>((a) => a)
              .onError((_, _) => null),
        );
        final (named, nameMs) = await _timed(
          () => DeezerCatalogSource(
            userAgent: 'RondoSmoke/1.0',
          ).artistKnownBy(key.name, albumTitles: titles),
        );
        final linked = match?.additionalData['deezerId'];
        if (named != null) certain++;
        if (named != null && linked is String && linked != named.id) {
          wrong++;
          _say('  DIFFERS ${artist.name}: link $linked, name ${named.id}');
        }
        before.add(titlesMs + linkMs);
        after.add(
          titlesMs + (named != null && nameMs < linkMs ? nameMs : linkMs),
        );
        _say(
          '  ${artist.name}: titles $titlesMs, MusicBrainz $linkMs, '
          'by name $nameMs ${named == null ? 'unsure' : 'certain'}',
        );
      }
      _say(
        'ID: before ${_median(before)} ms, after ${_median(after)} ms (median '
        'of ${sample.length}); certain by name $certain, wrong $wrong',
      );
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test(
    'finding a tapped track on Octo',
    () async {
      SharedPreferences.setMockInitialValues({});
      OctoResolver fresh(String scope) => OctoResolver(
        client: OctoClient(
          baseUrl: octoUrl!,
          credentials: SubsonicCredentials.fromPassword(
            username: _env['RONDO_TEST_USER']!,
            password: _env['RONDO_TEST_PASSWORD']!,
          ),
        ),
        cache: OctoIdCache(scope: scope),
      );
      final deezer = DeezerCatalogSource(userAgent: 'RondoSmoke/1.0');
      final times = {false: <int>[], true: <int>[]};
      final found = {false: 0, true: 0};
      var turn = 0;
      for (final artist
          in (Platform.environment['RONDO_DEEZER_ARTISTS'] ?? '4937924,1424821')
              .split(',')) {
        final top = await deezer.topTracks(artist);
        final albums = <String>{};
        for (final entry
            in top.where((entry) => albums.add(entry.album.id)).take(2)) {
          final detail = await deezer.album(entry.album.id);
          final index =
              detail?.tracks.indexWhere((t) => t.id == entry.track.id) ?? -1;
          if (detail == null || index < 0) continue;
          final queries = ExternalPlaybackNotifier.queriesOf(detail);
          // Turn about, as the second has the server's own cache to help it.
          final directFirst = (turn++).isEven;
          final line = StringBuffer('  ${entry.track.title}:');
          for (final direct in [directFirst, !directFirst]) {
            final (id, ms) = await _timed(() async {
              try {
                final ids = await fresh('$turn $direct').resolveAlbum(
                  album: detail.album.title,
                  albumArtist: detail.album.artistName ?? '',
                  tracks: queries,
                  pressed: queries[index].key,
                  octoId: direct
                      ? OctoResolver.deezerAlbumId(detail.album.id)
                      : null,
                );
                return ids[queries[index].key];
              } on OctoException {
                return null;
              }
            });
            times[direct]!.add(ms);
            if (id != null) found[direct] = found[direct]! + 1;
            line.write(
              ' ${direct ? 'new' : 'old'} $ms ms ${id == null ? 'MISS' : 'ok'}',
            );
            await Future<void>.delayed(const Duration(milliseconds: 350));
          }
          _say('$line');
        }
      }
      _say(
        'Octo: before ${_median(times[false]!)} ms (${found[false]} found), '
        'after ${_median(times[true]!)} ms (${found[true]} found), '
        'median of ${times[true]!.length}',
      );
    },
    skip: skip ?? (octoUrl == null ? 'set RONDO_OCTO_URL' : null),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
