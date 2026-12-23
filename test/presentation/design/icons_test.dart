import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/design.dart';

import 'design_harness.dart';

void main() {
  setUpAll(loadDesignFonts);

  test('every icon is a 24×24 SVG', () {
    for (final icon in RondoIcons.values) {
      expect(icon.svg(), startsWith('<svg'), reason: icon.name);
      expect(icon.svg(), contains('viewBox="0 0 24 24"'), reason: icon.name);
    }
  });

  testWidgets('RondoIcon follows the icon theme and labels itself', (
    tester,
  ) async {
    await tester.pumpWidget(
      designApp(
        const IconTheme(
          data: IconThemeData(size: 30, color: Colors.red),
          child: RondoIcon(RondoIcons.search, semanticLabel: 'Search'),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RondoIcon)), const Size(30, 30));
    expect(find.bySemanticsLabel('Search'), findsOneWidget);
  });

  testWidgets('icon sheet', (tester) async {
    useWindow(tester, 360, 480);
    await tester.pumpWidget(
      designApp(
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final icon in RondoIcons.values)
                SizedBox(
                  width: 32,
                  height: 32,
                  child: Center(child: RondoIcon(icon)),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Wrap),
      matchesGoldenFile('goldens/icons_blackIce.png'),
    );
  });
}
