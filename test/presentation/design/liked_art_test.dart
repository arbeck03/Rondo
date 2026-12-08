import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/liked_art.dart';

void main() {
  // The golden is the source of assets/images/liked_songs.jpg (1024 px).
  testWidgets('liked songs cover', (tester) async {
    tester.view
      ..physicalSize = const Size(1024, 1024)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LikedArt());
    await expectLater(
      find.byType(LikedArt),
      matchesGoldenFile('goldens/liked_art.png'),
    );
  });
}
