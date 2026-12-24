import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/mix_maker.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

final _now = DateTime(2026, 12, 22, 20);

LibraryItem _song(String artist, int i, String genre, {double? gain}) =>
    LibraryItem(
      id: '$artist-$i',
      name: '$artist song $i',
      kind: ItemKind.song,
      artists: [ArtistRef(id: artist, name: artist)],
      albumId: 'al-$artist',
      genres: [genre],
      productionYear: 2005,
      gain: gain,
    );

final _library = [
  for (final (artist, genre, gain) in [
    ('Evening One', 'Ambient', -2.0),
    ('Evening Two', 'Ambient', -3.0),
    ('Morning One', 'Metal', -11.0),
    ('Morning Two', 'Metal', -10.0),
    ('Unheard One', 'Metal', -9.0),
    ('Unheard Two', 'Ambient', -1.0),
    ('Unheard Three', 'Jazz', null),
  ])
    for (var i = 0; i < 10; i++) _song(artist, i, genre, gain: gain),
];

MixMaker _maker() {
  final library = LibraryIndex(_library);
  final plays = <PlayRecord>[
    for (final song in _library)
      if (!song.id.startsWith('Unheard'))
        for (var day = 0; day < 3; day++)
          (
            key: library.keyOf(song)!,
            at: DateTime(
              2026,
              12,
              10 + day,
              song.id.startsWith('Evening') ? 20 : 8,
            ).toUtc(),
          ),
  ];
  final skips = <SkipRecord>[
    for (final song in _library)
      if (song.id.startsWith('Morning'))
        (key: library.keyOf(song)!, at: DateTime(2026, 12, 14).toUtc()),
  ];
  return MixMaker(
    Recommender(
      library: library,
      profile: TasteProfile.build(
        library: library,
        plays: plays,
        skips: skips,
        now: _now,
      ),
      plays: plays,
      skips: skips,
      random: Random(1),
      clock: () => _now,
    ),
    clock: () => _now,
  );
}

int _of(Iterable<LibraryItem> songs, String prefix) =>
    songs.where((song) => song.id.startsWith(prefix)).length;

void main() {
  test('a mix for the time of day holds what is played then', () {
    final plans = _maker().mixes();
    expect(
      plans.map((plan) => plan.slug),
      ['part-morning', 'part-evening', 'steady-ambient', 'waiting'],
    );
    final evening = plans[1].songs.take(15).toList();
    expect(_of(evening, 'Evening'), greaterThan(_of(evening, 'Morning')));
    expect(plans[1].description, 'Because it’s evening');
  });

  test('the genre skipped least, only when it is clear', () {
    expect(_maker().steadyFamily()?.name, 'ambient');
  });

  test('never played says how many songs are waiting', () {
    final waiting = _maker().mixes().last;
    expect(waiting.description, '30 songs waiting');
    expect(_of(waiting.songs, 'Unheard'), waiting.songs.length);
  });

  test('the sliders pull towards loud or quiet, known or forgotten', () {
    final maker = _maker();
    final quiet = maker.songs(
      'waiting',
      tuning: const MixTuning(loud: 0),
      count: 4,
    );
    final loud = maker.songs(
      'waiting',
      tuning: const MixTuning(loud: 1),
      count: 4,
    );
    expect(_of(quiet, 'Unheard Two'), greaterThan(_of(loud, 'Unheard Two')));
    expect(_of(loud, 'Unheard One'), greaterThan(_of(quiet, 'Unheard One')));

    final forgotten = maker.songs(
      'steady-ambient',
      tuning: const MixTuning(forgotten: 1),
      count: 4,
    );
    final known = maker.songs(
      'steady-ambient',
      tuning: const MixTuning(forgotten: 0),
      count: 4,
    );
    expect(_of(known, 'Unheard'), 0);
    expect(_of(forgotten, 'Unheard'), greaterThan(0));
  });

  test('loudness is measured against the library, or left out', () {
    final maker = _maker();
    expect(maker.loudnessOf(_library[20]), greaterThan(0.8));
    expect(maker.loudnessOf(_library[0]), lessThan(0.4));
    expect(maker.loudnessOf(_library.last), isNull);
  });

  test('a reason is a fact about the song', () {
    final maker = _maker();
    LibraryItem song(String id) => _library.firstWhere((s) => s.id == id);
    expect(
      maker.reasonOf(song('Evening One-1'), 'part-evening'),
      const MixReason(MixReasonKind.partOfDay, count: 3, part: DayPart.evening),
    );
    expect(
      maker.reasonOf(song('Unheard Two-1'), 'steady-ambient')?.kind,
      MixReasonKind.neverPlayed,
    );
    expect(
      maker.reasonOf(song('Unheard Two-1'), 'waiting'),
      const MixReason(MixReasonKind.family, name: 'Ambient'),
    );
  });
}
