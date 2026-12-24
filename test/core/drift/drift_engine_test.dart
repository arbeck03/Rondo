import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/drift/sound_data.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

import 'sound_file.dart';

final _now = DateTime.utc(2026, 12, 24, 20);

LibraryItem song(String id, String artist, {String genre = 'Rock'}) =>
    LibraryItem(
      id: id,
      name: 'Song $id',
      kind: ItemKind.song,
      artists: [ArtistRef(id: artist, name: artist)],
      genres: [genre],
      duration: const Duration(minutes: 4),
    );

DriftEngine engine(
  List<LibraryItem> songs, {
  Map<String, List<Duration>> plays = const {},
  Map<String, int> skips = const {},
  Set<String> starred = const {},
  Map<String, Map<String, double>> similar = const {},
  SoundData? sound,
  int seed = 1,
}) {
  final library = LibraryIndex(songs);
  final records = [
    for (final MapEntry(key: id, value: ago) in plays.entries)
      for (final since in ago)
        (key: library.keyOf(library.byId[id]!)!, at: _now.subtract(since)),
  ]..sort((a, b) => a.at.compareTo(b.at));
  final skipped = [
    for (final MapEntry(key: id, value: count) in skips.entries)
      for (var i = 0; i < count; i++)
        (
          key: library.keyOf(library.byId[id]!)!,
          at: _now.subtract(Duration(days: 20 + i)),
        ),
  ];
  return DriftEngine(
    recommender: Recommender(
      library: library,
      profile: TasteProfile.build(
        library: library,
        plays: records,
        skips: skipped,
        starred: starred,
        now: _now,
      ),
      graph: ListeningGraph.fromPlays(records, library),
      similarArtists: SimilarArtists(similar),
      plays: records,
      skips: skipped,
      random: Random(seed),
      clock: () => _now,
    ),
    sound: sound,
    random: Random(seed),
    clock: () => _now,
  );
}

const _day = Duration(days: 1);

void main() {
  test('- Tune: 5% new at one end, 30% in the middle, 80% at the other', () {
    expect(const DriftTune(fresh: 0).newShare, closeTo(0.05, 1e-9));
    expect(const DriftTune().newShare, closeTo(0.3, 1e-9));
    expect(const DriftTune(fresh: 1).newShare, closeTo(0.8, 1e-9));
  });

  group('fit', () {
    final songs = [
      song('seed', 'A'),
      song('near', 'B', genre: 'Jazz'),
      song('far', 'C', genre: 'Jazz'),
      song('unknown', 'D', genre: 'Jazz'),
    ];

    test('- the sound decides between songs alike in all else', () {
      final e = engine(
        songs,
        sound: SoundData.parse(
          soundFile({
            'seed': [127, 0],
            'near': [120, 20],
            'far': [0, 127],
          }),
        ),
      );
      final ranked = e.rank(seeds: [songs.first], pool: songs);
      expect(ranked.first.song.id, 'near');
      expect(ranked.map((r) => r.song.id), containsAll(['far', 'unknown']));
    });

    test('- a song without sound is measured by the other parts', () {
      // Same artist and genre as the seed: (0.1 + 0.1) / 0.65.
      final more = [...songs, song('mate', 'A')];
      final sound = SoundData.parse(
        soundFile({
          'seed': [127, 0],
          'near': [120, 20],
        }),
      );
      double scoreOf(DriftEngine e) => e
          .rank(seeds: [more.first], pool: more)
          .firstWhere((r) => r.song.id == 'mate')
          .score;
      expect(
        scoreOf(engine(more, sound: sound)),
        closeTo(scoreOf(engine(more)), 1e-9),
      );
    });

    test('- one part each: together, similar artist, same artist, genre', () {
      final e = engine(
        [
          song('seed', 'A'),
          song('plain', 'P', genre: 'Jazz'),
          song('genre', 'G'),
          song('same', 'A', genre: 'Jazz'),
          song('similar', 'S', genre: 'Jazz'),
        ],
        similar: {
          'a': {'s': 1},
        },
      );
      final order = [
        for (final r in e.rank(
          seeds: [e.recommender.library.byId['seed']!],
          pool: e.recommender.library.songs,
        ))
          r.song.id,
      ];
      expect(order.first, 'similar');
      expect(order.last, 'plain');
    });
  });

  group('mood', () {
    final songs = [for (var i = 0; i < 11; i++) song('s$i', 'A$i')];
    final sound = SoundData.parse(
      soundFile(
        {
          for (final s in songs) s.id: [100, 10],
        },
        energy: {for (final (i, s) in songs.indexed) s.id: i / 10},
      ),
    );

    test('- the middle changes nothing', () {
      final e = engine(songs, sound: sound);
      expect(e.mood(songs.first, 0.5), 1);
      expect(e.mood(songs.last, 0.5), 1);
    });

    test('- the further out, the less a song far from it counts', () {
      final e = engine(songs, sound: sound);
      expect(e.mood(songs.first, 0), 1);
      expect(e.mood(songs.last, 0), lessThan(0.01));
      expect(
        e.mood(songs.last, 0.1),
        lessThan(e.mood(songs.last, 0.4)),
      );
      expect(e.mood(songs.first, 0.9), lessThan(0.1));
    });

    test('- without sound there is no mood', () {
      expect(engine(songs).mood(songs.first, 1), 1);
      expect(engine(songs).hasSound, isFalse);
    });

    test('- calm asks for calm songs', () async {
      final e = engine(songs, sound: sound);
      final picks = await e.next(
        seeds: [songs[5]],
        pool: songs,
        count: 3,
        tune: const DriftTune(loud: 0.1),
      );
      for (final pick in picks) {
        expect(int.parse(pick.song.id.substring(1)), lessThan(6));
      }
    });
  });

  group('picking', () {
    test('- at most two songs of an artist among any eight', () async {
      final songs = [
        for (var a = 0; a < 12; a++)
          for (var i = 0; i < 6; i++) song('$a-$i', 'Artist $a'),
      ];
      for (var seed = 0; seed < 10; seed++) {
        final e = engine(songs, seed: seed);
        final picks = await e.next(
          seeds: [songs[1], songs.first],
          pool: songs,
          count: 20,
        );
        final all = [songs.first, songs[1], for (final p in picks) p.song];
        for (var at = 0; at + 8 <= all.length; at++) {
          final counts = <String, int>{};
          for (final s in all.skip(at).take(8)) {
            counts[s.artistLabel] = (counts[s.artistLabel] ?? 0) + 1;
          }
          expect(counts.values.reduce(max), lessThanOrEqualTo(2));
        }
      }
    });

    test('- never three in a row, even from one artist with others', () async {
      final songs = [
        for (var i = 0; i < 10; i++) song('a$i', 'A'),
        song('b', 'B'),
      ];
      final e = engine(songs);
      final picks = await e.next(
        seeds: [songs[1], songs[0]],
        pool: songs,
        count: 5,
      );
      expect(picks.first.song.id, 'b');
    });

    test('- known to new sets the share of new songs', () async {
      final songs = [for (var i = 0; i < 300; i++) song('s$i', 'A$i')];
      final plays = {
        for (var i = 0; i < 150; i++) 's$i': [Duration(days: 20 + i % 9)],
      };
      Future<double> share(double fresh) async {
        var news = 0;
        var all = 0;
        for (var seed = 0; seed < 25; seed++) {
          final e = engine(songs, plays: plays, seed: seed);
          for (final pick in await e.next(
            seeds: [songs.first],
            pool: songs,
            count: 8,
            tune: DriftTune(fresh: fresh),
          )) {
            all++;
            if (e.recommender.isNew(pick.song)) news++;
          }
        }
        return news / all;
      }

      expect(await share(0), lessThan(0.12));
      expect(await share(0.5), closeTo(0.3, 0.1));
      expect(await share(1), closeTo(0.8, 0.1));
    });

    test('- never, and less of an artist', () async {
      final songs = [
        for (var i = 0; i < 4; i++) song('a$i', 'A'),
        for (var i = 0; i < 40; i++) song('b$i', 'B$i'),
      ];
      final e = engine(songs);
      final ranked = e.rank(
        seeds: [songs.last],
        pool: songs,
        wishes: DriftWishes(
          never: {e.recommender.keyOf(songs[5])!},
          lessArtists: {nameKey('A')},
        ),
      );
      expect(ranked.map((r) => r.song.id), isNot(contains('b1')));
      expect(ranked.reversed.take(4).map((r) => r.song.artistLabel).toSet(), {
        'A',
      });
    });
  });

  group('starting', () {
    test('- up to three liked songs of different artists', () {
      final songs = [
        for (var a = 0; a < 6; a++)
          for (var i = 0; i < 3; i++)
            song('$a-$i', 'A$a', genre: ['Rock', 'Jazz', 'Folk'][a % 3]),
      ];
      final e = engine(
        songs,
        plays: {
          for (var a = 0; a < 6; a++) '$a-0': [_day * 5, _day * 9],
        },
      );
      final start = e.usualStart(songs);
      expect(start, hasLength(3));
      expect(start.map((s) => s.artistLabel).toSet(), hasLength(3));
      expect(start.map((s) => s.genres.first).toSet(), hasLength(3));
    });

    test('- suits the time of day', () {
      final songs = [for (var i = 0; i < 20; i++) song('s$i', 'A$i')];
      var evenings = 0;
      for (var seed = 0; seed < 20; seed++) {
        final e = engine(
          songs,
          seed: seed,
          plays: {
            for (var i = 0; i < 20; i++)
              's$i': [
                for (var d = 5; d < 15; d++)
                  _day * d + Duration(hours: i.isEven ? 0 : 12),
              ],
          },
        );
        evenings += e
            .usualStart(songs)
            .where((s) => int.parse(s.id.substring(1)).isEven)
            .length;
      }
      // One genre and no sound: they count as alike, so one song a time.
      expect(evenings, greaterThan(15), reason: 'of 20');
    });

    test('- forgotten and never played', () {
      final songs = [song('new', 'A'), song('old', 'B'), song('late', 'C')];
      final e = engine(
        songs,
        plays: {
          'old': [_day * 120],
          'late': [_day * 10],
        },
      );
      List<String> of(DriftStart start) => [
        for (final s in songs)
          if (e.belongs(s, start)) s.id,
      ];
      expect(of(DriftStart.forgotten), ['old']);
      expect(of(DriftStart.neverPlayed), ['new']);
      expect(of(DriftStart.everything), hasLength(3));
    });
  });

  group('reasons', () {
    test('- names the song it sounds like', () {
      final songs = [song('a', 'A'), song('b', 'B', genre: 'Jazz')];
      final e = engine(
        songs,
        sound: SoundData.parse(
          soundFile({
            'a': [127, 0],
            'b': [126, 10],
          }),
        ),
      );
      expect(
        e.reasonsFor(songs[1], seeds: [songs[0]]).first,
        const DriftReason(DriftReasonKind.sound, name: 'Song a', other: 'A'),
      );
    });

    test('- rarely skipped only with enough plays and few skips', () {
      final songs = [song('a', 'A'), song('b', 'B', genre: 'Jazz')];
      List<DriftReason> why(int plays, int skips) => engine(
        songs,
        plays: {
          'a': [for (var i = 0; i < plays; i++) _day * (10 + i)],
        },
        skips: {'a': skips, 'b': 1},
      ).reasonsFor(songs[0], seeds: const []);
      const kind = DriftReasonKind.rarelySkipped;
      expect(
        why(40, 2).firstWhere((r) => r.kind == kind),
        const DriftReason(kind, name: 'A', count: 2, total: 40),
      );
      expect(why(40, 9).where((r) => r.kind == kind), isEmpty);
      expect(why(4, 0).where((r) => r.kind == kind), isEmpty);
    });

    test('- not heard since, and never played', () {
      final songs = [song('a', 'A'), song('b', 'B')];
      final e = engine(
        songs,
        plays: {
          'a': [_day * 100],
        },
      );
      expect(
        e.reasonsFor(songs[0], seeds: const []),
        contains(
          DriftReason(
            DriftReasonKind.notHeardSince,
            at: _now.subtract(_day * 100).toLocal(),
          ),
        ),
      );
      expect(
        e.reasonsFor(songs[1], seeds: const []),
        contains(const DriftReason(DriftReasonKind.neverPlayed)),
      );
    });

    test('- none when nothing can be said', () {
      final played = song('a', 'A', genre: '');
      final e = engine(
        [played, song('b', 'B', genre: '')],
        plays: {
          'a': [_day * 5],
        },
      );
      expect(
        e.reasonsFor(played, seeds: [e.recommender.library.byId['b']!]),
        isEmpty,
      );
    });

    test('- are kept as they are', () {
      final reason = DriftReason(
        DriftReasonKind.rarelySkipped,
        name: 'A',
        other: 'B',
        count: 2,
        total: 74,
        at: _now,
      );
      expect(DriftReason.fromJson(reason.toJson()), reason);
      expect(DriftReason.fromJson({'kind': 'gone'}), isNull);
      expect(DriftReason.fromJson('x'), isNull);
    });
  });
}
