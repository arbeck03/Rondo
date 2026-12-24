import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/presentation/pages/settings/changelog_sheet.dart';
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

  testWidgets('About shows the app, its actions and the source link', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(),
        home: const SettingsSectionPage(section: SettingsSection.about),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Rondo'), findsOneWidget);
    expect(find.text('1.0.0, build 1'), findsOneWidget);
    expect(find.text('What changed in each version'), findsOneWidget);
    expect(find.text('Palette settings'), findsNothing);
    expect(find.text('Send the app log'), findsOneWidget);
    expect(find.textContaining('analytics'), findsNothing);
    expect(find.text('A fork of JellyBox Player, AGPL-3.0'), findsOneWidget);
    expect(find.text('Source code'), findsOneWidget);
    expect(find.text('Licences'), findsOneWidget);
    await expectLater(
      find.byType(SettingsSectionPage),
      matchesGoldenFile('goldens/about_settings.png'),
    );
  });

  testWidgets('Changelog opens the release notes and Got it closes them', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(),
        home: const SettingsSectionPage(section: SettingsSection.about),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('What changed in each version'));
    await tester.pumpAndSettle();
    expect(find.text('Rondo ${changelog.first.version}'), findsOneWidget);
    expect(
      find.textContaining(changelog.first.notes.first),
      findsOneWidget,
    );
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(ChangelogSheet), findsNothing);
  });
}
