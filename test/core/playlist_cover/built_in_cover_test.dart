import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlist_cover/built_in_cover.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  // The goldens are the source of assets/images/built_in_*.jpg (1024 px):
  // magick <golden> -quality 92 -sampling-factor 4:4:4 <asset>
  for (final cover in BuiltInCover.values) {
    testWidgets('cover ${cover.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(1024, 1024)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          child: CustomPaint(painter: BuiltInCoverPainter(cover)),
        ),
      );
      await expectLater(
        find.byType(CustomPaint),
        matchesGoldenFile('goldens/built_in_${cover.name}.png'),
      );
    });
  }

  test('each playlist Rondo makes has its cover', () {
    String daily(String slug) =>
        EphemeralPlaylistId.dailyMix(slug, DateTime(2026, 12, 26));

    expect(
      {
        for (final id in [
          EphemeralPlaylistId.likedSongs('u'),
          EphemeralPlaylistId.onRepeat('u'),
          for (final slug in [
            'daily-1',
            'daily-2',
            'daily-3',
            'discover',
            'rediscover',
            'listenbrainz',
            'part-morning',
            'part-night',
            'steady-metal',
            'waiting',
          ])
            daily(slug),
        ])
          BuiltInCover.of(id),
      },
      BuiltInCover.values.toSet(),
    );
    expect(BuiltInCover.of(daily('part-afternoon')), BuiltInCover.daytime);
    expect(BuiltInCover.of(daily('part-evening')), BuiltInCover.evening);
    expect(BuiltInCover.of(daily('something-new')), BuiltInCover.discover);
  });

  test('other playlists keep theirs', () {
    for (final id in [
      'playlist-1',
      EphemeralPlaylistId.smart('rules'),
      EphemeralPlaylistId.drift,
      EphemeralPlaylistId.instantMix('song', DateTime(2026)),
    ]) {
      expect(BuiltInCover.of(id), isNull);
    }
  });
}
