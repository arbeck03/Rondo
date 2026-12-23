import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/widgets/bar_messenger.dart';

void main() {
  testWidgets('a message shows above the bar and its action works', (
    tester,
  ) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => BarMessenger(child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Not available'),
                  action: SnackBarAction(
                    label: 'Retry',
                    onPressed: () => retried++,
                  ),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pump();

    final screen = tester.getSize(find.byType(MaterialApp));
    expect(
      tester.getCenter(find.text('Not available')).dy,
      inExclusiveRange(screen.height * 0.75, screen.height - 40),
    );
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retried, 1);
    expect(find.text('Not available'), findsNothing);

    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Not available'), findsNothing);
  });
}
