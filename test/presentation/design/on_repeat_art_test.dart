import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/on_repeat_art.dart';

void main() {
  // The golden is the source of assets/images/on_repeat.jpg (1024 px).
  testWidgets('on repeat cover', (tester) async {
    tester.view
      ..physicalSize = const Size(1024, 1024)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const OnRepeatArt());
    await expectLater(
      find.byType(OnRepeatArt),
      matchesGoldenFile('goldens/on_repeat_art.png'),
    );
  });
}
