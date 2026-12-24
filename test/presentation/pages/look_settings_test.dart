import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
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

  testWidgets('Look lists every setting of how Rondo looks', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 390, 1700);
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(),
        home: const SettingsSectionPage(section: SettingsSection.look),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (final label in [
      'Start on',
      'Library opens on',
      'Letters beside sorted lists',
      'Look',
      'Black & Ice',
      'Letters',
      'Size of everything',
      'Launcher icon',
      'Let covers move',
      'Colours from the cover of what plays',
      'Glow around what plays',
      'Show my star ratings',
      'Tint album pages with their cover',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await expectLater(
      find.byType(SettingsSectionPage),
      matchesGoldenFile('goldens/look_settings.png'),
    );

    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.text('Size of everything'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('120%'));
    await tester.pumpAndSettle();
    expect(find.text('120%'), findsOneWidget);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(SettingsSectionPage)),
      ).read(uiSizeProvider),
      120,
    );
  });
}
