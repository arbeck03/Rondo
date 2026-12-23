import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/design.dart';

import 'design_harness.dart';

void main() {
  setUpAll(loadDesignFonts);

  testWidgets('a ring keeps its size around its child', (tester) async {
    await tester.pumpWidget(
      designApp(
        const Center(
          child: ProgressRing(
            value: 0.4,
            size: 44,
            semanticLabel: '12 of 30 songs',
            child: SizedBox.shrink(),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ProgressRing)), const Size(44, 44));
    expect(find.bySemanticsLabel('12 of 30 songs'), findsOneWidget);
  });

  testWidgets('a value outside 0 to 1 is drawn, not thrown', (tester) async {
    for (final value in [-1.0, 0.0, 1.0, 3.0]) {
      await tester.pumpWidget(
        designApp(Center(child: ProgressRing(value: value, size: 24))),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the segmented control reports the segment tapped', (
    tester,
  ) async {
    int? picked;
    await tester.pumpWidget(
      designApp(
        SegmentedControl<int>(
          values: const [0, 1],
          labelOf: (value) => const ['Songs', 'Albums'][value],
          selected: 0,
          onSelected: (value) => picked = value,
        ),
      ),
    );
    await tester.tap(find.text('Albums'));
    expect(picked, 1);
    expect(
      tester.getSemantics(find.text('Songs')),
      containsSemantics(isSelected: true),
    );
  });
}
