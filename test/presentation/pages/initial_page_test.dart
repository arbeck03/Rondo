import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/initial_page.dart';

import '../design/design_harness.dart';

void main() {
  setUpAll(loadDesignFonts);

  testWidgets('shows the mark, wordmark and loading line', (tester) async {
    await tester.pumpWidget(designApp(const InitialPage()));

    expect(find.byType(RondoMark), findsOneWidget);
    expect(find.text('Rondo'), findsOneWidget);
    expect(find.text('Loading…'), findsOneWidget);
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('splash at $width px matches the design', (tester) async {
      useWindow(tester, width, 844);
      await tester.pumpWidget(designApp(const InitialPage()));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/splash_${width.toInt()}.png'),
      );
    });
  }
}
