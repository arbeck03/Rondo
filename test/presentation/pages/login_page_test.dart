import 'dart:async';

import 'package:faker_dart/faker_dart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/quick_connect.dart';
import 'package:jplayer/src/data/backend/server_discovery_protocol.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_discovery_service.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/login_page.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

class MockAuthNotifier extends AsyncNotifier<bool?>
    with Mock
    implements AuthNotifier {}

class MockServerProbeService extends Mock implements ServerProbeService {}

class MockServerDiscoveryService extends Mock
    implements ServerDiscoveryService {}

class FakeUserCredentials extends Fake implements UserCredentials {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthNotifier mockAuthNotifier;
  late MockServerProbeService mockProbeService;
  late MockServerDiscoveryService mockDiscoveryService;

  final faker = Faker.instance;

  Widget getWidgetUT() => createTestApp(
    providerContainer: createProviderContainer(
      overrides: [
        authProvider.overrideWith(() => mockAuthNotifier),
        serverProbeServiceProvider.overrideWithValue(mockProbeService),
        serverDiscoveryServiceProvider.overrideWithValue(mockDiscoveryService),
      ],
    ),
    home: const LoginPage(),
  );

  ServerIdentity discoveryResult(
    String serverUrl, {
    ServerType serverType = ServerType.jellyfin,
    String serverName = 'Living Room',
    bool quickConnect = false,
  }) => ServerIdentity(
    serverUrl: serverUrl,
    serverType: serverType,
    serverId: 'server-id',
    name: serverName,
    version: '10.9.11',
    quickConnect: quickConnect,
  );

  void announcesServers(List<ServerAnnouncement> announcements) {
    when(
      () => mockDiscoveryService.discover(),
    ).thenAnswer((_) => Stream.fromIterable(announcements));
  }

  StreamController<ServerAnnouncement> announcesSlowly() {
    final controller = StreamController<ServerAnnouncement>();
    addTearDown(() => controller.close().ignore());
    when(
      () => mockDiscoveryService.discover(),
    ).thenAnswer((_) => controller.stream);
    return controller;
  }

  void findsServerAt(
    String url, {
    String name = 'Living Room',
    ServerType type = ServerType.jellyfin,
    bool quickConnect = false,
  }) {
    when(() => mockProbeService.discover(url)).thenAnswer(
      (_) async => discoveryResult(
        url,
        serverType: type,
        serverName: name,
        quickConnect: quickConnect,
      ),
    );
  }

  ServerAnnouncement announcement({
    required String address,
    ServerType serverType = ServerType.jellyfin,
  }) => ServerAnnouncement(
    id: address,
    address: address,
    serverType: serverType,
    name: 'Announced',
  );

  final addressField = find.byType(RondoTextField);
  final userField = find.widgetWithText(RondoTextField, 'User name');
  final signInButton = find.widgetWithText(PrimaryButton, 'Sign in');

  String serverUrlFieldText(WidgetTester widgetTester) => widgetTester
      .widget<EditableText>(find.byType(EditableText).first)
      .controller
      .text;

  Future<void> openAddress(WidgetTester widgetTester) async {
    await widgetTester.pumpWidget(getWidgetUT());
    await widgetTester.pump(Duration.zero);
    await widgetTester.tap(find.text('Connect my server'));
    await widgetTester.pump();
    await widgetTester.pump(Duration.zero);
  }

  Future<void> typeAddress(WidgetTester widgetTester, String url) async {
    await widgetTester.enterText(addressField, url);
    await widgetTester.pump();
    await widgetTester.testTextInput.receiveAction(TextInputAction.done);
    await widgetTester.pumpAndSettle();
  }

  /// Through the address step, whether or not something answers there.
  Future<void> openSignIn(WidgetTester widgetTester, String url) async {
    await openAddress(widgetTester);
    await typeAddress(widgetTester, url);
    final anyway = find.text('Go on anyway');
    if (anyway.evaluate().isNotEmpty) {
      await widgetTester.ensureVisible(anyway);
      await widgetTester.pumpAndSettle();
      await widgetTester.tap(anyway);
      await widgetTester.pumpAndSettle();
    }
  }

  Future<void> tapSignIn(WidgetTester widgetTester) async {
    await widgetTester.ensureVisible(signInButton);
    await widgetTester.pumpAndSettle();
    await widgetTester.tap(signInButton);
    await widgetTester.pumpAndSettle();
  }

  UserCredentials sentCredentials() =>
      verify(
            () => mockAuthNotifier.login(
              captureAny(),
              serverType: any(named: 'serverType'),
            ),
          ).captured.single
          as UserCredentials;

  setUpAll(() async {
    await loadDesignFonts();
    registerFallbackValue(FakeUserCredentials());
  });

  setUp(() {
    mockAuthNotifier = MockAuthNotifier();
    mockProbeService = MockServerProbeService();
    mockDiscoveryService = MockServerDiscoveryService();
    announcesServers(const []);
    when(mockAuthNotifier.build).thenAnswer((_) async => true);
    when(
      () => mockAuthNotifier.login(any(), serverType: any(named: 'serverType')),
    ).thenAnswer((_) async => null);
    when(() => mockProbeService.discover(any())).thenAnswer((_) async => null);
  });

  group('LoginPage', () {
    testWidgets('- goes from the welcome to the address and back', (
      widgetTester,
    ) async {
      await openAddress(widgetTester);
      expect(find.text('Where does your music live?'), findsOneWidget);
      expect(find.bySemanticsLabel('Step 1 of 4'), findsOneWidget);
      await widgetTester.tap(find.byTooltip('Back'));
      await widgetTester.pumpAndSettle();
      expect(find.text('Connect my server'), findsOneWidget);
    });

    testWidgets('- can log in with user credentials', (widgetTester) async {
      final credentials = UserCredentials(
        username: faker.internet.email(),
        pw: faker.hacker.noun(),
        serverUrl: faker.internet.url(),
      );
      await openSignIn(widgetTester, credentials.serverUrl);
      await widgetTester.enterText(userField, credentials.username);
      await widgetTester.enterText(
        find.widgetWithText(RondoTextField, 'Password'),
        credentials.pw,
      );
      await tapSignIn(widgetTester);
      expect(sentCredentials(), credentials);
    });

    testWidgets('- names the server that answered', (widgetTester) async {
      findsServerAt('http://emby.local:8096', type: ServerType.emby);
      await openSignIn(widgetTester, 'http://emby.local:8096');
      verify(
        () => mockProbeService.discover('http://emby.local:8096'),
      ).called(1);
      expect(find.text('Living Room at emby.local'), findsOneWidget);
      // Octo doesn't run next to it.
      expect(find.bySemanticsLabel('Step 2 of 3'), findsOneWidget);
    });

    testWidgets('- finds a server entered without a scheme', (
      widgetTester,
    ) async {
      when(() => mockProbeService.discover('jelly.example.com')).thenAnswer(
        (_) async => discoveryResult('https://jelly.example.com'),
      );
      await openSignIn(widgetTester, 'jelly.example.com');
      await widgetTester.enterText(userField, 'alex');
      await tapSignIn(widgetTester);
      expect(sentCredentials().serverUrl, 'https://jelly.example.com');
    });

    testWidgets('- says when nothing answers, and can go on anyway', (
      widgetTester,
    ) async {
      await openAddress(widgetTester);
      await typeAddress(widgetTester, 'jelly.local:8096');
      expect(find.text('Nothing answered at this address.'), findsOneWidget);
      expect(find.text('Still nothing?'), findsOneWidget);
      await widgetTester.ensureVisible(find.text('Go on anyway'));
      await widgetTester.pumpAndSettle();
      await widgetTester.tap(find.text('Go on anyway'));
      await widgetTester.pumpAndSettle();
      await widgetTester.enterText(userField, 'alex');
      await tapSignIn(widgetTester);
      expect(sentCredentials().serverUrl, 'http://jelly.local:8096');
    });

    for (final address in ['', '192.168.1', 'my server', 'http://']) {
      testWidgets('- "$address" is no whole address', (widgetTester) async {
        await openAddress(widgetTester);
        await typeAddress(widgetTester, address);
        expect(
          find.textContaining('That address is incomplete.'),
          findsOneWidget,
        );
        expect(find.text('Go on anyway'), findsNothing);
        verifyNever(() => mockProbeService.discover(any()));
        // Typing takes the complaint away.
        await widgetTester.enterText(addressField, 'nas:4533');
        await widgetTester.pumpAndSettle();
        expect(
          find.textContaining('That address is incomplete.'),
          findsNothing,
        );
      });
    }

    testWidgets('- shows that it is looking until the search ends', (
      widgetTester,
    ) async {
      final discovery = announcesSlowly();
      findsServerAt('http://192.168.1.10:8096');
      await openAddress(widgetTester);
      expect(find.text('Still looking'), findsOneWidget);

      discovery.add(announcement(address: 'http://192.168.1.10:8096'));
      await widgetTester.pump();
      await widgetTester.pump(const Duration(milliseconds: 50));
      expect(find.text('Living Room'), findsOneWidget);
      expect(find.text('Still looking'), findsOneWidget);

      await discovery.close();
      await widgetTester.pump(const Duration(milliseconds: 100));
      expect(find.text('Still looking'), findsNothing);
    });

    testWidgets('- a server found later leaves what was typed alone', (
      widgetTester,
    ) async {
      final discovery = announcesSlowly();
      findsServerAt('http://192.168.1.10:8096');
      await openAddress(widgetTester);
      await widgetTester.enterText(addressField, 'my.server');
      discovery.add(announcement(address: 'http://192.168.1.10:8096'));
      await widgetTester.pump();
      await widgetTester.pump(const Duration(milliseconds: 50));
      expect(find.text('Living Room'), findsOneWidget);
      expect(serverUrlFieldText(widgetTester), 'my.server');
      await discovery.close();
      await widgetTester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('- lists every server found, each with its own button', (
      widgetTester,
    ) async {
      announcesServers([
        announcement(address: 'http://192.168.1.10:8096'),
        announcement(address: 'http://192.168.1.11:8096'),
      ]);
      findsServerAt('http://192.168.1.10:8096');
      when(
        () => mockProbeService.discover('http://192.168.1.11:8096'),
      ).thenAnswer(
        (_) async => discoveryResult(
          'http://192.168.1.11:8096/emby',
          serverType: ServerType.emby,
          serverName: 'Basement',
        ),
      );
      await openAddress(widgetTester);
      await widgetTester.pumpAndSettle();
      expect(find.text('Living Room'), findsOneWidget);
      expect(find.text('192.168.1.10:8096'), findsOneWidget);
      expect(find.text('Basement'), findsOneWidget);

      await widgetTester.tap(find.text('Use').last);
      await widgetTester.pumpAndSettle();
      await widgetTester.enterText(userField, 'alex');
      await tapSignIn(widgetTester);
      final credentials =
          verify(
                () => mockAuthNotifier.login(
                  captureAny(),
                  serverType: ServerType.emby,
                ),
              ).captured.single
              as UserCredentials;
      expect(credentials.serverUrl, 'http://192.168.1.11:8096/emby');
    });

    testWidgets('- going back from the sign in keeps the address to change', (
      widgetTester,
    ) async {
      findsServerAt('http://jelly.local');
      await openSignIn(widgetTester, 'http://jelly.local');
      await widgetTester.tap(find.byTooltip('Back'));
      await widgetTester.pumpAndSettle();
      expect(serverUrlFieldText(widgetTester), 'http://jelly.local');
    });

    testWidgets('- says when the name and password are refused', (
      widgetTester,
    ) async {
      when(
        () => mockAuthNotifier.login(
          any(),
          serverType: any(named: 'serverType'),
        ),
      ).thenAnswer((_) async => AuthNotifier.invalidCredentialsError);
      await openSignIn(widgetTester, 'http://jelly.local');
      await widgetTester.enterText(userField, 'alex');
      await tapSignIn(widgetTester);
      expect(
        find.text('Your server didn’t accept that name and password.'),
        findsOneWidget,
      );
      expect(find.textContaining('Forgotten it?'), findsOneWidget);
    });

    testWidgets('- requires a user name, then shows the next error', (
      widgetTester,
    ) async {
      when(
        () => mockAuthNotifier.login(
          any(),
          serverType: any(named: 'serverType'),
        ),
      ).thenAnswer((_) async => AuthNotifier.serverUnreachableError);
      await openSignIn(widgetTester, 'http://jelly.local');
      await tapSignIn(widgetTester);
      expect(find.text('Type your user name.'), findsOneWidget);
      verifyNever(
        () => mockAuthNotifier.login(
          any(),
          serverType: any(named: 'serverType'),
        ),
      );

      await widgetTester.enterText(userField, 'alex');
      await tapSignIn(widgetTester);
      expect(find.text('Type your user name.'), findsNothing);
      expect(find.text(AuthNotifier.serverUnreachableError), findsOneWidget);
    });

    testWidgets('- the eye shows the password', (widgetTester) async {
      await openSignIn(widgetTester, 'http://jelly.local');
      bool hidden() => widgetTester
          .widget<EditableText>(find.byType(EditableText).last)
          .obscureText;
      expect(hidden(), isTrue);
      await widgetTester.tap(find.byTooltip('Show password'));
      await widgetTester.pump();
      expect(hidden(), isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });

    testWidgets('- connects to the demo of Navidrome', (widgetTester) async {
      await widgetTester.pumpWidget(getWidgetUT());
      await widgetTester.pump(Duration.zero);
      await widgetTester.tap(find.text('I don’t have a server yet'));
      await widgetTester.pumpAndSettle();
      await widgetTester.ensureVisible(find.text('Try the demo'));
      await widgetTester.pumpAndSettle();
      await widgetTester.tap(find.text('Try the demo'));
      await widgetTester.pumpAndSettle();
      expect(sentCredentials().serverUrl, 'https://demo.navidrome.org');
    });

    testWidgets('- offers the code sign in only where it works', (
      widgetTester,
    ) async {
      findsServerAt('http://jelly.local');
      await openSignIn(widgetTester, 'http://jelly.local');
      expect(find.text('Quick Connect'), findsNothing);
      findsServerAt('http://jelly.local', quickConnect: true);
      await widgetTester.tap(find.byTooltip('Back'));
      await widgetTester.pumpAndSettle();
      await typeAddress(widgetTester, 'http://jelly.local');
      expect(find.text('Quick Connect'), findsOneWidget);
    });

    testWidgets(
      '- shows the code and cancels the request when dismissed',
      (widgetTester) async {
        findsServerAt('http://jelly.local', quickConnect: true);
        when(
          () => mockAuthNotifier.beginQuickConnect(
            any(),
            serverType: any(named: 'serverType'),
          ),
        ).thenAnswer(
          (_) async =>
              const QuickConnectRequest(code: '123456', secret: 'secret-1'),
        );
        final pending = Completer<String?>();
        addTearDown(() {
          if (!pending.isCompleted) pending.complete(null);
        });
        when(mockAuthNotifier.awaitQuickConnect).thenAnswer(
          (_) => pending.future,
        );

        await openSignIn(widgetTester, 'http://jelly.local');

        final codeButton = find.text('Quick Connect');
        await widgetTester.ensureVisible(codeButton);
        await widgetTester.pump();
        await widgetTester.tap(codeButton);
        await widgetTester.pump();
        await widgetTester.pump(const Duration(milliseconds: 300));

        expect(find.text('123456'), findsOneWidget);
        verify(
          () => mockAuthNotifier.beginQuickConnect(
            'http://jelly.local',
            serverType: ServerType.jellyfin,
          ),
        ).called(1);

        await widgetTester.tap(find.widgetWithText(SecondaryButton, 'Cancel'));
        await widgetTester.pump();
        await widgetTester.pump(const Duration(milliseconds: 300));

        verify(mockAuthNotifier.cancelQuickConnect).called(1);
        expect(find.text('123456'), findsNothing);
      },
    );
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('sign in at $width px matches the design', (
      widgetTester,
    ) async {
      stubScreenPlugins();
      useWindow(widgetTester, width, 844);
      await widgetTester.pumpWidget(getWidgetUT());
      await widgetTester.pump(const Duration(seconds: 1));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/login_${width.toInt()}.png'),
      );
    });
  }
}
