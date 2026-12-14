import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';

Candidate<String> _candidate(
  String id,
  String title, {
  String artist = 'Harbor Static',
  String album = 'Wireframe',
  int trackNumber = 0,
  Duration duration = Duration.zero,
}) => (
  value: id,
  title: title,
  artist: artist,
  album: album,
  discNumber: 1,
  trackNumber: trackNumber,
  duration: duration,
);

void main() {
  const query = TrackQuery(
    title: 'Signal Path',
    artist: 'Harbor Static',
    album: 'Wireframe',
    trackNumber: 1,
  );

  test('the same album wins over the same title elsewhere', () {
    final match = matchTrack(query, [
      _candidate('single', 'Signal Path', album: 'Signal Path'),
      _candidate('album', 'Signal Path'),
    ]);

    expect(match?.value, 'album');
  });

  test('title and artist are enough when the album differs', () {
    final match = matchTrack(query, [
      _candidate('best-of', 'Signal Path', album: 'Collected'),
    ]);

    expect(match?.value, 'best-of');
  });

  test('case, accents, punctuation and featured artists are ignored', () {
    final match = matchTrack(
      const TrackQuery(title: 'Café — Déjà Vu', artist: 'Sigur Rós'),
      [
        _candidate(
          'x',
          'cafe deja vu (feat. Someone)',
          artist: 'SIGUR ROS feat. Someone',
        ),
      ],
    );

    expect(match?.value, 'x');
  });

  test('another artist or another version is rejected', () {
    expect(
      matchTrack(query, [
        _candidate('cover', 'Signal Path', artist: 'The Imitators'),
        _candidate('live', 'Signal Path (Live)'),
        _candidate('remix', 'Signal Path - Club Remix'),
      ]),
      isNull,
    );
  });

  test('two lengths under one name are ambiguous without a wanted one', () {
    expect(
      matchTrack(query, [
        _candidate(
          'short',
          'Signal Path',
          duration: const Duration(minutes: 2),
        ),
        _candidate('long', 'Signal Path', duration: const Duration(minutes: 7)),
      ]),
      isNull,
    );
  });

  test('the position settles a renamed track only on an album listing', () {
    final renamed = [_candidate('one', 'Signalpfad', trackNumber: 1)];

    expect(matchTrack(query, renamed), isNull);
    expect(matchTrack(query, renamed, byPosition: true)?.value, 'one');
  });
}
