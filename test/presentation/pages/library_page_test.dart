import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/models/models.dart' hide LibraryPage;
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/libraries_provider.dart';
import 'package:jplayer/src/presentation/pages/library_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

class MockLibrariesNotifier extends AutoDisposeAsyncNotifier<List<LibraryItem>>
    with Mock
    implements LibrariesNotifier {}

class MockAuthNotifier extends AsyncNotifier<bool?>
    with Mock
    implements AuthNotifier {}

class MockCurrentLibraryNotifier extends AutoDisposeAsyncNotifier<LibraryItem?>
    with Mock
    implements CurrentLibraryNotifier {}

class FakeLibraryItem extends Fake implements LibraryItem {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LibrariesNotifier mockLibrariesNotifier;
  late AuthNotifier mockAuthNotifier;
  late CurrentLibraryNotifier mockCurrentLibraryNotifier;

  LibraryItem buildLibrary({required String id, required String name}) =>
      LibraryItem(
        id: id,
        name: name,
        path: 'http://server/$id',
        kind: ItemKind.library,
        collectionType: 'music',
      );

  final mockLibraries = [
    buildLibrary(id: 'music', name: 'Music'),
    buildLibrary(id: 'vinyl', name: 'Vinyl rips'),
  ];

  const accounts = [
    ServerAccount(
      serverId: 'home',
      serverType: ServerType.subsonic,
      url: 'http://home.local',
      userId: 'one',
      token: 'one',
    ),
    ServerAccount(
      serverId: 'remote',
      serverType: ServerType.subsonic,
      url: 'http://remote.local',
      userId: 'two',
      token: 'two',
    ),
  ];

  List<Override> overrides() => [
    librariesProvider.overrideWith(() => mockLibrariesNotifier),
    authProvider.overrideWith(() => mockAuthNotifier),
    currentLibraryProvider.overrideWith(() => mockCurrentLibraryNotifier),
    libraryCoverProvider.overrideWith((_, _) => null),
  ];

  Widget getWidgetUT({List<Override> extra = const []}) => createTestApp(
    providerContainer: createProviderContainer(
      overrides: [...overrides(), ...extra],
    ),
    home: const LibraryPage(),
  );

  Widget getRoutedWidgetUT() => UncontrolledProviderScope(
    container: createProviderContainer(overrides: overrides()),
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        DefaultWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        S.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      theme: Themes.of(ColorTheme.blackIce),
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const LibraryPage(),
          ),
          GoRoute(
            path: Routes.home.path,
            name: Routes.home.name,
            builder: (context, state) =>
                const Scaffold(body: Text('home page')),
          ),
          GoRoute(
            path: Routes.browse.path,
            name: Routes.browse.name,
            builder: (context, state) =>
                const Scaffold(body: Text('browse page')),
          ),
        ],
      ),
    ),
  );

  setUpAll(() async {
    await loadDesignFonts();
    deviceId = 'device-id';
    appInfo = PackageInfo(
      appName: 'JellyBox',
      packageName: 'app.jellybox',
      version: '0.0.0',
      buildNumber: '0',
    );
    registerFallbackValue(FakeLibraryItem());
  });

  setUp(() {
    mockLibrariesNotifier = MockLibrariesNotifier();
    mockAuthNotifier = MockAuthNotifier();
    mockCurrentLibraryNotifier = MockCurrentLibraryNotifier();
    when(mockLibrariesNotifier.build).thenAnswer((_) async => mockLibraries);
    when(mockAuthNotifier.build).thenAnswer((_) async => true);
    when(() => mockAuthNotifier.logout()).thenAnswer((_) async {});
    when(mockCurrentLibraryNotifier.build).thenAnswer((_) async => null);
    when(
      () => mockCurrentLibraryNotifier.setLibrary(any()),
    ).thenAnswer((_) async {});
  });

  group('LibraryPage', () {
    testWidgets(
      '- displays list of libraries',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        final libraryFinder = find.byType(LibraryView);
        expect(libraryFinder, findsNWidgets(mockLibraries.length));
        for (final library in mockLibraries) {
          expect(
            find.descendant(
              of: libraryFinder,
              matching: find.text(library.name),
            ),
            findsOneWidget,
          );
        }
      },
    );

    testWidgets(
      '- has a logout button',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        final buttonFinder = find.text('Log out');
        expect(buttonFinder, findsOneWidget);
        await widgetTester.tap(buttonFinder);
        await widgetTester.pumpAndSettle();
        verify(mockAuthNotifier.logout).called(1);
      },
    );

    testWidgets(
      '- auto selects the library when there is only one',
      (widgetTester) async {
        final onlyLibrary = buildLibrary(id: 'only', name: 'Only library');
        when(mockLibrariesNotifier.build).thenAnswer(
          (_) async => [
            onlyLibrary,
          ],
        );

        await widgetTester.pumpWidget(getRoutedWidgetUT());
        await widgetTester.pumpAndSettle();

        verify(
          () => mockCurrentLibraryNotifier.setLibrary(onlyLibrary),
        ).called(1);
        expect(find.byType(LibraryView), findsNothing);
        expect(find.text('What should Rondo show?'), findsNothing);
        expect(find.text('home page'), findsOneWidget);
        expect(find.text('browse page'), findsNothing);
      },
    );

    testWidgets(
      '- opens the home page after the user picks a library',
      (widgetTester) async {
        await widgetTester.pumpWidget(getRoutedWidgetUT());
        await widgetTester.pumpAndSettle();

        await widgetTester.tap(find.text(mockLibraries.last.name));
        await widgetTester.pumpAndSettle();
        // Picking isn't opening yet.
        verifyNever(() => mockCurrentLibraryNotifier.setLibrary(any()));
        await widgetTester.tap(find.text('Open my library'));
        await widgetTester.pumpAndSettle();

        verify(
          () => mockCurrentLibraryNotifier.setLibrary(mockLibraries.last),
        ).called(1);
        expect(find.text('home page'), findsOneWidget);
        expect(find.text('browse page'), findsNothing);
      },
    );

    testWidgets(
      '- keeps the picker when there is more than one library',
      (widgetTester) async {
        await widgetTester.pumpWidget(getRoutedWidgetUT());
        await widgetTester.pumpAndSettle();

        verifyNever(() => mockCurrentLibraryNotifier.setLibrary(any()));
        expect(find.text('What should Rondo show?'), findsOneWidget);
        expect(find.text('home page'), findsNothing);
        expect(find.text('browse page'), findsNothing);
      },
    );

    testWidgets(
      '- shows a message when there are no libraries',
      (widgetTester) async {
        when(mockLibrariesNotifier.build).thenAnswer((_) async => []);

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);

        expect(find.text('No libraries found :('), findsOneWidget);
        expect(find.byType(LibraryView), findsNothing);
        expect(find.text('Log out'), findsOneWidget);
      },
    );

    for (final width in [360.0, 390.0]) {
      testWidgets('select library at $width px matches the design', (
        widgetTester,
      ) async {
        stubScreenPlugins();
        useWindow(widgetTester, width, 844);
        await precacheDesignAssets(widgetTester, const [
          Images.librarySample,
        ]);
        await widgetTester.pumpWidget(
          getWidgetUT(
            extra: [accountsProvider.overrideWith((ref) => accounts)],
          ),
        );
        await widgetTester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await widgetTester.pump(const Duration(seconds: 1));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/library_${width.toInt()}.png'),
        );
      });
    }
  });
}
