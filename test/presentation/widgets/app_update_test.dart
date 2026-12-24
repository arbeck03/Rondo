import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/update/app_release.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/presentation/widgets/app_update.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

final _release = AppRelease(
  id: 'a',
  version: '1.3.0',
  versionCode: 2320,
  url: Uri.parse('https://downloads.example.org/rondo-1.3.0-arm64.apk'),
  sha256: '',
  size: 31356477,
  notes: const [
    'A notification when a new version is out',
    'Update without leaving the app',
  ],
);

class _Updates extends AppUpdateNotifier {
  _Updates(AppUpdateState initial) : super(url: '') {
    state = initial;
  }

  int installs = 0;
  int dismissals = 0;

  @override
  Future<void> install() async => installs++;

  @override
  Future<void> seen() async {}

  @override
  Future<void> dismiss() async => dismissals++;
}

void main() {
  setUpAll(loadDesignFonts);

  Future<_Updates> pump(
    WidgetTester tester,
    AppUpdateState state,
    Widget child,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    final updates = _Updates(state);
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(
          overrides: [appUpdateProvider.overrideWith((_) => updates)],
        ),
        home: Scaffold(
          body: Align(alignment: Alignment.topCenter, child: child),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    return updates;
  }

  final available = AppUpdateState(
    enabled: true,
    phase: UpdatePhase.available,
    release: _release,
  );

  testWidgets('the banner opens the sheet, and its button updates', (
    tester,
  ) async {
    final updates = await pump(tester, available, const AppUpdateBanner());
    expect(find.text('Rondo 1.3.0 is ready'), findsOneWidget);
    await tester.tap(find.text('Look'));
    await tester.pumpAndSettle();
    expect(find.byType(AppUpdateSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppUpdateSheet),
        matching: find.textContaining('31 MB'),
      ),
      findsOneWidget,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/app_update_sheet.png'),
    );
    await tester.tap(find.text('Update now'));
    expect(updates.installs, 1);
  });

  testWidgets('Later in the sheet closes the banner', (tester) async {
    final updates = await pump(tester, available, const AppUpdateBanner());
    await tester.tap(find.text('Look'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Later'));
    expect(updates.dismissals, 1);
  });

  testWidgets('the sheet shows progress and errors', (tester) async {
    final updates = await pump(
      tester,
      available.copyWith(phase: UpdatePhase.downloading, progress: 0.4),
      const AppUpdateSheet(),
    );
    expect(find.textContaining('40 %'), findsOneWidget);
    expect(find.text('Cancel the download'), findsOneWidget);
    updates.state = available.copyWith(error: () => 'No space');
    await tester.pump();
    expect(find.text('No space'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('About offers the check and the switch', (tester) async {
    await pump(
      tester,
      const AppUpdateState(enabled: true, phase: UpdatePhase.upToDate),
      const Column(
        children: [AppUpdateSettings(), AppUpdateNotifySwitch()],
      ),
    );
    expect(find.text('You have the newest version'), findsOneWidget);
    expect(find.text('Tell me about new versions'), findsOneWidget);
  });
}
