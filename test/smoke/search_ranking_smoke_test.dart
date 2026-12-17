// Opt-in check of personal search ranking on a real library, for two
// invented listeners (a rap fan and a rock fan): no real history is read.
//
//   RONDO_SMOKE=1 flutter test test/smoke
//
// Reads RONDO_TEST_SERVER, RONDO_TEST_USER and RONDO_TEST_PASSWORD from the
// file named by RONDO_TEST_SERVER_ENV (default ~/.config/rondo/test-server.env).
// Never put those values in the repository. Output is limited to counts and
// yes/no checks, so the server address and credentials do not reach logs.
import 'dart:io';

import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/domain/models/models.dart';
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

  test('- ranks real search results by invented taste', skip: skip, () async {
    final songs = await fetchAllLibrarySongs(client.getAllSongs);
    final library = LibraryIndex(songs);
    final now = DateTime.now().toUtc();

    TasteProfile listener(Set<GenreFamily> families) {
      final liked = [
        for (final song in library.songs)
          if (families.contains(library.familyFor(song))) song,
      ]..shuffle(Random(3));
      return TasteProfile.build(
        library: library,
        plays: [
          for (final (i, song) in liked.take(400).indexed)
            for (var n = 0; n < 1 + i % 4; n++)
              (
                key: library.keyOf(song)!,
                at: now.subtract(Duration(hours: 3 + i + n)),
              ),
        ],
        now: now,
      );
    }

    final listeners = {
      'rap fan': listener({GenreFamily.hipHop}),
      'rock fan': listener({GenreFamily.rock, GenreFamily.metal}),
    };
    for (final query in ['eminem', 'зомби', 'лето', 'lazy boy', 'oxxxymiron']) {
      final term = SearchQuery(term: query);
      final found = {
        ItemList.artists: (await client.searchArtists(term)).items,
        ItemList.albums: (await client.searchAlbums(term)).items,
        ItemList.songs: withLibraryMatches(
          (await client.searchSongs(term)).items,
          library.songs,
          query,
        ),
      };
      String line(LibraryItem item) => item.kind == ItemKind.artist
          ? item.name
          : '${item.artistLabel.isEmpty ? item.albumArtist : item.artistLabel}'
                ' – ${item.name} (${library.byId[item.id] == null ? '-' : library.familyFor(library.byId[item.id]!)?.name})';
      print(
        '\n"$query" server order: '
        '${[for (final e in found.entries) '${e.key.name}: ${e.value.take(3).map(line).join('; ')}'].join(' | ')}',
      );
      for (final MapEntry(key: who, value: profile) in listeners.entries) {
        final ranker = SearchRanker(
          query: query,
          library: library,
          profile: profile,
          now: now,
        );
        final ranked = {
          for (final e in found.entries) e.key: ranker.rank(e.value),
        };
        final order = ranker.orderSections(ranked);
        print('  $who: ${order.map((c) => c.name).join(' > ')}');
        for (final category in order.take(3)) {
          print(
            '    ${category.name}: '
            '${ranked[category]!.take(3).map((r) => '${line(r.item)} ${r.score.toStringAsFixed(2)}').join('; ')}',
          );
        }
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
