import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/domain/providers/libraries_provider.dart';
import 'package:jplayer/src/domain/providers/search_items_providers.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/browse_page.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

class MockItemListNotifier
    extends AutoDisposeFamilyAsyncNotifier<PagedItems, ItemList>
    with Mock
    implements ItemListNotifier {}

class MockCurrentLibraryNotifier extends AutoDisposeAsyncNotifier<LibraryItem?>
    with Mock
    implements CurrentLibraryNotifier {}

class MockLibrariesNotifier extends AutoDisposeAsyncNotifier<List<LibraryItem>>
    with Mock
    implements LibrariesNotifier {}

class MockSearchNotifier
    extends AutoDisposeFamilyAsyncNotifier<ItemsPage, ItemList>
    with Mock
    implements SearchItemsNotifier {}

class MockUser extends Mock implements User {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final albums = PagedItems.of([
    for (var i = 0; i < 6; i++)
      LibraryItem(id: 'album-$i', name: 'Album $i', kind: ItemKind.album),
  ]);
  final library = LibraryItem(
    id: 'lib',
    name: 'Music Library',
    kind: ItemKind.library,
    collectionType: 'music',
  );

  late CurrentLibraryNotifier currentLibrary;
  late LibrariesNotifier libraries;
  late User user;

  setUp(() {
    currentLibrary = MockCurrentLibraryNotifier();
    libraries = MockLibrariesNotifier();
    user = MockUser();
    when(() => user.userId).thenReturn('user');
    when(currentLibrary.build).thenAnswer((_) async => library);
    when(libraries.build).thenAnswer((_) async => [library]);
  });

  late ValueNotifier<double> covered;
  var tabBar = 0.0;

  Widget app() {
    covered = ValueNotifier(0);
    tabBar = 0;
    final itemList = MockItemListNotifier();
    when(() => itemList.loadMore()).thenAnswer((_) async {});
    for (final list in ItemList.values) {
      when(() => itemList.build(list)).thenAnswer((_) async => albums);
    }
    final search = MockSearchNotifier();
    for (final list in ItemList.values) {
      when(() => search.build(list)).thenAnswer(
        (_) async => ItemsPage(
          items: [
            for (var i = 0; i < 5; i++)
              LibraryItem(
                id: '$list-$i',
                name: 'Result $i',
                kind: list == ItemList.songs
                    ? ItemKind.song
                    : list == ItemList.artists
                    ? ItemKind.artist
                    : ItemKind.album,
                albumArtist: 'Artist',
              ),
          ],
        ),
      );
    }
    return createTestApp(
      providerContainer: createProviderContainer(
        overrides: [
          itemListProvider.overrideWith(() => itemList),
          searchItemsProvider.overrideWith(() => search),
          currentLibraryProvider.overrideWith(() => currentLibrary),
          librariesProvider.overrideWith(() => libraries),
          currentUserProvider.overrideWith((_) => user),
          serverCapabilitiesProvider.overrideWithValue(
            const MediaServerCapabilities(),
          ),
          // Show the A-Z ruler, as on a library sorted by name.
          letterIndexAvailableProvider.overrideWith((_, _) => true),
        ],
      ),
      // The shell as MainPage builds it: it does not resize for the
      // keyboard, and tells the page how much of the keyboard covers it.
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: KeyboardOverlap(
                coveredBelow: covered,
                child: const BrowsePage(),
              ),
            ),
            SizeReporter(
              onHeight: (h) => covered.value = h + tabBar,
              child: Container(height: 64, color: Colors.grey),
            ),
          ],
        ),
        bottomNavigationBar: SizeReporter(
          onHeight: (h) => tabBar = h,
          child: RondoTabBar(
            tabs: const [
              RondoTab(icon: RondoIcons.home, label: 'Home'),
              RondoTab(icon: RondoIcons.disc, label: 'Browse'),
            ],
            selected: 1,
            onSelected: (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('search opens as a 44 px field, unclipped, and cancels', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 360, 640);
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 24);
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(tester.getSize(field).height, 44);
    // The bar shrinks to the field: 8 px under the status bar, not centred
    // in the full three-row bar with a tall black band above it.
    expect(tester.getTopLeft(field).dy, 30 + 8);
    // A clip around the field cut the focus border at its corners.
    expect(
      find.ancestor(of: field, matching: find.byType(ClipRRect)),
      findsNothing,
    );

    // The ruler hides while searching: with the keyboard up it has no room.
    expect(find.byType(LetterRuler), findsNothing);

    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    // The page's scroll view ends at the top of the keyboard: no gap where
    // the covered tab bar and mini player sit, and no squeezed page.
    expect(
      tester.getRect(find.byType(CustomScrollView).first).bottom,
      640 - 340,
    );
    expect(field, findsOneWidget);

    await tester.enterText(field, 'a');
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Cancel search'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.byType(LetterRuler), findsOneWidget);
  });
}
