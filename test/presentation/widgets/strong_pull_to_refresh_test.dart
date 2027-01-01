import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/strong_pull_to_refresh.dart';

void main() {
  testWidgets('requires a strong downward pull before triggering refresh', (
    tester,
  ) async {
    var refreshed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: Themes.of(ColorTheme.blackIce),
        home: Scaffold(
          body: StrongPullToRefresh(
            onRefresh: () async => refreshed++,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              children: const [
                SizedBox(height: 1200, child: Text('Artist content')),
              ],
            ),
          ),
        ),
      ),
    );

    // Light accidental downward pull should not trigger refresh.
    await tester.drag(find.byType(ListView), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(refreshed, 0);

    // Deliberate strong downward pull past the threshold triggers refresh.
    await tester.drag(find.byType(ListView), const Offset(0, 420));
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  });
}
