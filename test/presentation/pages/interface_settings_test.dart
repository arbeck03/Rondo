import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_page.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

void main() {
  setUpAll(() async {
    await loadDesignFonts();
    appInfo = PackageInfo(
      appName: 'Rondo',
      packageName: 'org.arbeck03.rondo',
      version: '1.0.0',
      buildNumber: '1',
    );
  });

  testWidgets('Interface matches ice-T-Interface', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 390, 1180);
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(),
        home: const SettingsSectionPage(section: SettingsSection.interface),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (final label in [
      'Navigation',
      'Default start page',
      'Default browse tab',
      'Look',
      'Color scheme',
      'App font',
      'Animated album covers',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await expectLater(
      find.byType(SettingsSectionPage),
      matchesGoldenFile('goldens/interface_settings.png'),
    );
  });
}
