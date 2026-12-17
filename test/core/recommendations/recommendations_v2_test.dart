import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/replay.dart';
import 'package:jplayer/src/core/recommendations/session_feedback.dart';
import 'package:jplayer/src/core/recommendations/skip_detector.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';

final _now = DateTime.utc(2026, 12, 16, 12);

LibraryItem _song(
  String id,
  String artist,
  String genre, {
  String? title,
  int year = 2005,
  bool octo = false,
}) => LibraryItem(
  id: id,
  name: title ?? 'Song $id',
  kind: ItemKind.song,
  duration: const Duration(minutes: 4),
  artists: [ArtistRef(id: 'ar-$artist', name: artist)],
  genres: [genre],
  productionYear: year,
  octoExternal: octo,
);

final _library = [
  for (final (artist, genre) in [
    ('Rammstein', 'Industrial Metal'),
    ('Metallica', 'Heavy Metal'),
    ('Slipknot', 'Nu Metal'),
    ('Eminem', 'Hip Hop'),
    ('Daft Punk', 'House'),
    ('Air', 'Electronic'),
  ])
    for (var i = 0; i < 8; i++) _song('${nameKey(artist)}-$i', artist, genre),
];

Recommender _recommender({
  List<PlayRecord> plays = const [],
  List<LibraryItem>? songs,
  ScoringModel model = ScoringModel.v2,
  DateTime? now,
  int seed = 1,
}) {
  final library = LibraryIndex(songs ?? _library);
  final at = now ?? _now;
  return Recommender(
    library: library,
    profile: TasteProfile.build(library: library, plays: plays, now: at),
    graph: ListeningGraph.fromPlays(plays, library),
    model: model,
    random: Random(seed),
    clock: () => at,
  );
}

void main() {
  group('track keys', () {
    test('first credited artist and title, edition notes left out', () {
      expect(
        trackKey('Rammstein feat. Someone', 'Sonne (Remastered 2020)'),
        trackKey('RAMMSTEIN', 'Sonne'),
      );
      expect(trackKey('', 'Sonne'), isNull);
      expect(artistOfKey(trackKey('Air', 'Playground Love')!), 'air');
    });

    test('copies of one song on two albums share a key and its plays', () {
      final album = _song('a1', 'Air', 'Electronic', title: 'Sexy Boy');
      final best = _song('a2', 'Air', 'Electronic', title: 'Sexy Boy');
      final library = LibraryIndex([album, best]);
      expect(library.idsOfKey(library.keyOf(album)!), ['a1', 'a2']);
      final profile = TasteProfile.build(
        library: library,
        plays: [(key: library.keyOf(album)!, at: _now)],
        now: _now,
      );
      expect(profile.playCounts['a2'], 1);
      expect(profile.lastPlayed['a2'], _now);
    });

    test('a listen of a song the library lacks keeps its own key', () {
      final library = LibraryIndex(_library);
      const listen = HistoryListen(
        listenedAt: 1,
        artists: [(name: 'Rammstein', mbid: null)],
        trackName: 'Not In The Library',
        artistCredit: 'Rammstein',
      );
      final key = library.keyForListen(listen)!;
      expect(library.songOfKey(key), isNull);
      expect(artistOfKey(key), 'rammstein');
      expect(library.itemForKey(key).name, titleOfKey(key));
    });

    test('plays of songs outside the library count for their artist', () {
      final library = LibraryIndex(_library);
      final profile = TasteProfile.build(
        library: library,
        plays: [
          for (var i = 0; i < 5; i++)
            (
              key: trackKey('Air', 'Outside $i')!,
              at: _now.subtract(Duration(days: i)),
            ),
        ],
        now: _now,
      );
      expect(profile.outsidePlays, 5);
      expect(profile.totalPlays, 0);
      expect(profile.artist('air'), 1);
      expect(profile.family(library.familyFor(library.byId['air-0']!)), 1);
    });
  });

  group('style words', () {
    test('Heavy Metal and Metal overlap; Hip Hop and House do not', () {
      final metal = genreTokens(['Metal']);
      final heavy = genreTokens(['Heavy Metal']);
      expect(tokenCosine(metal, heavy), greaterThan(0.2));
      expect(tokenCosine(genreTokens(['Hip Hop']), genreTokens(['House'])), 0);
      expect(genreTokens(['Hip-Hop']).keys, genreTokens(['Hip Hop']).keys);
    });

    test('an untagged song takes its style from its artist', () {
      final untagged = _song('x', 'Rammstein', '').copyWith(genres: []);
      final library = LibraryIndex([..._library, untagged]);
      expect(library.styleOf(untagged), isNotEmpty);
    });
  });

  group('scoring v2', () {
    test('another metal artist follows metal before rap or house', () {
      final recommender = _recommender();
      final seed = recommender.library.byId['rammstein-0']!;
      final metallica = recommender.library.byId['metallica-0']!;
      final eminem = recommender.library.byId['eminem-0']!;
      expect(
        recommender.similarity(seed, metallica),
        greaterThan(recommender.similarity(seed, eminem) * 3),
      );
    });

    test('songs played together are close even across genres', () {
      final library = LibraryIndex(_library);
      String k(String id) => library.keyOf(library.byId[id]!)!;
      final plays = <PlayRecord>[
        for (var day = 0; day < 6; day++) ...[
          (key: k('air-0'), at: _now.subtract(Duration(days: day + 1))),
          (
            key: k('eminem-3'),
            at: _now.subtract(Duration(days: day + 1, minutes: -4)),
          ),
        ],
      ];
      final recommender = _recommender(plays: plays);
      final air = recommender.library.byId['air-0']!;
      expect(
        recommender.similarity(air, recommender.library.byId['eminem-3']!),
        greaterThan(
          recommender.similarity(air, recommender.library.byId['eminem-4']!),
        ),
      );
    });

    test('an artist heard all day comes up less', () {
      final library = LibraryIndex(_library);
      final plays = <PlayRecord>[
        for (var i = 0; i < 30; i++)
          (
            key: library.keyOf(library.byId['air-${i % 8}']!)!,
            at: _now.subtract(Duration(minutes: 20 + i * 4)),
          ),
      ];
      final recommender = _recommender(plays: plays);
      expect(recommender.rotation(recommender.library.byId['air-0']!), 0.5);
      expect(recommender.rotation(recommender.library.byId['eminem-0']!), 1);
      final v1 = _recommender(plays: plays, model: ScoringModel.v1);
      expect(v1.rotation(v1.library.byId['air-0']!), 1);
    });

    test('a second copy of a queued song is never added', () {
      final album = _song('a1', 'Air', 'Electronic', title: 'Sexy Boy');
      final best = _song('a2', 'Air', 'Electronic', title: 'Sexy Boy');
      final recommender = _recommender(songs: [..._library, album, best]);
      final next = recommender.continueFrom(
        seeds: [recommender.library.byId['air-0']!],
        pool: recommender.library.songs,
        exclude: {'a1'},
        excludeKeys: {recommender.keyOf(album)!},
        count: 40,
      );
      expect(next.map((s) => s.id), isNot(contains('a2')));
    });

    test('an Octo song can seed Infinite Play', () {
      final recommender = _recommender();
      final octo = _song(
        'octo-1',
        'Rammstein',
        'Industrial Metal',
        title: 'Not In The Library',
        octo: true,
      );
      final next = recommender.continueFrom(
        seeds: [octo],
        pool: recommender.library.songs,
        count: 6,
      );
      expect(next, hasLength(6));
      final artists = next.map((s) => s.artists.first.name).toSet();
      expect(
        artists.intersection({'Rammstein', 'Metallica', 'Slipknot'}),
        isNotEmpty,
      );
    });
  });

  group('session steering', () {
    test('skipping an artist pushes it down for the session', () {
      final recommender = _recommender();
      final feedback = SessionFeedback(clock: () => _now)
        ..add(
          SessionEvent(
            song: recommender.library.byId['metallica-1']!,
            outcome: ListenOutcome.skipped,
            at: _now,
            suggested: true,
          ),
        );
      final steer = recommender.steerFrom(feedback);
      expect(steer.of(artist: 'metallica'), 0.5);
      expect(steer.of(artist: 'rammstein'), 1);

      final seed = recommender.library.byId['rammstein-0']!;
      double scoreOf(SessionSteer steer, String id) => recommender
          .rank(seeds: [seed], pool: recommender.library.songs, steer: steer)
          .firstWhere((e) => e.song.id == id)
          .score;
      expect(
        scoreOf(steer, 'metallica-2'),
        closeTo(scoreOf(SessionSteer.none, 'metallica-2') * 0.5, 1e-9),
      );
    });

    test('two skips in one genre family lower the family', () {
      final recommender = _recommender();
      final feedback = SessionFeedback(clock: () => _now);
      for (final id in ['metallica-1', 'slipknot-1']) {
        feedback.add(
          SessionEvent(
            song: recommender.library.byId[id]!,
            outcome: ListenOutcome.skipped,
            at: _now,
            suggested: true,
          ),
        );
      }
      final steer = recommender.steerFrom(feedback);
      final family = recommender.library
          .familyFor(recommender.library.byId['rammstein-0']!)!
          .name;
      expect(steer.families[family], lessThan(1));
    });

    test('a session ends after half an hour without events', () {
      var now = _now;
      final feedback = SessionFeedback(clock: () => now)
        ..add(
          SessionEvent(
            song: _library.first,
            outcome: ListenOutcome.skipped,
            at: now,
          ),
        );
      expect(feedback.skippedIds, {_library.first.id});
      now = now.add(const Duration(minutes: 31));
      expect(feedback.isEmpty, isTrue);
    });

    test('skipped songs are not used as seeds', () {
      final songs = _library.take(6).toList();
      final seeds = infinitePlaySeeds(songs, skipped: {songs.last.id});
      expect(seeds.first.id, songs[4].id);
      expect(seeds, hasLength(5));
    });
  });

  group('SkipDetector.track', () {
    PlaybackState state(
      List<LibraryItem> songs,
      int index,
      Duration position,
    ) => PlaybackState(
      album: null,
      songs: songs,
      status: PlaybackStatus.playing,
      position: position,
      cacheProgress: Duration.zero,
      currentMediaIndex: index,
      sourceId: 'q',
    );

    test('reports a song listened to, and skips of Octo songs', () {
      final octo = _song('o', 'Air', 'Electronic', octo: true);
      final songs = [_library[0], octo, _library[1]];
      final detector = SkipDetector(clock: () => _now)
        ..track(state(songs, 0, Duration.zero))
        ..track(state(songs, 0, const Duration(minutes: 3)));
      final listened = detector.track(state(songs, 1, Duration.zero));
      expect(listened?.outcome, ListenOutcome.listened);
      detector.track(state(songs, 1, const Duration(seconds: 15)));
      final skipped = detector.track(state(songs, 2, Duration.zero));
      expect(skipped?.outcome, ListenOutcome.skipped);
      expect(skipped?.song.id, 'o');
      // Octo songs are not stored as skips.
      final again = SkipDetector(clock: () => _now)
        ..update(state(songs, 1, Duration.zero))
        ..update(state(songs, 1, const Duration(seconds: 15)));
      expect(again.update(state(songs, 2, Duration.zero)), isNull);
    });
  });

  group('Replay', () {
    test('splits sessions at half-hour gaps', () {
      final sessions = Replay.sessionsOf([
        (key: 'a', at: _now),
        (key: 'b', at: _now.add(const Duration(minutes: 4))),
        (key: 'c', at: _now.add(const Duration(hours: 2))),
      ]);
      expect(sessions.map((s) => s.length), [2, 1]);
    });

    test('scores how often the next song was guessed', () {
      // The user always plays Air 0 → Air 1 → Daft Punk 2 → Air 3, every
      // evening, and some rap at noon.
      final library = LibraryIndex(_library);
      String k(String id) => library.keyOf(library.byId[id]!)!;
      final plays = <PlayRecord>[];
      for (var day = 30; day > 0; day--) {
        final evening = _now.subtract(Duration(days: day, hours: -6));
        for (final (i, id) in [
          'air-0',
          'air-1',
          'daftpunk-2',
          'air-3',
        ].indexed) {
          plays.add((key: k(id), at: evening.add(Duration(minutes: 4 * i))));
        }
        final noon = _now.subtract(Duration(days: day));
        plays
          ..add((key: k('eminem-${day % 8}'), at: noon))
          ..add((
            key: trackKey('Eminem', 'Outside')!,
            at: noon.add(const Duration(minutes: 4)),
          ));
      }
      Replay replay(ScoringModel model) => Replay(
        library: library,
        plays: plays,
        holdoutStart: _now.subtract(const Duration(days: 7)),
        build: (history, now) => Recommender(
          library: library,
          profile: TasteProfile.build(
            library: library,
            plays: history,
            now: now,
          ),
          graph: ListeningGraph.fromPlays(history, library),
          model: model,
          random: Random(1),
          clock: () => now,
        ),
      );
      final v2 = replay(ScoringModel.v2).run();
      expect(v2.sessions, 14);
      expect(v2.transitions, 7 * 3);
      expect(v2.outsideTargets, 7);
      expect(v2.hitRate, 1);
      expect(v2.mrr, greaterThan(0.5));
      expect(replay(ScoringModel.v1).run().transitions, v2.transitions);
    });
  });
}
