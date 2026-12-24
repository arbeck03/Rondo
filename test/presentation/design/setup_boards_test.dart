import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/data/backend/server_discovery_protocol.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_discovery_service.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/domain/models/models.dart' hide LibraryPage;
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/libraries_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/pages/library_page.dart';
import 'package:jplayer/src/presentation/pages/login_page.dart';
import 'package:jplayer/src/presentation/pages/setup/no_server_page.dart';
import 'package:jplayer/src/presentation/pages/setup/setup_parts.dart';
import 'package:jplayer/src/presentation/widgets/certificate_trust_dialog.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:mocktail/mocktail.dart';

import 'board_library.dart';
import 'design_harness.dart';

class _Auth extends AsyncNotifier<bool?> with Mock implements AuthNotifier {
  @override
  Future<bool?> build() async => false;

  @override
  Future<String?> login(
    UserCredentials credentials, {
    ServerType? serverType,
  }) async => AuthNotifier.invalidCredentialsError;
}

class _Probe extends Mock implements ServerProbeService {
  @override
  Future<ServerIdentity?> discover(String url) async =>
      url.contains('192.168.1.22')
      ? const ServerIdentity(
          serverUrl: 'http://192.168.1.22:4533',
          serverType: ServerType.subsonic,
          name: 'Navidrome',
          productName: 'Navidrome',
        )
      : null;
}

class _Discovery extends Mock implements ServerDiscoveryService {
  final answers = StreamController<ServerAnnouncement>();

  @override
  Stream<ServerAnnouncement> discover({
    Duration? timeout,
    Duration? retryInterval,
  }) => answers.stream;
}

class _Libraries extends AutoDisposeAsyncNotifier<List<LibraryItem>>
    implements LibrariesNotifier {
  @override
  Future<List<LibraryItem>> build() async => [
    for (final name in ['All music', 'Music', 'Live sets', 'Soundtracks'])
      LibraryItem(
        id: name,
        name: name,
        kind: ItemKind.library,
        collectionType: 'music',
      ),
  ];
}

class _Octo extends Mock implements OctoClient {
  _Octo(this.error);

  final OctoError? error;

  @override
  Future<void> validate() async {
    if (error case final error?) throw OctoException(error);
  }
}

/// `Welcome` to `NoServer` next to their boards in `design/v2`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> pumpLogin(WidgetTester tester, {double textScale = 1}) async {
    final discovery = _Discovery();
    addTearDown(discovery.answers.close);
    await pumpBoard(
      tester,
      const LoginPage(),
      textScale: textScale,
      overrides: [
        authProvider.overrideWith(_Auth.new),
        serverProbeServiceProvider.overrideWithValue(_Probe()),
        serverDiscoveryServiceProvider.overrideWithValue(discovery),
        lastServerUrlProvider.overrideWith((_) => null),
      ],
    );
    discovery.answers.add(
      const ServerAnnouncement(
        id: 'one',
        address: 'http://192.168.1.22:4533',
        serverType: ServerType.subsonic,
        name: 'Navidrome',
      ),
    );
  }

  testWidgets('Welcome, Address, SignIn, SignInError', (tester) async {
    await pumpLogin(tester);
    await boardGolden(tester, 'welcome');
    await tester.tap(find.text('Connect my server'));
    await settleBoard(tester);
    expect(find.text('192.168.1.22:4533'), findsOneWidget);
    await boardGolden(tester, 'address');
    await tester.tap(find.text('Use'));
    await settleBoard(tester);
    await tester.enterText(find.byType(EditableText).first, 'anna');
    FocusManager.instance.primaryFocus?.unfocus();
    await settleBoard(tester);
    await boardGolden(tester, 'sign_in');
    await tester.tap(find.text('Sign in'));
    await settleBoard(tester);
    await boardGolden(tester, 'sign_in_error');
  });

  testWidgets('AddressError', (tester) async {
    await pumpLogin(tester);
    await tester.tap(find.text('Connect my server'));
    await settleBoard(tester);
    await tester.enterText(find.byType(EditableText), '192.168.1');
    await tester.tap(find.text('Continue'));
    await settleBoard(tester);
    await boardGolden(tester, 'address_error');
  });

  testWidgets('Welcome and Address at 200% text', (tester) async {
    await pumpLogin(tester, textScale: 2);
    await boardGolden(tester, 'welcome_200');
    await tester.ensureVisible(find.text('Connect my server'));
    await tester.tap(find.text('Connect my server'));
    await settleBoard(tester);
    await boardGolden(tester, 'address_200');
  });

  testWidgets('NoServer', (tester) async {
    await pumpBoard(tester, NoServerPage(onDemo: () async => null));
    await boardGolden(tester, 'no_server');
  });

  testWidgets('Certificate', (tester) async {
    await pumpBoard(
      tester,
      Scaffold(
        body: CertificateTrustDialog(
          certificate: ServerCertificate(
            host: 'music.home.lan',
            port: 443,
            fingerprint: '9f2a610cb4' * 6 + '9f2a',
            subject: '/CN=music.home.lan',
            issuer: '/CN=music.home.lan',
            validFrom: DateTime(2024),
            validTo: DateTime(2097, 3, 12),
          ),
        ),
      ),
    );
    await boardGolden(tester, 'certificate');
  });

  Future<ProviderContainer> pumpAfterSignIn(
    WidgetTester tester,
    OctoError? Function() answer, {
    ServerType type = ServerType.subsonic,
  }) => pumpBoard(
    tester,
    const LibraryPage(),
    overrides: [
      authProvider.overrideWith(_Auth.new),
      setupUnderWayProvider.overrideWith((_) => true),
      librariesProvider.overrideWith(_Libraries.new),
      currentServerTypeProvider.overrideWith((_) => type),
      currentUserProvider.overrideWith(
        (_) => const User(userId: 'anna', token: 'token:salt'),
      ),
      octoClientFactoryProvider.overrideWithValue(
        (url, credentials) => _Octo(answer()),
      ),
    ],
  );

  testWidgets('Octo, OctoError, then skipping forgets the address', (
    tester,
  ) async {
    OctoError? answer = OctoError.unavailable;
    final container = await pumpAfterSignIn(tester, () => answer);
    await boardGolden(tester, 'octo');
    await tester.enterText(
      find.byType(EditableText),
      'https://octo.example.com',
    );
    await tester.tap(find.text('Test and connect'));
    await settleBoard(tester);
    await boardGolden(tester, 'octo_error');

    answer = null;
    await tester.tap(find.text('Skip for now'));
    await settleBoard(tester);
    expect(find.text('What should Rondo show?'), findsOneWidget);
    expect(container.read(octoProvider).enabled, isFalse);
    expect(container.read(octoProvider).url, isEmpty);
    final prefs = await container.read(sharedPreferencesProvider.future);
    expect(prefs.getKeys().where((key) => key.startsWith('octo')), isEmpty);
    await boardGolden(tester, 'pick_lib');
  });

  testWidgets('OctoPassword', (tester) async {
    await pumpAfterSignIn(tester, () => OctoError.auth);
    await tester.enterText(
      find.byType(EditableText),
      'https://octo.example.com',
    );
    await tester.tap(find.text('Test and connect'));
    await settleBoard(tester);
    await boardGolden(tester, 'octo_password');
  });

  testWidgets('Octo answered', (tester) async {
    await pumpAfterSignIn(tester, () => null);
    await tester.enterText(
      find.byType(EditableText),
      'https://octo.example.com',
    );
    await tester.tap(find.text('Test and connect'));
    await settleBoard(tester);
    expect(find.text('Octo answered'), findsOneWidget);
    await boardGolden(tester, 'octo_answered');
    await tester.tap(find.text('Continue'));
    await settleBoard(tester);
    expect(find.text('What should Rondo show?'), findsOneWidget);
  });

  testWidgets('a server without Octo has three steps', (tester) async {
    await pumpAfterSignIn(tester, () => null, type: ServerType.jellyfin);
    expect(find.text('Do you use Octo?'), findsNothing);
    expect(find.bySemanticsLabel('Step 3 of 3'), findsOneWidget);
  });
}
