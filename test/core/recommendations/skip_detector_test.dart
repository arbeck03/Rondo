import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/recommendations/skip_detector.dart';
import 'package:jplayer/src/domain/models/models.dart';

const _a = LibraryItem(
  id: 'a',
  name: 'A',
  kind: ItemKind.song,
  duration: Duration(minutes: 4),
);
const _b = LibraryItem(
  id: 'b',
  name: 'B',
  kind: ItemKind.song,
  duration: Duration(minutes: 4),
);

PlaybackState _state(
  int index,
  Duration position, {
  bool playing = true,
  String source = 'album-1',
}) => PlaybackState(
  album: null,
  songs: const [_a, _b],
  status: playing ? PlaybackStatus.playing : PlaybackStatus.paused,
  position: position,
  cacheProgress: Duration.zero,
  currentMediaIndex: index,
  sourceId: source,
);

void main() {
  late SkipDetector detector;
  final at = DateTime.utc(2026, 12, 9, 12);

  setUp(() => detector = SkipDetector(clock: () => at));

  test('moving on early is a skip', () {
    expect(detector.update(_state(0, Duration.zero)), isNull);
    expect(detector.update(_state(0, const Duration(seconds: 20))), isNull);
    final skip = detector.update(_state(1, Duration.zero));
    expect(skip?.songId, 'a');
    expect(skip?.position, const Duration(seconds: 20));
    expect(skip?.at, at);
  });

  test('finishing a song is not a skip', () {
    detector.update(_state(0, Duration.zero));
    detector.update(_state(0, const Duration(minutes: 3, seconds: 55)));
    expect(detector.update(_state(1, Duration.zero)), isNull);
  });

  test('a song that already counted as a listen is not skipped', () {
    detector.update(_state(0, Duration.zero));
    detector.update(_state(0, const Duration(minutes: 2, seconds: 30)));
    expect(detector.update(_state(1, Duration.zero)), isNull);
  });

  test('starting something else is not a skip', () {
    detector.update(_state(0, Duration.zero));
    detector.update(_state(0, const Duration(seconds: 20)));
    expect(detector.update(_state(1, Duration.zero, source: 'other')), isNull);
  });

  test('a song never played is not skipped', () {
    detector.update(_state(0, Duration.zero, playing: false));
    expect(detector.update(_state(1, Duration.zero)), isNull);
  });

  test('going back to an earlier song is not a skip', () {
    detector
      ..track(_state(0, Duration.zero))
      ..track(_state(0, const Duration(minutes: 3, seconds: 55)));
    expect(detector.track(_state(1, Duration.zero))?.song.id, 'a');
    detector.track(_state(1, const Duration(seconds: 5)));
    expect(detector.track(_state(0, Duration.zero)), isNull);
  });

  test('going back after listening past the threshold still counts as a listen', () {
    detector
      ..track(_state(1, Duration.zero))
      ..track(_state(1, const Duration(minutes: 2, seconds: 30)));
    final end = detector.track(_state(0, Duration.zero));
    expect(end?.song.id, 'b');
    expect(end?.outcome.name, 'listened');
  });
}
