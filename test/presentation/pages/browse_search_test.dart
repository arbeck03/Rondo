import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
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

  Widget app() {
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
        ],
      ),
      home: Scaffold(
        body: Column(
          children: [
            const Expanded(child: BrowsePage()),
            Container(height: 64, color: Colors.grey),
          ],
        ),
        bottomNavigationBar: RondoTabBar(
          tabs: const [
            RondoTab(icon: RondoIcons.home, label: 'Home'),
            RondoTab(icon: RondoIcons.disc, label: 'Browse'),
          ],
          selected: 1,
          onSelected: (_) {},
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
    // A clip around the field cut the focus border at its corners.
    expect(
      find.ancestor(of: field, matching: find.byType(ClipRRect)),
      findsNothing,
    );

    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(field, 'a');
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Cancel search'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  for (final open in [false, true]) {
    testWidgets('browse at 390 px ${open ? 'with search' : ''} matches', (
      tester,
    ) async {
      await loadDesignFonts();
      stubScreenPlugins();
      useWindow(tester, 390, 844);
      await tester.pumpWidget(app());
      await tester.pump(const Duration(milliseconds: 700));
      if (open) {
        await tester.tap(find.byTooltip('Search'));
        await tester.pumpAndSettle();
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/browse_${open ? 'search_' : ''}390.png'),
      );
    });
  }
}
