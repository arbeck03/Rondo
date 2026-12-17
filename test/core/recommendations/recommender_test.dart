import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

final _now = DateTime.utc(2026, 12, 9, 12);

LibraryItem _song(
  String id,
  String artist,
  String genre, {
  int year = 2005,
  String? title,
  String? mbid,
  int serverPlays = 0,
}) => LibraryItem(
  id: id,
  name: title ?? 'Song $id',
  kind: ItemKind.song,
  duration: const Duration(minutes: 4),
  artists: [ArtistRef(id: 'ar-$artist', name: artist)],
  albumId: 'al-$artist-${id.hashCode % 3}',
  genres: [genre],
  productionYear: year,
  userData: PlaybackUserData(playCount: serverPlays),
  externalIds: {
    if (mbid != null) ExternalIdProvider.musicBrainzRecording: mbid,
  },
);

/// Six artists in three genre families, eight songs each.
final _library = [
  for (final (artist, genre) in [
    ('Rammstein', 'Industrial Metal'),
    ('Slipknot', 'Nu Metal'),
    ('Eminem', 'Hip Hop'),
    ('Oxxxymiron', 'Rap'),
    ('Daft Punk', 'House'),
    ('Air', 'Electronic'),
  ])
    for (var i = 0; i < 8; i++) _song('${nameKey(artist)}-$i', artist, genre),
];

final _index = LibraryIndex(_library);

/// The track key of a song of [_library].
String _k(String id) => _index.keyOf(_index.byId[id]!)!;

List<PlayRecord> _plays(
  Map<String, int> perSong, {
  Duration ago = Duration.zero,
}) {
  final plays = <PlayRecord>[];
  var minute = 0;
  for (final MapEntry(key: id, value: count) in perSong.entries) {
    for (var i = 0; i < count; i++) {
      plays.add((
        key: _k(id),
        at: _now
            .subtract(ago)
            .subtract(Duration(days: 1, minutes: minute++ * 5)),
      ));
    }
  }
  return plays;
}

Recommender _recommender({
  List<PlayRecord> plays = const [],
  List<SkipRecord> skips = const [],
  List<LibraryItem>? songs,
  int seed = 1,
}) {
  final library = LibraryIndex(songs ?? _library);
  return Recommender(
    library: library,
    profile: TasteProfile.build(
      library: library,
      plays: plays,
      skips: skips,
      now: _now,
    ),
    graph: ListeningGraph.fromPlays(plays, library),
    random: Random(seed),
    clock: () => _now,
  );
}

String _artistOf(LibraryItem song) => song.artists.first.name;

void main() {
  test('nameKey folds look-alike letters in Cyrillic names only', () {
    expect(nameKey('Слава KПCC'), nameKey('Слава КПСС'));
    expect(nameKey('Rammstein'), 'rammstein');
  });

  group('LibraryIndex', () {
    final library = LibraryIndex([
      _song('1', 'Rammstein', 'Metal', title: 'Sonne (Remastered 2020)'),
      _song('2', 'Air', 'Electronic', title: 'La femme d’argent', mbid: 'ABC'),
    ]);

    test('matches by artist and title, ignoring edition notes', () {
      expect(
        library.match((
          artist: 'RAMMSTEIN',
          title: 'Sonne',
          recordingMbid: null,
        )),
        '1',
      );
    });

    test('matches by recording MBID first', () {
      expect(
        library.match((artist: 'x', title: 'y', recordingMbid: 'abc')),
        '2',
      );
    });

    test('matches a ListenBrainz listen through any credited artist', () {
      const listen = HistoryListen(
        listenedAt: 1,
        artists: [(name: 'Guest', mbid: null), (name: 'Rammstein', mbid: 'r')],
        trackName: 'Sonne',
        artistCredit: 'Guest feat. Rammstein',
      );
      expect(library.matchListen(listen), '1');
    });

    test('splits credits tagged as one artist when the first is known', () {
      final index = LibraryIndex([
        _song('1', 'Слава КПСС', 'Rap'),
        _song('2', 'Слава КПСС, Aux', 'Rap'),
        _song('3', 'Earth, Wind & Fire', 'Funk'),
      ]);
      expect(index.artistKeys(index.byId['2']!), [
        nameKey('Слава КПСС'),
        nameKey('Aux'),
      ]);
      expect(index.byArtist[nameKey('Слава КПСС')], hasLength(2));
      expect(index.artistKeys(index.byId['3']!), [
        nameKey('Earth, Wind & Fire'),
      ]);
      expect(
        index.match((
          artist: 'Слава КПСС, Aux',
          title: 'Song 2',
          recordingMbid: null,
        )),
        '2',
      );
    });

    test('families come from genres, else from the artist', () {
      final noGenre = _song('3', 'Rammstein', '').copyWith(genres: []);
      final index = LibraryIndex([..._library, noGenre]);
      expect(index.familyFor(noGenre).toString(), contains('metal'));
    });
  });

  test('mergePlays drops local plays ListenBrainz already has', () {
    final at = DateTime.utc(2026, 12, 1, 10);
    final merged = mergePlays(
      [
        (key: 'a', at: at),
        (key: 'b', at: at.add(const Duration(hours: 1))),
      ],
      [(key: 'a', at: at.add(const Duration(minutes: 2)))],
    );
    expect(merged.map((p) => p.key), ['a', 'b']);
  });

  group('TasteProfile', () {
    test('recent plays count more than old ones', () {
      final library = LibraryIndex(_library);
      final profile = TasteProfile.build(
        library: library,
        plays: [
          ..._plays({'rammstein-0': 5}),
          ..._plays({'eminem-0': 5}, ago: const Duration(days: 300)),
        ],
        now: _now,
      );
      expect(profile.artist('rammstein'), 1);
      expect(profile.artist('eminem'), lessThan(0.2));
    });

    test('skips leave artist taste alone', () {
      final library = LibraryIndex(_library);
      final plays = _plays({'rammstein-0': 5, 'rammstein-1': 5});
      final skipped = TasteProfile.build(
        library: library,
        plays: plays,
        skips: [for (var i = 0; i < 5; i++) (key: _k('rammstein-1'), at: _now)],
        now: _now,
      );
      final clean = TasteProfile.build(
        library: library,
        plays: plays,
        now: _now,
      );
      expect(skipped.artist('rammstein'), clean.artist('rammstein'));
      expect(skipped.song('rammstein-1'), clean.song('rammstein-1'));
      expect(skipped.skipWeights['rammstein-1'], closeTo(5, 0.01));
    });
  });

  group('frequency', () {
    test('a song just played is held back, then recovers', () {
      final recommender = _recommender(
        plays: [
          (key: _k('air-0'), at: _now.subtract(const Duration(hours: 1))),
        ],
      );
      final song = recommender.library.byId['air-0']!;
      expect(recommender.frequency(song), 0.02);
      expect(
        recommender.frequency(song, cooldown: Duration.zero),
        lessThan(0.4),
      );
    });

    test('a skipped song comes up less often', () {
      final recommender = _recommender(
        skips: [(key: _k('air-1'), at: _now), (key: _k('air-1'), at: _now)],
      );
      final skipped = recommender.library.byId['air-1']!;
      final other = recommender.library.byId['air-2']!;
      expect(
        recommender.frequency(skipped),
        lessThan(recommender.frequency(other) / 2),
      );
      expect(recommender.taste(skipped), recommender.taste(other));
    });
  });

  group('continueFrom', () {
    final plays = _plays({
      for (var i = 0; i < 6; i++) 'rammstein-$i': 3,
      for (var i = 0; i < 6; i++) 'slipknot-$i': 2,
      for (var i = 0; i < 3; i++) 'eminem-$i': 1,
    }, ago: const Duration(days: 4));

    test('follows the seeds: metal after metal', () {
      final recommender = _recommender(plays: plays);
      final seeds = [
        recommender.library.byId['rammstein-0']!,
        recommender.library.byId['slipknot-0']!,
      ];
      final next = recommender.continueFrom(
        seeds: seeds,
        pool: recommender.library.songs,
        count: 10,
      );
      expect(next, hasLength(10));
      final metal = next.where(
        (s) => {'Rammstein', 'Slipknot'}.contains(_artistOf(s)),
      );
      // Two metal artists, at most two songs each in ten: every metal
      // slot the artist cap allows is used.
      expect(metal.length, 4);
      expect(next.map((s) => s.id), isNot(contains('rammstein-0')));
    });

    test('never three in a row by one artist, counting the queue', () {
      for (var seed = 0; seed < 20; seed++) {
        final recommender = _recommender(plays: plays, seed: seed);
        final seeds = [
          recommender.library.byId['rammstein-6']!,
          recommender.library.byId['rammstein-7']!,
        ];
        final next = recommender.continueFrom(
          seeds: seeds,
          pool: recommender.library.songs,
        );
        final artists = [
          for (final s in seeds.reversed) _artistOf(s),
          for (final s in next) _artistOf(s),
        ];
        for (var i = 2; i < artists.length; i++) {
          expect(
            artists[i] == artists[i - 1] && artists[i] == artists[i - 2],
            isFalse,
            reason: 'seed $seed: $artists',
          );
        }
      }
    });

    test('keeps to the per-artist cap while other artists are left', () {
      // No history: nearly everything is new, and the seed's artist fills
      // the top of the list.
      for (var seed = 0; seed < 10; seed++) {
        final recommender = _recommender(seed: seed);
        final next = recommender.continueFrom(
          seeds: [recommender.library.byId['air-0']!],
          pool: recommender.library.songs,
          count: 12,
        );
        final counts = <String, int>{};
        for (final song in next) {
          counts[_artistOf(song)] = (counts[_artistOf(song)] ?? 0) + 1;
        }
        expect(counts.values.every((n) => n <= 3), isTrue, reason: '$counts');
      }
    });

    test('leaves out excluded songs and keeps to the pool', () {
      final recommender = _recommender(plays: plays);
      final pool = [
        for (final s in recommender.library.songs)
          if (_artistOf(s) == 'Air') s,
      ];
      final next = recommender.continueFrom(
        seeds: [recommender.library.byId['air-0']!],
        pool: pool,
        exclude: {'air-1'},
      );
      expect(next.every((s) => _artistOf(s) == 'Air'), isTrue);
      expect(next.map((s) => s.id), isNot(contains('air-1')));
    });

    test('about a third of the songs are new', () {
      final recommender = _recommender(plays: plays);
      final next = recommender.continueFrom(
        seeds: [recommender.library.byId['eminem-0']!],
        pool: recommender.library.songs,
      );
      final fresh = next.where(recommender.isNew).length;
      expect(fresh, inInclusiveRange(4, 9));
    });
  });

  group('dailyMixes', () {
    test('stay empty with a short history', () {
      final recommender = _recommender(plays: _plays({'air-0': 10}));
      expect(recommender.hasEnoughHistory, isFalse);
      expect(recommender.dailyMixes(), isEmpty);
    });

    test('one mix per taste group, then Discover and Rediscover', () {
      final plays = [
        ..._plays({
          for (var i = 0; i < 6; i++) 'rammstein-$i': 4,
          for (var i = 0; i < 4; i++) 'slipknot-$i': 3,
          for (var i = 0; i < 5; i++) 'eminem-$i': 3,
          for (var i = 0; i < 4; i++) 'daftpunk-$i': 2,
        }),
        ..._plays({
          for (var i = 0; i < 4; i++) 'oxxxymiron-$i': 4,
          for (var i = 0; i < 4; i++) 'air-$i': 3,
        }, ago: const Duration(days: 150)),
      ];
      final recommender = _recommender(plays: plays);
      final mixes = recommender.dailyMixes(mixSize: 12);
      final names = [for (final mix in mixes) mix.name];
      expect(names.take(3), ['Daily Mix 1', 'Daily Mix 2', 'Daily Mix 3']);
      expect(names, containsAll(['Discover', 'Rediscover']));

      final daily = mixes.take(3).toList();
      final first = {for (final s in daily.first.songs) _artistOf(s)};
      expect(first, {'Rammstein', 'Slipknot'});
      final ids = [for (final mix in daily) ...mix.songs.map((s) => s.id)];
      expect(ids.toSet(), hasLength(ids.length), reason: 'no song twice');
      for (final mix in daily) {
        for (var i = 1; i < mix.songs.length; i++) {
          expect(_artistOf(mix.songs[i]), isNot(_artistOf(mix.songs[i - 1])));
        }
      }

      final discover = mixes.firstWhere((m) => m.slug == 'discover');
      expect(
        discover.songs.every(
          (s) => recommender.profile.playCounts[s.id] == null,
        ),
        isTrue,
      );
      final rediscover = mixes.firstWhere((m) => m.slug == 'rediscover');
      expect(
        rediscover.songs.map((s) => s.id).toSet(),
        {
          for (var i = 0; i < 4; i++) ...['oxxxymiron-$i', 'air-$i'],
        },
      );
    });

    test('describes a mix by its main artists', () {
      final recommender = _recommender();
      final songs = [
        recommender.library.byId['air-0']!,
        recommender.library.byId['air-1']!,
        recommender.library.byId['eminem-0']!,
      ];
      expect(recommender.describeArtists(songs), 'Air, Eminem');
      final respelled = songs.first.copyWith(
        id: 'x',
        artists: const [ArtistRef(id: 'other', name: 'AIR')],
      );
      expect(
        recommender.describeArtists([...songs, respelled]),
        'Air, Eminem',
      );
    });
  });

  test('ListeningGraph links songs played in one session', () {
    final library = LibraryIndex(_library);
    final graph = ListeningGraph.fromPlays([
      (key: _k('air-0'), at: _now),
      (key: _k('eminem-0'), at: _now.add(const Duration(minutes: 4))),
      (key: _k('air-1'), at: _now.add(const Duration(hours: 3))),
    ], library);
    expect(graph.songLink(_k('air-0'), _k('eminem-0')), greaterThan(0));
    expect(graph.songLink(_k('eminem-0'), _k('air-1')), 0);
    expect(graph.artistLink('air', 'eminem'), greaterThan(0));
  });
}
