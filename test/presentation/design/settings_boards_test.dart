import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/network/outside_contacts.dart';
import 'package:jplayer/src/core/update/app_release.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/providers/server_probe_provider.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/outside_contacts_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/storage_use_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_page.dart';
import 'package:jplayer/src/presentation/widgets/app_update.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'board_library.dart';
import 'design_harness.dart';

const _accounts = [
  ServerAccount(
    serverId: 'boards',
    serverType: ServerType.subsonic,
    url: 'http://192.168.1.22:4533',
    remoteUrl: 'https://music.example.ts.net',
    userId: 'anna',
    userName: 'anna',
    token: '',
    serverName: 'Home server',
    productName: 'Navidrome',
  ),
  ServerAccount(
    serverId: 'gonic',
    serverType: ServerType.subsonic,
    url: 'http://192.168.1.30:4747',
    userId: 'anna',
    userName: 'anna',
    token: '',
    serverName: 'Gonic box',
    productName: 'OpenSubsonic',
  ),
  ServerAccount(
    serverId: 'office',
    serverType: ServerType.subsonic,
    url: 'https://office.example.com',
    userId: 'anna',
    userName: 'anna',
    token: '',
    serverName: 'Office',
    needsReauth: true,
  ),
];

class _ListenBrainz extends ListenBrainzAccountNotifier {
  _ListenBrainz(super.ref) : super(restore: false) {
    state = const ListenBrainzAccount(
      status: ListenBrainzStatus.connected,
      userName: 'anna',
    );
  }
}

class _LastFm extends LastFmAccountNotifier {
  _LastFm(super.ref) : super(restore: false);
}

class _Lidarr extends LidarrAccountNotifier {
  _Lidarr(super.ref, {bool connected = true}) : super(restore: false) {
    if (connected) {
      state = const LidarrAccount(
        status: LidarrStatus.connected,
        url: 'http://192.168.1.22:8686',
        apiKey: 'key',
        version: '2.9.6',
      );
    }
  }
}

class _Octo extends StateNotifier<OctoState> with Mock implements OctoNotifier {
  _Octo()
    : super(
        const OctoState(
          status: OctoStatus.ready,
          supported: true,
          enabled: true,
          url: 'https://octo.example.com',
        ),
      );
}

class _Contacts extends OutsideContacts {
  @override
  DateTime? lastOf(OutsideService service) => switch (service) {
    OutsideService.server => DateTime.now(),
    OutsideService.listenBrainz => DateTime.now().subtract(
      const Duration(minutes: 3, seconds: 5),
    ),
    _ => null,
  };
}

class _Probe extends Mock implements ServerProbeService {
  @override
  Future<ServerIdentity?> probe(String serverUrl) async =>
      serverUrl.contains('other')
      ? const ServerIdentity(
          serverUrl: 'https://other.example.com',
          serverType: ServerType.subsonic,
          serverId: 'other',
        )
      : const ServerIdentity(
          serverUrl: 'https://music.example.ts.net',
          serverType: ServerType.subsonic,
          serverId: 'boards',
        );
}

class _Updates extends AppUpdateNotifier {
  _Updates() : super(url: '') {
    state = AppUpdateState(
      enabled: true,
      phase: UpdatePhase.available,
      release: AppRelease(
        id: 'a',
        version: '1.3',
        versionCode: 400,
        url: Uri.parse('https://example.com/rondo.apk'),
        sha256: '',
        size: 31 * 1000 * 1000,
        notes: const [
          'A calmer Home',
          'Lyrics sync better',
          'Fixes for casting',
        ],
      ),
    );
  }
}

/// `Settings` and the pages, sheets and dialogs under it, next to their
/// boards in `design/v2`.
void main() {
  setUpAll(() async {
    await loadDesignFonts();
    appInfo = PackageInfo(
      appName: 'Rondo',
      packageName: 'org.arbeck03.rondo',
      version: '1.2.6',
      buildNumber: '318',
    );
  });

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  List<Override> overrides({bool lidarr = true}) => [
    accountsProvider.overrideWith((_) => _accounts),
    currentServerTypeProvider.overrideWith((_) => ServerType.subsonic),
    baseUrlProvider.overrideWith((_) => 'http://192.168.1.22:4533'),
    serverAddressesProvider.overrideWith(
      (_) => const ServerAddresses(
        home: 'http://192.168.1.22:4533',
        remote: 'https://music.example.ts.net',
      ),
    ),
    serverAnswerTimeProvider.overrideWith(
      (_) => const Duration(milliseconds: 8),
    ),
    deviceHasCellularProvider.overrideWithValue(true),
    serverProbeServiceProvider.overrideWithValue(_Probe()),
    listenBrainzAccountProvider.overrideWith(_ListenBrainz.new),
    lastFmAccountProvider.overrideWith(_LastFm.new),
    lidarrAccountProvider.overrideWith(
      (ref) => _Lidarr(ref, connected: lidarr),
    ),
    octoProvider.overrideWith((_) => _Octo()),
    outsideContactsProvider.overrideWith((_) => _Contacts()),
    storageUseProvider.overrideWith(
      (_) async => (
        saved: 5800 * 1024 * 1024,
        savedSongs: 212,
        recent: 1600 * 1024 * 1024,
        covers: 400 * 1024 * 1024,
      ),
    ),
  ];

  Future<ProviderContainer> open(
    WidgetTester tester,
    SettingsSection? section, {
    double textScale = 1,
    ColorTheme theme = ColorTheme.blackIce,
    bool offline = false,
    Map<String, Object> prefs = const {},
    List<Override> more = const [],
    bool lidarr = true,
  }) => pumpBoard(
    tester,
    section == null
        ? const SettingsPage()
        : SettingsSectionPage(section: section),
    textScale: textScale,
    theme: theme,
    offline: offline,
    prefs: prefs,
    overrides: [
      ...overrides(lidarr: lidarr),
      ...more,
    ],
  );

  /// Opens [sheet] over the settings, as a tap would.
  Future<void> openSheet(
    WidgetTester tester,
    Widget sheet, {
    List<Override> more = const [],
    bool lidarr = true,
  }) async {
    await open(
      tester,
      SettingsSection.connections,
      more: more,
      lidarr: lidarr,
    );
    final context = tester.element(find.byType(SettingsSectionPage));
    ServiceSheet.show(context, sheet);
    await settleBoard(tester);
  }

  testWidgets('Settings', (tester) async {
    await open(tester, null);
    expect(find.text('Home server'), findsOneWidget);
    expect(find.text('At home, answers in 8 ms'), findsOneWidget);
    await boardGolden(tester, 'settings');
  });

  testWidgets('Settings without a connection', (tester) async {
    await open(tester, null, offline: true);
    expect(find.text('No answer right now'), findsOneWidget);
  });

  testWidgets('Settings finds a switch by its name', (tester) async {
    await open(tester, null);
    await tester.tap(find.byTooltip('Search settings'));
    await settleBoard(tester);
    await tester.enterText(find.byType(TextField), 'lyr');
    await settleBoard(tester);
    expect(find.text('Lyrics'), findsOneWidget);
    expect(find.text('Find missing lyrics'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await settleBoard(tester);
    expect(find.text('Nothing in Settings is called “zzz”.'), findsOneWidget);
  });

  testWidgets('Servers', (tester) async {
    await open(tester, SettingsSection.servers);
    expect(find.text('It wants your password again'), findsOneWidget);
    await boardGolden(tester, 'servers');
  });

  testWidgets('EditAddress', (tester) async {
    await open(tester, SettingsSection.servers);
    await tester.tap(find.byTooltip('Change the away address'));
    await settleBoard(tester);
    expect(find.textContaining('Reached it. Same library'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'https://other.example.com');
    await tester.pump(const Duration(seconds: 1));
    await settleBoard(tester);
    expect(
      find.text('That address answers as a different server.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await settleBoard(tester);
    // Nothing is saved for another server.
    expect(find.byType(AddressSheet), findsOneWidget);
  });

  testWidgets('LogOut', (tester) async {
    await open(tester, SettingsSection.servers);
    showConfirmDialog(
      tester.element(find.byType(SettingsSectionPage)),
      title: 'Log out of Gonic box?',
      message:
          '34 songs saved from it (412 MB) leave this phone. Nothing on the '
          'server changes.',
      cancelLabel: 'Stay',
      confirmLabel: 'Log out',
      destructive: true,
    );
    await settleBoard(tester);
    await boardGolden(tester, 'log_out');
  });

  testWidgets('Sound', (tester) async {
    await open(tester, SettingsSection.sound);
    await boardGolden(tester, 'sound');
    await tester.tap(find.text('Lyrics'));
    await settleBoard(tester);
    expect(find.text('Find missing lyrics'), findsOneWidget);
  });

  testWidgets('Quality', (tester) async {
    final container = await open(tester, SettingsSection.quality);
    await tester.tap(find.text('Mobile data'));
    await settleBoard(tester);
    await tester.tap(find.text('Very good'));
    await settleBoard(tester);
    expect(
      container.read(streamQualityCellularProvider),
      StreamQuality.kbps192,
    );
    expect(container.read(streamQualityWifiProvider), StreamQuality.original);
    expect(find.text('192 kbps, about 86 MB an hour'), findsOneWidget);
    await boardGolden(tester, 'quality');
  });

  testWidgets('Storage and ClearCache', (tester) async {
    await open(tester, SettingsSection.storage);
    await boardGolden(tester, 'storage');
    await tester.tap(find.text('Clear recent listening'));
    await settleBoard(tester);
    expect(
      find.textContaining('The 212 songs you saved stay where they are.'),
      findsOneWidget,
    );
    await boardGolden(tester, 'clear_cache');
  });

  testWidgets('Look', (tester) async {
    final container = await open(tester, SettingsSection.look);
    await boardGolden(tester, 'look');
    await tester.tap(find.text('Paper & Cobalt'));
    await settleBoard(tester);
    expect(container.read(colorThemeProvider), ColorTheme.paperCobalt);
    // The icon follows the colours until one is chosen.
    expect(container.read(launcherIconProvider), ColorTheme.paperCobalt);
    container
        .read(appSettingsProvider.notifier)
        .setValue(AppSetting.launcherIcon, ColorTheme.inkVolt.name);
    expect(container.read(launcherIconProvider), ColorTheme.inkVolt);
  });

  testWidgets('Integrations', (tester) async {
    await open(tester, SettingsSection.connections);
    expect(find.text('Connected as anna'), findsOneWidget);
    await boardGolden(tester, 'integrations');
  });

  testWidgets('OctoSet', (tester) async {
    await openSheet(tester, const OctoSheet());
    await boardGolden(tester, 'octo_set');
  });

  testWidgets('Connect', (tester) async {
    await openSheet(tester, const LidarrSheet(), lidarr: false);
    await boardGolden(tester, 'connect');
    await tester.tap(find.text('API key'));
    await settleBoard(tester);
    expect(find.text('User name'), findsNothing);
  });

  for (final sheet in const [
    ListenBrainzSheet(),
    LastFmSheet(),
    FanartSheet(),
    LidarrSheet(),
  ]) {
    testWidgets('${sheet.runtimeType} opens and closes', (tester) async {
      await openSheet(tester, sheet);
      await tester.tap(find.byTooltip('Close'));
      await settleBoard(tester);
      expect(find.byType(ServiceSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Privacy', (tester) async {
    final container = await open(tester, SettingsSection.privacy);
    expect(find.text('just now'), findsOneWidget);
    expect(find.text('3 min ago'), findsOneWidget);
    await boardGolden(tester, 'privacy');

    final cut = find.text('Cut everything but my server');
    await tester.scrollUntilVisible(cut, 300);
    await tester.pumpAndSettle();
    await tester.ensureVisible(cut);
    await tester.pumpAndSettle();
    await tester.tap(cut);
    await settleBoard(tester);
    await tester.tap(find.text('Cut it'));
    await settleBoard(tester);
    expect(container.read(onlyMyServerProvider), isTrue);
    expect(
      container.read(settingProvider(AppSetting.catalogDiscovery)),
      isFalse,
    );
    container
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.onlyMyServer, value: false);
    // What was on is on again.
    expect(
      container.read(settingProvider(AppSetting.catalogDiscovery)),
      isTrue,
    );
  });

  testWidgets('every address in the code is on the list', (tester) async {
    final contacts = OutsideContacts();
    final source = [
      for (final folder in ['lib/src/core', 'lib/src/data'])
        for (final file in Directory(folder).listSync(recursive: true))
          if (file is File && file.path.endsWith('.dart'))
            file.readAsStringSync(),
      File(
        'packages/optional_features/lib/src/catalog/deezer/deezer_api.dart',
      ).readAsStringSync(),
    ].join('\n');
    final bases = RegExp(
      "(?:[bB]aseUrl|[aA]piUrl|labsUrl) =\\s*'(https://[^']+)'",
    ).allMatches(source).map((match) => match.group(1)!).toSet();
    expect(bases.length, greaterThan(5));
    for (final base in bases) {
      expect(contacts.serviceOf(Uri.parse(base)), isNotNull, reason: base);
    }
  });

  testWidgets('About', (tester) async {
    await open(tester, SettingsSection.about);
    expect(find.text('1.2.6, build 318'), findsOneWidget);
    await boardGolden(tester, 'about');
  });

  testWidgets('Update', (tester) async {
    await openSheet(
      tester,
      const AppUpdateSheet(),
      more: [appUpdateProvider.overrideWith((_) => _Updates())],
    );
    expect(find.text('Rondo 1.3 is ready'), findsOneWidget);
    await boardGolden(tester, 'update');
  });

  testWidgets('Switcher', (tester) async {
    await openSheet(tester, const MusicSwitcher(router: null));
    expect(
      find.text('Navidrome, 192.168.1.22, answers in 8 ms'),
      findsOneWidget,
    );
    await boardGolden(tester, 'switcher');
  });

  testWidgets('playing only what is saved is one switch', (tester) async {
    final container = await open(tester, SettingsSection.connections);
    ServiceSheet.show(
      tester.element(find.byType(SettingsSectionPage)),
      const MusicSwitcher(router: null),
    );
    await settleBoard(tester);
    await tester.tap(find.text('Offline'));
    await settleBoard(tester);
    expect(container.read(manualOfflineProvider), isTrue);
    await tester.tap(find.text('Offline'));
    await settleBoard(tester);
    expect(container.read(manualOfflineProvider), isFalse);
  });

  for (final section in [null, ...SettingsSection.values]) {
    testWidgets('${section?.name ?? 'the overview'} at 200% text, light', (
      tester,
    ) async {
      await open(tester, section, textScale: 2, theme: ColorTheme.paperCobalt);
      expect(tester.takeException(), isNull);
    });
  }
}
