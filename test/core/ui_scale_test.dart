import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/ui_scale.dart';

class _Binding extends AutomatedTestWidgetsFlutterBinding with UiScale {}

void main() {
  final binding = _Binding();

  tearDown(() => binding.uiScale = 1);

  Future<void> pump(WidgetTester tester, Widget child, {double width = 400}) {
    tester.view
      ..physicalSize = Size(width * 2, 1600)
      ..devicePixelRatio = 2
      ..padding = const FakeViewPadding(top: 48);
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        builder: (context, page) => MediaQuery(
          data: scaledMediaQuery(MediaQuery.of(context), binding.uiScale),
          child: page!,
        ),
        home: child,
      ),
    );
  }

  testWidgets('the page is laid out for the room there is', (tester) async {
    late MediaQueryData seen;
    final page = Builder(
      builder: (context) {
        seen = MediaQuery.of(context);
        return const SizedBox.expand();
      },
    );
    for (final (scale, width) in [(1.0, 400.0), (1.25, 320.0), (0.8, 500.0)]) {
      binding.uiScale = scale;
      await pump(tester, page);
      expect(tester.getSize(find.byType(Navigator)).width, width);
      expect(seen.size.width, width);
      expect(seen.padding.top, 24 / scale);
      expect(seen.devicePixelRatio, 2 * scale);
    }
  });

  testWidgets('a touch lands on what is drawn under it', (tester) async {
    var taps = 0;
    var dragged = 0.0;
    binding.uiScale = 1.25;
    await pump(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 200, top: 400),
          child: GestureDetector(
            onTap: () => taps++,
            onVerticalDragUpdate: (details) => dragged += details.delta.dy,
            child: Container(width: 40, height: 40, color: Colors.white),
          ),
        ),
      ),
    );
    // Its middle is at (220, 420) of the page: (275, 525) of the glass.
    await tester.tapAt(const Offset(275, 525));
    expect(taps, 1);
    await tester.tapAt(const Offset(220, 420));
    expect(taps, 1);

    final finger = await tester.startGesture(const Offset(275, 525));
    await finger.moveBy(const Offset(0, 50));
    dragged = 0;
    await finger.moveBy(const Offset(0, 50));
    await finger.up();
    expect(dragged, 40);
  });

  test('a small phone grows no further than its pages can stand', () {
    expect(UiScale.fit(1.3, const Size(400, 800)), 1.3);
    expect(UiScale.fit(1.3, const Size(360, 700)), 1.2);
    expect(UiScale.fit(1.3, const Size(280, 600)), 1);
    expect(UiScale.fit(0.8, const Size(280, 600)), 0.8);
  });
}
