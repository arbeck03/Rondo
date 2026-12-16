// Opt-in check of recommendations on a real library (no listening
// history: similarity and taste from invented plays only).
//
//   RONDO_SMOKE=1 flutter test test/smoke
//
// Reads RONDO_TEST_SERVER, RONDO_TEST_USER and RONDO_TEST_PASSWORD from the
// file named by RONDO_TEST_SERVER_ENV (default ~/.config/rondo/test-server.env).
// Never put those values in the repository. Output is limited to counts and
// yes/no checks, so the server address and credentials do not reach logs.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:math';

import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_authenticator.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/params/params.dart';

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

void main() {
  final env = _readEnv();
  final enabled = Platform.environment['RONDO_SMOKE'] == '1';
  final skip = !enabled
      ? 'set RONDO_SMOKE=1 to run'
      : env['RONDO_TEST_SERVER'] == null
      ? 'no test server configured'
      : null;

  late SubsonicClient client;

  setUpAll(() async {
    if (skip != null) return;
    final serverUrl = env['RONDO_TEST_SERVER']!;
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    final session = await SubsonicAuthenticator(dio).signIn(
      UserCredentials(
        username: env['RONDO_TEST_USER']!,
        pw: env['RONDO_TEST_PASSWORD']!,
        serverUrl: serverUrl,
      ),
      serverUrl: serverUrl,
    );
    printOnFailure('signed in to a ${session.serverName} server');
    client = SubsonicClient(
      dio: Dio(),
      baseUrl: serverUrl,
      userId: session.userId,
      token: session.token,
      deviceId: 'rondo-smoke-test',
    );
  });

  test('- builds Infinite Play and daily mixes', skip: skip, () async {
    final songs = await fetchAllLibrarySongs(client.getAllSongs);
    final library = LibraryIndex(songs);
    print(
      'library: ${library.length} songs, ${library.byArtist.length} artists',
    );
    final families = <String, int>{};
    for (final song in library.songs) {
      final f = library.familyFor(song)?.name ?? 'none';
      families[f] = (families[f] ?? 0) + 1;
    }
    print('families: $families');

    final random = Random(7);
    final now = DateTime.now().toUtc();
    final picked = (library.songs.toList()..shuffle(random)).take(150);
    final plays = <PlayRecord>[
      for (final (i, song) in picked.indexed)
        (
          key: library.keyOf(song)!,
          at: now.subtract(Duration(hours: 6 + i * 3)),
        ),
    ];
    final recommender = Recommender(
      library: library,
      profile: TasteProfile.build(library: library, plays: plays, now: now),
      graph: ListeningGraph.fromPlays(plays, library),
      random: random,
    );
    final sw = Stopwatch()..start();
    for (final seed
        in library.songs.toList()
          ..shuffle(random)
          ..length = 3) {
      final next = recommender.continueFrom(
        seeds: [seed],
        pool: library.songs,
        count: 10,
      );
      print(
        '\nafter ${seed.artistLabel} – ${seed.name} '
        '(${library.familyFor(seed)?.name}):',
      );
      for (final song in next) {
        print(
          '  ${song.artistLabel} – ${song.name} '
          '(${library.familyFor(song)?.name})${recommender.isNew(song) ? ' new' : ''}',
        );
      }
    }
    print('\ninfinite play x3: ${sw.elapsedMilliseconds} ms');
    sw.reset();
    final mixes = recommender.dailyMixes();
    print('daily mixes: ${sw.elapsedMilliseconds} ms');
    for (final mix in mixes) {
      print('${mix.name}: ${mix.songs.length} songs – ${mix.description}');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
