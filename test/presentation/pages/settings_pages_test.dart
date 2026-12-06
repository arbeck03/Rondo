import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_page.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    appInfo = PackageInfo(
      appName: 'Rondo',
      packageName: 'org.arbeck03.rondo',
      version: '0.0.0',
      buildNumber: '0',
    );
  });

  testWidgets('settings list shows every section', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(),
        home: const SettingsPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (final section in SettingsSection.values) {
      expect(find.text(section.title), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  for (final section in SettingsSection.values) {
    testWidgets('${section.title} section renders', (tester) async {
      stubScreenPlugins();
      useWindow(tester, 390, 1400);
      await tester.pumpWidget(
        createTestApp(
          providerContainer: createProviderContainer(),
          home: SettingsSectionPage(section: section),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  }
}
