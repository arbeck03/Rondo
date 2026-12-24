import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/app.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/library/check_up.dart';
import 'package:jplayer/src/domain/providers/check_up_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/pages/downloads_page.dart';
import 'package:jplayer/src/presentation/pages/pages.dart';
import 'package:jplayer/src/presentation/pages/saved/pack_page.dart';
import 'package:jplayer/src/presentation/pages/saved/saving_page.dart';
import 'package:jplayer/src/presentation/pages/settings/check_up_page.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/screen_factory.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'presentation/design/board_library.dart';
import 'presentation/design/design_harness.dart';

class _SignedIn extends AuthNotifier {
  @override
  Future<bool?> build() async => true;
}

class _NoHistory extends ListeningHistoryNotifier {
  @override
  Future<ListeningHistory> build() async =>
      ListeningHistory(plays: [], albums: {});
}

/// Starts the app itself, with its own router, and walks through the pages.
void main() {
  late Directory folder;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    folder = await Directory.systemTemp.createTemp('app_routes');
    await databaseFactory.setDatabasesPath(folder.path);
    await loadDesignFonts();
    deviceId = 'test-device';
    appInfo = PackageInfo(
      appName: 'Rondo',
      packageName: 'org.arbeck03.rondo',
      version: '1.2.6',
      buildNumber: '318',
    );
  });

  tearDownAll(() => folder.delete(recursive: true));

  testWidgets('starts on Home, and every new page opens and closes', (
    tester,
  ) async {
    final container = await pumpBoard(
      tester,
      const App(screenFactory: ScreenFactory()),
      overrides: [
        authProvider.overrideWith(_SignedIn.new),
        listeningHistoryProvider.overrideWith(_NoHistory.new),
        recommenderProvider.overrideWith((_) async => null),
        downloadedAlbumsProvider.overrideWith((_) async => const []),
        playedAlbumsProvider.overrideWith((_, _) async => const []),
        downloadedPlaylistsProvider.overrideWith((_) async => const []),
        downloadedSongsProvider.overrideWith((_) async => const []),
        standaloneDownloadedSongsProvider.overrideWith((_) async => const []),
        checkUpProvider.overrideWith(
          (_) => const AsyncData((
            albums: 2,
            good: 2,
            findings: <CheckUpKind, List<CheckUpFinding>>{},
          )),
        ),
      ],
    );
    await settleBoard(tester);
    expect(find.byType(HomePage), findsOneWidget);
    final home = GoRouter.of(tester.element(find.byType(HomePage)));
    Future<void> visit(
      Routes route,
      Type page, {
      Map<String, String> parameters = const {},
      Object? extra,
    }) async {
      home.goNamed(route.name, pathParameters: parameters, extra: extra);
      await settleBoard(tester);
      expect(find.byType(page), findsOneWidget, reason: route.name);
      expect(tester.takeException(), isNull, reason: route.name);
    }

    await visit(Routes.browse, BrowsePage);
    await visit(Routes.downloads, DownloadsPage);
    await visit(Routes.pack, PackPage);
    await tester.tap(find.byTooltip('Back').last);
    await settleBoard(tester);
    expect(find.byType(DownloadsPage), findsOneWidget);
    await visit(Routes.saving, SavingPage);
    await visit(Routes.search, SearchPage);
    await visit(Routes.settings, SettingsPage);
    for (final section in SettingsSection.values) {
      await visit(
        Routes.settingsSection,
        SettingsSectionPage,
        parameters: {'section': section.name},
      );
    }
    await visit(Routes.health, CheckUpPage);
    await visit(
      Routes.healthList,
      CheckUpListPage,
      extra: {'kind': CheckUpKind.gaps},
    );
    await visit(Routes.home, HomePage);

    for (final order in PlayedOrder.values) {
      home.goNamed(
        ShellBranch.home.nameOf(Routes.playedAlbums),
        pathParameters: {'order': order.name},
      );
      await settleBoard(tester);
      expect(
        tester.widget<PlayedAlbumsPage>(find.byType(PlayedAlbumsPage)).order,
        order,
      );
      expect(find.text('Nothing played'), findsOneWidget);
    }
    await visit(Routes.home, HomePage);

    for (final route in Routes.values) {
      if (route.path.contains(':')) continue;
      expect(
        () => home.namedLocation(route.name),
        returnsNormally,
        reason: route.name,
      );
    }

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(minutes: 1));
  });
}
