import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_discovery_service.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/navigation/auth_gate.dart';
import 'package:jplayer/src/presentation/desktop/pages/library_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/sign_in_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _MockAuth extends AsyncNotifier<bool?> with Mock implements AuthNotifier {
  @override
  Future<bool?> build() async => false;
}

class _MockProbe extends Mock implements ServerProbeService {}

class _MockDiscovery extends Mock implements ServerDiscoveryService {}

class _Libraries extends LibrariesNotifier {
  _Libraries(this.items);

  final List<LibraryItem> items;

  @override
  Future<List<LibraryItem>> build() async => items;
}

class _Library extends CurrentLibraryNotifier {
  LibraryItem? chosen;

  @override
  Future<LibraryItem?> build() async => null;

  @override
  Future<void> setLibrary(LibraryItem lib) async {
    chosen = lib;
    state = AsyncData(lib);
  }
}

class _FakeCredentials extends Fake implements UserCredentials {}

LibraryItem _lib(String id, String name) =>
    LibraryItem(id: id, name: name, kind: ItemKind.library);

void main() {
  setUpAll(() => registerFallbackValue(_FakeCredentials()));

  group('the auth gate', () {
    test('keeps each state on its own page', () {
      expect(AuthGate.unknown.redirect('/home', start: '/home'), '/');
      expect(AuthGate.signedOut.redirect('/home', start: '/home'), '/login');
      expect(AuthGate.signedOut.redirect('/login', start: '/home'), isNull);
      expect(AuthGate.noLibrary.redirect('/home', start: '/home'), '/library');
      expect(AuthGate.ready.redirect('/login', start: '/home'), '/home');
      expect(AuthGate.ready.redirect('/library', start: '/home'), '/home');
      expect(AuthGate.ready.redirect('/browse/albums', start: '/home'), isNull);
    });
  });

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget page,
    List<Override> overrides,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(overrides: overrides);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Material(child: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  group('Sign in', () {
    late _MockAuth auth;
    late _MockProbe probe;
    late _MockDiscovery discovery;

    setUp(() {
      auth = _MockAuth();
      probe = _MockProbe();
      discovery = _MockDiscovery();
      when(discovery.discover).thenAnswer((_) => const Stream.empty());
    });

    List<Override> overrides() => [
      authProvider.overrideWith(() => auth),
      serverProbeServiceProvider.overrideWithValue(probe),
      serverDiscoveryServiceProvider.overrideWithValue(discovery),
      lastServerUrlProvider.overrideWith((_) async => null),
    ];

    Finder field(String label) => find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is DeskTextField && w.label == label,
      ),
      matching: find.byType(TextField),
    );

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks for the address, then for the name', (tester) async {
      when(() => probe.discover(any())).thenAnswer((_) async => null);
      await pump(tester, const DeskSignInPage(), overrides());
      await next(tester);
      expect(find.text('Type your server’s address'), findsOneWidget);
      verifyNever(() => probe.discover(any()));

      await tester.enterText(field('Its address'), 'music.example.com');
      await next(tester);
      await tester.tap(find.widgetWithText(PillButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Type your name'), findsOneWidget);
      verifyNever(
        () => auth.login(any(), serverType: any(named: 'serverType')),
      );
    });

    testWidgets('refuses words, and puts the cursor where it goes on', (
      tester,
    ) async {
      when(() => probe.discover(any())).thenAnswer((_) async => null);
      await pump(tester, const DeskSignInPage(), overrides());
      await tester.enterText(field('Its address'), 'not a server');
      await next(tester);
      expect(find.text('Where is your music?'), findsOneWidget);

      await tester.enterText(field('Its address'), 'music.example.com');
      // Something else has the focus when the step changes.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final name = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(DeskTextField).first,
          matching: find.byType(EditableText),
        ),
      );
      expect(name.focusNode.hasFocus, isTrue);
    });

    testWidgets('goes back to an address nothing answers at', (tester) async {
      when(() => probe.discover(any())).thenAnswer((_) async => null);
      when(
        () => auth.login(any(), serverType: any(named: 'serverType')),
      ).thenAnswer((_) async => AuthNotifier.serverUnreachableError);
      await pump(tester, const DeskSignInPage(), overrides());
      await tester.enterText(field('Its address'), 'music.example.com');
      await next(tester);
      await tester.enterText(field('Name'), 'anna');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('Where is your music?'), findsOneWidget);
      expect(find.text(AuthNotifier.serverUnreachableError), findsOneWidget);
      expect(find.text('music.example.com'), findsOneWidget);
    });

    testWidgets('shows the server error under the form', (tester) async {
      when(() => probe.discover(any())).thenAnswer((_) async => null);
      when(
        () => auth.login(any(), serverType: any(named: 'serverType')),
      ).thenAnswer((_) async => 'Wrong login or password');
      await pump(tester, const DeskSignInPage(), overrides());

      await tester.enterText(field('Its address'), 'music.example.com');
      await next(tester);
      await tester.enterText(field('Name'), 'anna');
      await tester.enterText(field('Password'), 'secret');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      final credentials =
          verify(
                () => auth.login(
                  captureAny(),
                  serverType: any(named: 'serverType'),
                ),
              ).captured.single
              as UserCredentials;
      expect(credentials.username, 'anna');
      expect(credentials.pw, 'secret');
      expect(find.text('Wrong login or password'), findsOneWidget);
    });

    testWidgets('stops waiting when saving the login fails', (tester) async {
      when(() => probe.discover(any())).thenAnswer((_) async => null);
      when(
        () => auth.login(any(), serverType: any(named: 'serverType')),
      ).thenThrow(PlatformException(code: 'keychain', message: 'refused'));
      await pump(tester, const DeskSignInPage(), overrides());

      await tester.enterText(field('Its address'), 'music.example.com');
      await next(tester);
      await tester.enterText(field('Name'), 'anna');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.textContaining('refused'), findsOneWidget);
      expect(find.widgetWithText(PillButton, 'Sign in'), findsOneWidget);
    });
  });

  group('Select library', () {
    testWidgets('opens the library chosen with Start listening', (
      tester,
    ) async {
      final library = _Library();
      await pump(tester, const DeskLibraryPage(), [
        librariesProvider.overrideWith(
          () => _Libraries([_lib('a', 'Music'), _lib('b', 'Vinyl rips')]),
        ),
        currentLibraryProvider.overrideWith(() => library),
      ]);

      expect(find.text('Music'), findsOneWidget);
      await tester.tap(find.text('Vinyl rips'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start listening'));
      await tester.pumpAndSettle();

      expect(library.chosen?.id, 'b');
    });

    testWidgets('opens the only library without asking', (tester) async {
      final library = _Library();
      await pump(tester, const DeskLibraryPage(), [
        librariesProvider.overrideWith(() => _Libraries([_lib('a', 'Music')])),
        currentLibraryProvider.overrideWith(() => library),
      ]);

      expect(library.chosen?.id, 'a');
    });
  });
}
