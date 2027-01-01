import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/motion.dart';

void main() {
  testWidgets('SmoothSlot renders present child at full height immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SmoothSlot(
            child: SizedBox(width: 200, height: 120),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SmoothSlot)).height, 120);
  });

  testWidgets('SmoothSlot glides open smoothly when content arrives later', (
    tester,
  ) async {
    Widget build(Widget? child) => MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            SmoothSlot(child: child),
            const SizedBox(key: ValueKey('below'), width: 200, height: 60),
          ],
        ),
      ),
    );

    await tester.pumpWidget(build(null));
    expect(tester.getTopLeft(find.byKey(const ValueKey('below'))).dy, 0);

    await tester.pumpWidget(
      build(const SizedBox(key: ValueKey('hero'), width: 200, height: 120)),
    );
    final midStart = tester.getTopLeft(find.byKey(const ValueKey('below'))).dy;
    expect(midStart, lessThan(2));

    await tester.pump(const Duration(milliseconds: 90));
    final midWay = tester.getTopLeft(find.byKey(const ValueKey('below'))).dy;
    expect(midWay, greaterThan(20));
    expect(midWay, lessThan(120));

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(const ValueKey('below'))).dy, 120);
  });

  testWidgets('SmoothSlot respects disableAnimations', (tester) async {
    Widget build(Widget? child) => MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(
          body: Column(
            children: [
              SmoothSlot(child: child),
              const SizedBox(key: ValueKey('below'), width: 200, height: 60),
            ],
          ),
        ),
      ),
    );

    await tester.pumpWidget(build(null));
    await tester.pumpWidget(
      build(const SizedBox(key: ValueKey('hero'), width: 200, height: 120)),
    );
    expect(tester.getTopLeft(find.byKey(const ValueKey('below'))).dy, 120);
  });
}
