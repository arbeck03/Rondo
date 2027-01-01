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
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/search_page.dart';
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

  late ValueNotifier<double> bar;

  Widget app() {
    bar = ValueNotifier(0);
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
          librarySongsProvider.overrideWith((_) async => const []),
          lyricsSearchProvider.overrideWith((_) async => const []),
          serverCapabilitiesProvider.overrideWithValue(
            const MediaServerCapabilities(),
          ),
        ],
      ),
      // The shell as MainPage builds it: the bar floats over the page, which
      // learns how much of it is covered.
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Positioned.fill(
              child: BarOverlap(barExtent: bar, child: const SearchPage()),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizeReporter(
                onHeight: (h) => bar.value = h,
                child: RondoBar(
                  tabs: RondoTabs(
                    tabs: const [
                      RondoTab(icon: RondoIcons.home, label: 'Home'),
                      RondoTab(icon: RondoIcons.search, label: 'Search'),
                    ],
                    selected: 1,
                    onSelected: (_) {},
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('the search field is 54 px high and clears', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 360, 640);
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 30, bottom: 24);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(tester.getSize(find.byType(RondoSearchField)).height, 54);

    // The keyboard covers the bar: the scroll view stays full-height (so
    // dismissing the keyboard never leaves an unrendered band) while bottom
    // padding clears the keyboard without double-subtracting the bar.
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(CustomScrollView).first).bottom,
      640,
    );
    final scrollContext = tester.element(find.byType(CustomScrollView).first);
    expect(MediaQuery.paddingOf(scrollContext).bottom, greaterThanOrEqualTo(340));
    expect(MediaQuery.viewInsetsOf(scrollContext).bottom, 0);

    await tester.enterText(field, 'a');
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.text('Result 0'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Back empties the field before it leaves the page.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Result 0'), findsNothing);
    expect(tester.widget<TextField>(field).controller?.text, isEmpty);
  });
}
