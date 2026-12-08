import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/design.dart';

import 'design_harness.dart';

const _tabs = [
  RondoTab(icon: RondoIcons.home, label: 'Home'),
  RondoTab(icon: RondoIcons.disc, label: 'Browse'),
  RondoTab(icon: RondoIcons.download, label: 'Downloads'),
  RondoTab(icon: RondoIcons.sliders, label: 'Settings'),
];

Widget _shell({
  ValueChanged<int>? onTab,
  VoidCallback? onOpen,
  VoidCallback? onPrevious,
  VoidCallback? onPlayPause,
  VoidCallback? onNext,
}) => Column(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    MiniPlayer(
      title: 'Song title',
      subtitle: 'Artist name',
      progress: 0.38,
      playing: true,
      onOpen: onOpen ?? () {},
      onPrevious: onPrevious ?? () {},
      onPlayPause: onPlayPause ?? () {},
      onNext: onNext ?? () {},
    ),
    RondoTabBar(tabs: _tabs, selected: 0, onSelected: onTab ?? (_) {}),
  ],
);

void main() {
  setUpAll(loadDesignFonts);

  testWidgets('tabs report their index and the active one is selected', (
    tester,
  ) async {
    int? tapped;
    await tester.pumpWidget(designApp(_shell(onTab: (i) => tapped = i)));
    await tester.tap(find.text('Downloads'));
    expect(tapped, 2);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Home')),
      containsSemantics(
        label: 'Home',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('mini player controls', (tester) async {
    var opened = 0;
    var toggled = 0;
    var skipped = 0;
    var back = 0;
    await tester.pumpWidget(
      designApp(
        _shell(
          onOpen: () => opened++,
          onPlayPause: () => toggled++,
          onNext: () => skipped++,
          onPrevious: () => back++,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Pause'));
    await tester.tap(find.byTooltip('Next track'));
    await tester.tap(find.byTooltip('Previous track'));
    await tester.tap(find.text('Song title'));
    expect((opened, toggled, skipped, back), (1, 1, 1, 1));
    expect(tester.getSize(find.byTooltip('Pause')), const Size(44, 44));
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('shell at $width px', (tester) async {
      useWindow(tester, width, 200);
      await tester.pumpWidget(designApp(_shell()));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Column).first,
        matchesGoldenFile('goldens/shell_${width.toInt()}.png'),
      );
    });
  }

  testWidgets('meets the tap target and label guidelines', (tester) async {
    await tester.pumpWidget(designApp(_shell()));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    // No textContrastGuideline: tab labels sit on whole-tab semantics nodes,
    // so it samples background, not text. Colours are covered by
    // app_palette_test (muted and text on every surface).
  });
}
