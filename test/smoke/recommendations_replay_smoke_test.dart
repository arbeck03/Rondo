// Opt-in replay of real listening history: how often the old (v1) and the
// new (v2) scoring would have suggested the song the user really played
// next, over the last RONDO_REPLAY_DAYS days (default 14).
//
//   RONDO_SMOKE=1 RONDO_TEST_SERVER_ENV=~/.config/rondo/music-server.env \
//   RONDO_LB_USER=<listenbrainz user> flutter test test/smoke/recommendations_replay_smoke_test.dart
//
// The library comes from the server in RONDO_TEST_SERVER_ENV, the listens
// from ListenBrainz's public API (read only; no token needed). Output is
// limited to counts and rates: no song names, server address or user name.
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/replay.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_authenticator.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';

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
  final lbUser = Platform.environment['RONDO_LB_USER'];
  final days = int.tryParse(Platform.environment['RONDO_REPLAY_DAYS'] ?? '');
  final skip = Platform.environment['RONDO_SMOKE'] != '1'
      ? 'set RONDO_SMOKE=1 to run'
      : env['RONDO_TEST_SERVER'] == null
      ? 'no test server configured'
      : lbUser == null || lbUser.isEmpty
      ? 'set RONDO_LB_USER to a ListenBrainz user name'
      : null;

  test('- replays listening history, v1 against v2', skip: skip, () async {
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
    final songs = await fetchAllLibrarySongs(client.getAllSongs);
    final library = LibraryIndex(songs);
    print(
      'library: ${library.length} songs, ${library.byArtist.length} artists',
    );

    final now = DateTime.now().toUtc();
    final lb = ListenBrainzClient();
    final listens = await ListenHistory(
      lb,
      userName: lbUser!,
      apiUrl: ListenBrainzClient.defaultApiUrl,
    ).since(now.subtract(tasteHistory));
    final plays = playsOfListens(library, listens);
    final inLibrary = plays.where((p) => library.songOfKey(p.key) != null);
    print(
      'listens: ${listens.length}, ${inLibrary.length} of library songs, '
      '${plays.length - inLibrary.length} of others',
    );

    // Similar artists for the most played artists, as the app does.
    final mbids = <String, String>{};
    for (final listen in listens) {
      for (final artist in listen.artists) {
        if (artist.mbid case final mbid?) {
          mbids.putIfAbsent(nameKey(artist.name), () => mbid);
        }
      }
    }
    final top = TasteProfile.build(
      library: library,
      plays: plays,
      now: now,
    ).topArtists(25);
    final links = <String, Map<String, double>>{};
    for (final artist in top) {
      final mbid = mbids[artist];
      if (mbid == null) continue;
      try {
        final similar = await lb.similarArtists(mbid);
        final best = similar.isEmpty ? 1.0 : similar.first.score;
        links[artist] = {
          for (final other in similar)
            if (library.byArtist.containsKey(nameKey(other.name)))
              nameKey(other.name): other.score / best,
        };
      } on Object catch (error) {
        print('similar artists failed: ${error.runtimeType}');
      }
    }
    final similarArtists = SimilarArtists(links);
    print('similar artists for ${links.length} of ${top.length} top artists');

    Replay replay(ScoringModel model, [SimilarityWeights? weights]) => Replay(
      library: library,
      plays: plays,
      holdoutStart: now.subtract(Duration(days: days ?? 14)),
      build: (history, at) => Recommender(
        library: library,
        profile: TasteProfile.build(library: library, plays: history, now: at),
        graph: ListeningGraph.fromPlays(history, library),
        similarArtists: similarArtists,
        model: model,
        weights: weights ?? const SimilarityWeights(),
        random: Random(1),
        clock: () => at,
      ),
    );

    final sw = Stopwatch()..start();
    print('v1: ${replay(ScoringModel.v1).run()}');
    print('v2: ${replay(ScoringModel.v2).run()}');
    print('(${sw.elapsedMilliseconds} ms)');

    if (Platform.environment['RONDO_REPLAY_TUNE'] == '1') {
      const presets = {
        'more artist': SimilarityWeights(sameArtist: 0.4),
        'less artist': SimilarityWeights(sameArtist: 0.12),
        'more co-listening': SimilarityWeights(colistening: 0.45),
        'more similar artists': SimilarityWeights(similarArtist: 0.3),
        'more style': SimilarityWeights(style: 0.4),
        'no era': SimilarityWeights(era: 0),
      };
      for (final MapEntry(key: name, value: weights) in presets.entries) {
        print('v2 $name: ${replay(ScoringModel.v2, weights).run()}');
      }
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
