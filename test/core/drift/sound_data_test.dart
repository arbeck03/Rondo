import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/drift/sound_data.dart';

import 'sound_file.dart';

void main() {
  final good = soundFile(
    {
      'a': [127, 0, 0],
      'b': [100, 20, 0],
      'c': [-127, 0, 0],
      'песня': [0, 0, 1],
    },
    energy: {'a': 0.1, 'b': 0.9, 'c': 0.5, 'песня': 0.3},
  );

  test('- reads vectors as unit vectors, and ids of any script', () {
    final sound = SoundData.parse(good);
    expect(sound.length, 4);
    expect(sound.projection, 'a1b2c3d4');
    expect(sound.contains('песня'), isTrue);
    expect(sound.likenessOfSongs('a', 'a'), closeTo(1, 1e-5));
    expect(sound.likenessOfSongs('a', 'b'), closeTo(0.98, 0.01));
    expect(sound.likenessOfSongs('песня', 'песня'), closeTo(1, 1e-5));
  });

  test('- opposites count as nothing alike, unknown songs as unknown', () {
    final sound = SoundData.parse(good);
    expect(sound.likenessOfSongs('a', 'c'), 0);
    expect(sound.likenessOfSongs('a', 'x'), isNull);
    expect(sound.loudnessOf('x'), isNull);
    expect(sound.mean({'x': 1}), isNull);
  });

  test('- ranks songs from calm to loud within the library', () {
    final sound = SoundData.parse(good);
    expect(sound.loudnessOf('a'), 0);
    expect(sound.loudnessOf('песня'), closeTo(1 / 3, 1e-6));
    expect(sound.loudnessOf('c'), closeTo(2 / 3, 1e-6));
    expect(sound.loudnessOf('b'), 1);
  });

  test('- equal songs share a place', () {
    final sound = SoundData.parse(
      soundFile({
        for (final id in ['a', 'b', 'c']) id: [1, 2],
      }),
    );
    expect(sound.loudnessOf('a'), 0.5);
    expect(sound.loudnessOf('c'), 0.5);
  });

  test('- finds the middles of two kinds of music', () {
    final sound = SoundData.parse(
      soundFile({
        for (var i = 0; i < 10; i++) 'x$i': [120, i, 0],
        for (var i = 0; i < 10; i++) 'y$i': [0, i, 120],
      }),
    );
    final centres = sound.centres({
      for (var i = 0; i < 10; i++) ...{'x$i': 1, 'y$i': 1, 'gone$i': 5},
    }, groups: 2);
    expect(centres, hasLength(2));
    for (final id in ['x3', 'y3']) {
      expect(
        centres
            .map((c) => sound.likeness(id, c)!)
            .reduce((a, b) => a > b ? a : b),
        greaterThan(0.99),
      );
    }
    expect(sound.centres(const {}), isEmpty);
  });

  group('refuses', () {
    void refused(String name, Uint8List bytes) => test('- $name', () {
      expect(
        () => SoundData.parse(bytes),
        throwsA(isA<SoundDataException>()),
      );
    });

    refused('nothing', Uint8List(0));
    refused(
      'another file',
      Uint8List.fromList([...'<html>…'.codeUnits]..removeLast()),
    );
    refused('a file cut short', good.sublist(0, good.length - 1));
    refused('a file cut in the ids', good.sublist(0, good.length - 40));
    refused('a file with more', Uint8List.fromList([...good, 0]));
    refused(
      'another format',
      soundFile({
        'a': [1],
      }, format: 2),
    );
    refused(
      'a wrong count',
      soundFile({
        'a': [1],
      }, count: 2),
    );
    refused(
      'a header longer than the file',
      Uint8List.fromList(good)..setRange(4, 8, [255, 255, 255, 127]),
    );
    refused(
      'a broken header',
      Uint8List.fromList(good)..[8] = 0x5b,
    );
  });
}
