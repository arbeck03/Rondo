import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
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

  testWidgets('Home settings list every Home row, on or off', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 390, 1300);
    final container = createProviderContainer();
    await tester.pumpWidget(
      createTestApp(
        providerContainer: container,
        home: const SettingsSectionPage(section: SettingsSection.home),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (final row in [
      'New in your library',
      'Recent releases',
      'Mixed from your library',
      'Recently played',
      'Favourites',
      'Playlists',
      'Frequently played',
    ]) {
      expect(find.text(row), findsWidgets);
    }
    await expectLater(
      find.byType(SettingsSectionPage),
      matchesGoldenFile('goldens/home_settings.png'),
    );

    expect(
      container.read(settingProvider(AppSetting.recentlyAddedHidden)),
      isFalse,
    );
    await tester.tap(find.text('New in your library'));
    await tester.pump();
    expect(
      container.read(settingProvider(AppSetting.recentlyAddedHidden)),
      isTrue,
    );
  });
}
