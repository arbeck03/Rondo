import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/widgets/keyboard_overlap.dart';

void main() {
  for (final banner in [false, true]) {
    testWidgets('pages see only the uncovered keyboard '
        '${banner ? 'under a banner' : ''}', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 30, bottom: 24)
        ..viewPadding = const FakeViewPadding(top: 30, bottom: 24);
      addTearDown(tester.view.reset);

      final covered = ValueNotifier<double>(0);
      late MediaQueryData seen;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            resizeToAvoidBottomInset: false,
            body: Column(
              children: [
                Expanded(
                  child: KeyboardOverlap(
                    coveredBelow: covered,
                    removeTop: banner,
                    child: Builder(
                      builder: (context) {
                        seen = MediaQuery.of(context);
                        return const SizedBox.expand();
                      },
                    ),
                  ),
                ),
                SizeReporter(
                  onHeight: (h) => covered.value = h + 80,
                  child: const SizedBox(height: 64),
                ),
              ],
            ),
            bottomNavigationBar: const SizedBox(height: 80),
          ),
        ),
      );
      await tester.pump();
      expect(seen.viewInsets.bottom, 0);
      expect(seen.padding.top, banner ? 0 : 30);

      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      await tester.pump();
      await tester.pump();
      // 340 of keyboard, 64 + 80 of it over the mini player and tab bar.
      expect(seen.viewInsets.bottom, 340 - 64 - 80);
      expect(seen.padding.top, banner ? 0 : 30);

      tester.view.viewInsets = const FakeViewPadding(bottom: 100);
      await tester.pump();
      expect(seen.viewInsets.bottom, 0);
    });
  }
}
