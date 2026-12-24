import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/domain/providers/libraries_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/browse_page.dart';
import 'package:jplayer/src/presentation/pages/search_page.dart';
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

/// Search that answers each type with its own list, as the server would.
class FakeSearch extends SearchItemsNotifier {
  FakeSearch(this.results);

  final Map<ItemList, List<LibraryItem>> results;

  @override
  Future<ItemsPage> build(ItemList arg) async {
    final query = ref.watch(searchProvider)?.trim() ?? '';
    if (query.isEmpty) return const ItemsPage();
    return ItemsPage(items: results[arg] ?? const []);
  }
}

class MockUser extends Mock implements User {}

LibraryItem _song(
  String name, {
  String codec = 'mp3',
  String genre = 'Rock',
  int year = 2015,
  bool favourite = false,
}) => LibraryItem(
  id: 'song-$name',
  name: name,
  kind: ItemKind.song,
  albumArtist: 'Marlow Vance',
  artists: const [ArtistRef(id: 'a', name: 'Marlow Vance')],
  duration: const Duration(minutes: 3, seconds: 42),
  genres: [genre],
  productionYear: year,
  userData: PlaybackUserData(isFavorite: favourite),
  audioSources: [AudioSourceInfo(codec: codec, container: codec)],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final library = LibraryItem(
    id: 'lib',
    name: 'Music Library',
    kind: ItemKind.library,
    collectionType: 'music',
  );
  final songs = [
    _song('Breakwater', codec: 'flac', genre: 'Indie', year: 2021),
    _song('Harbour Lights', codec: 'flac', genre: 'Indie', favourite: true),
    _song('Harbor Wall', codec: 'flac', genre: 'Folk', year: 1998),
    _song('Glass Harbor', genre: 'Indie'),
    _song('Harbor Road', codec: 'aac', genre: 'Jazz', year: 2004),
  ];
  final albums = [
    LibraryItem(
      id: 'album-1',
      name: 'Low Tide Signals',
      kind: ItemKind.album,
      albumArtist: 'Marlow Vance',
      genres: const ['Indie'],
      productionYear: 2021,
    ),
  ];
  final artists = [
    const LibraryItem(
      id: 'artist-1',
      name: 'Ilse Harrow',
      kind: ItemKind.artist,
    ),
  ];

  setUpAll(loadDesignFonts);

  Widget app({Widget page = const SearchPage()}) {
    final currentLibrary = MockCurrentLibraryNotifier();
    final libraries = MockLibrariesNotifier();
    final user = MockUser();
    when(() => user.userId).thenReturn('user');
    when(currentLibrary.build).thenAnswer((_) async => library);
    when(libraries.build).thenAnswer((_) async => [library]);
    final itemList = MockItemListNotifier();
    when(() => itemList.loadMore()).thenAnswer((_) async {});
    for (final list in ItemList.values) {
      when(() => itemList.build(list)).thenAnswer(
        (_) async => PagedItems.of(list == ItemList.albums ? albums : []),
      );
    }
    final results = {
      ItemList.songs: songs,
      ItemList.albums: albums,
      ItemList.artists: artists,
    };
    return createTestApp(
      providerContainer: createProviderContainer(
        overrides: [
          itemListProvider.overrideWith(() => itemList),
          searchItemsProvider.overrideWith(() => FakeSearch(results)),
          currentLibraryProvider.overrideWith(() => currentLibrary),
          librariesProvider.overrideWith(() => libraries),
          currentUserProvider.overrideWith((_) => user),
          serverCapabilitiesProvider.overrideWithValue(
            const MediaServerCapabilities(),
          ),
          soundSearchProvider.overrideWith(SilentSoundSearch.new),
          librarySongsProvider.overrideWith((_) async => const []),
          lyricsSearchProvider.overrideWith((_) async => const []),
          catalogSourcesProvider.overrideWithValue(const []),
          downloadedIdsProvider.overrideWithValue(
            const DownloadedIds(songs: {'song-Breakwater'}),
          ),
        ],
      ),
      home: page,
    );
  }

  Future<void> openSearch(WidgetTester tester) async {
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  /// Filters is the last chip of the row.
  Future<void> showFilters(WidgetTester tester) async {
    await tester.drag(find.byType(RondoChip).first, const Offset(-900, 0));
    await tester.pumpAndSettle();
  }

  testWidgets('empty search shows the history', (
    tester,
  ) async {
    stubScreenPlugins({
      'search_history.': jsonEncode(
        SearchHistory(
          queries: const ['harbor', 'marlow vance', 'fern line', 'ambient'],
          opened: [albums.first, artists.first, songs[1]],
        ).toJson(),
      ),
    });
    useWindow(tester, 390, 844);
    await openSearch(tester);

    expect(find.text('Looking for'), findsOneWidget);
    expect(find.text('Recently opened'), findsOneWidget);
    expect(find.text('Album, Marlow Vance'), findsOneWidget);
    await expectLater(
      find.byType(SearchPage),
      matchesGoldenFile('goldens/search_history_390.png'),
    );

    await tester.tap(find.byTooltip('Forget harbor'));
    await tester.pump();
    expect(find.text('harbor'), findsNothing);

    // Holding one fills the field without searching yet.
    await tester.longPress(find.text('fern line'));
    await tester.pump();
    expect(find.widgetWithText(TextField, 'fern line'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('a tablet held sideways shows Browse in a wide grid', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 1184, 712);
    await precacheDesignAssets(tester, const [Images.album]);
    await tester.pumpWidget(
      app(page: const Scaffold(body: BrowsePage())),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(BrowsePage),
      matchesGoldenFile('goldens/browse_tablet_1280.png'),
    );
  });

  testWidgets('a tablet held sideways splits search results in two', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 1184, 712);
    await openSearch(tester);
    await search(tester, 'harbor');
    expect(find.text('Breakwater'), findsOneWidget);
    await expectLater(
      find.byType(SearchPage),
      matchesGoldenFile('goldens/search_tablet_1280.png'),
    );
  });

  testWidgets('a search is remembered once submitted', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await openSearch(tester);
    expect(find.text('Search everything'), findsOneWidget);

    await search(tester, 'harbor');
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Looking for'), findsOneWidget);
    expect(find.text('harbor'), findsOneWidget);

    // Tapping the row runs it.
    await tester.tap(find.text('harbor'));
    await tester.pumpAndSettle();
    expect(find.text('Breakwater'), findsOneWidget);
  });

  testWidgets('filters narrow the songs tab and say what they hid', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await openSearch(tester);
    await search(tester, 'harbor');

    await tester.ensureVisible(find.widgetWithText(RondoChip, 'Songs'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(RondoChip, 'Songs'));
    await tester.pumpAndSettle();
    await showFilters(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lossless'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show 3 songs'));
    await tester.pumpAndSettle();
    expect(find.text('3 songs, Lossless'), findsOneWidget);
    expect(find.text('Glass Harbor'), findsNothing);
    expect(
      find.text('2 more songs match “harbor” without filters.'),
      findsOneWidget,
    );

    await showFilters(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filters, 1'));
    await tester.pumpAndSettle();
    expect(find.text('Show only'), findsOneWidget);
    await tester.tap(find.text('Indie'));
    await tester.pumpAndSettle();
    expect(find.text('Show 2 songs'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/search_filter_sheet_390.png'),
    );
    await tester.tap(find.text('Show 2 songs'));
    await tester.pumpAndSettle();

    expect(find.text('2 songs, Lossless, Indie'), findsOneWidget);
    expect(find.text('Harbor Wall'), findsNothing);
    await expectLater(
      find.byType(SearchPage),
      matchesGoldenFile('goldens/search_filtered_390.png'),
    );

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(find.text('Harbor Wall'), findsOneWidget);
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('All hides types a filter cannot apply to', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await openSearch(tester);
    await search(tester, 'harbor');
    expect(find.text('Ilse Harrow'), findsOneWidget);

    await showFilters(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Downloaded'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show 1 result'));
    await tester.pumpAndSettle();
    // Artists are never downloaded; of the songs only Breakwater is.
    expect(find.text('Ilse Harrow'), findsNothing);
    expect(find.text('Breakwater'), findsOneWidget);
    expect(find.text('Harbour Lights'), findsNothing);
  });
}

/// Sound search off, so All shows only library sections.
class SilentSoundSearch extends SoundSearchNotifier {
  @override
  Future<List<LibraryItem>> build() async => const [];
}
