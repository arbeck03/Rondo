// Opt-in: does Drift's scoring guess better what the user played next than
// the recommender of today? Works on files, without a server:
//
//   RONDO_REPLAY_LIBRARY=<recommendations/library-….json of the app> \
//   [RONDO_REPLAY_PREFS=<shared_preferences.json>, for similar artists] \
//   [RONDO_REPLAY_SOUND=<vectors.bin>] \
//   flutter test test/smoke/drift_replay_smoke_test.dart
//
// The library file only knows when each song was last played, so every song
// is replayed once, at that time. Prints counts and rates, no song names.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/drift/sound_data.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/replay.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  final env = Platform.environment;
  final path = env['RONDO_REPLAY_LIBRARY'];

  test(
    '- replays the last plays, today against Drift',
    skip: path == null ? 'set RONDO_REPLAY_LIBRARY to run' : null,
    () {
      final json = jsonDecode(File(path!).readAsStringSync()) as Map;
      final all = [
        for (final item in json['songs'] as List)
          LibraryItem.fromJson((item as Map).cast<String, dynamic>()),
      ];
      // What the server remembers of the time replayed would give it away.
      final library = LibraryIndex([
        for (final song in all)
          song.copyWith(userData: const PlaybackUserData()),
      ]);
      final plays = <PlayRecord>[
        for (final song in all)
          if (song.userData.lastPlayed case final at?)
            if (library.keyOf(song) case final key?) (key: key, at: at.toUtc()),
      ]..sort((a, b) => a.at.compareTo(b.at));

      var similar = const SimilarArtists();
      if (env['RONDO_REPLAY_PREFS'] case final prefs?) {
        final stored = jsonDecode(File(prefs).readAsStringSync()) as Map;
        final raw =
            (stored['recommendations_similar_artists'] ??
                    stored['flutter.recommendations_similar_artists'])
                as String?;
        final entries = raw == null
            ? const <String, Object?>{}
            : jsonDecode(raw) as Map;
        similar = SimilarArtists({
          for (final MapEntry(:key, :value) in entries.entries)
            key as String: {
              for (final link in ((value as Map)['links'] as Map).entries)
                link.key as String: (link.value as num).toDouble(),
            },
        });
        print('similar artists for ${entries.length} artists');
      }
      final sound = switch (env['RONDO_REPLAY_SOUND']) {
        final file? => SoundData.parse(File(file).readAsBytesSync()),
        null => null,
      };
      final days = int.tryParse(env['RONDO_REPLAY_DAYS'] ?? '') ?? 7;
      final start = plays.last.at.subtract(Duration(days: days));
      print(
        'library ${library.length} songs, ${plays.length} plays, '
        '${plays.where((p) => p.at.isAfter(start)).length} replayed, '
        '${sound == null ? 'no sound' : 'sound of ${sound.length} songs'}',
      );

      ReplayScore run([DriftWeights? weights, SoundData? sound]) {
        final engines = <Recommender, DriftEngine>{};
        return Replay(
          library: library,
          plays: plays,
          holdoutStart: start,
          build: (history, at) => Recommender(
            library: library,
            profile: TasteProfile.build(
              library: library,
              plays: history,
              now: at,
            ),
            graph: ListeningGraph.fromPlays(history, library),
            similarArtists: similar,
            plays: history,
            random: Random(1),
            clock: () => at,
          ),
          rank: weights == null
              ? null
              : (recommender, seeds, keys) =>
                    (engines[recommender] ??= DriftEngine(
                      recommender: recommender,
                      weights: weights,
                      sound: sound,
                      random: Random(1),
                    )).rank(
                      seeds: seeds,
                      pool: library.songs,
                      excludeKeys: keys,
                    ),
        ).run();
      }

      final watch = Stopwatch()..start();
      print('today:              ${run()}');
      print('Drift, no sound:    ${run(const DriftWeights())}');
      if (sound != null) {
        print('Drift with sound:   ${run(const DriftWeights(), sound)}');
        for (final share in [0.15, 0.25, 0.5]) {
          print('  sound at $share: ${run(DriftWeights(sound: share), sound)}');
        }
      }
      if (env['RONDO_REPLAY_TUNE'] == '1') {
        const presets = {
          'more genre': DriftWeights(genre: 0.25),
          'more same artist': DriftWeights(sameArtist: 0.25),
          'less similar artist': DriftWeights(similarArtist: 0.1),
        };
        for (final MapEntry(key: name, value: weights) in presets.entries) {
          print('Drift, $name: ${run(weights, sound)}');
        }
      }
      print('(${watch.elapsedMilliseconds} ms)');
    },
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
