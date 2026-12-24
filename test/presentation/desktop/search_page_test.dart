import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_album_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_artist_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/search_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:optional_features/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Client extends Mock implements MediaServerClient {}

class _EmptyList extends ItemListNotifier {
  @override
  Future<PagedItems> build(ItemList arg) async => PagedItems.of(const []);
}

void main() {
  const album = LibraryItem(
    id: 'glass-harbor',
    name: 'Glass Harbor',
    kind: ItemKind.album,
    productionYear: 2024,
    genres: ['Indie'],
    albumArtist: 'Marlow Vance',
  );
  const album2 = LibraryItem(
    id: 'low-tide',
    name: 'Low Tide Signals',
    kind: ItemKind.album,
    productionYear: 2023,
    genres: ['Indie'],
    albumArtist: 'Marlow Vance',
  );
  const album3 = LibraryItem(
    id: 'northbound',
    name: 'Northbound',
    kind: ItemKind.album,
    productionYear: 2022,
    genres: ['Folk'],
    albumArtist: 'Ilse Harrow',
  );
  const artist = LibraryItem(
    id: 'marlow',
    name: 'Marlow Vance',
    kind: ItemKind.artist,
    genres: ['Indie'],
  );
  const songs = [
    LibraryItem(
      id: 'breakwater',
      name: 'Breakwater',
      kind: ItemKind.song,
      albumName: 'Low Tide Signals',
      albumArtist: 'Marlow Vance',
      duration: Duration(minutes: 3, seconds: 42),
      genres: ['Indie'],
      audioSources: [AudioSourceInfo(codec: 'flac')],
    ),
    LibraryItem(
      id: 'harbour-lights',
      name: 'Harbour Lights',
      kind: ItemKind.song,
      albumName: 'Low Tide Signals',
      albumArtist: 'Marlow Vance',
      duration: Duration(minutes: 4, seconds: 8),
      genres: ['Indie'],
      audioSources: [AudioSourceInfo(codec: 'flac')],
    ),
  ];

  late _Client client;

  setUpAll(() {
    registerFallbackValue(
      const LibraryItem(id: 'fallback', name: 'Fallback', kind: ItemKind.song),
    );
    registerFallbackValue(ImageKind.primary);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
    when(
      () => client.imageUri(
        any(),
        kind: any(named: 'kind'),
        size: any(named: 'size'),
      ),
    ).thenReturn(null);
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    Map<ItemList, double> scores = const {},
  }) async {
    tester.view.physicalSize = const Size(1192, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => client),
        isOfflineProvider.overrideWithValue(false),
        serverCapabilitiesProvider.overrideWithValue(
          const MediaServerCapabilities(),
        ),
        barSongProvider.overrideWithValue(null),
        catalogSourcesProvider.overrideWithValue(const []),
        itemListProvider.overrideWith(_EmptyList.new),
        searchFiltersProvider.overrideWith((ref) => const SearchFilters()),
        filteredSearchItemsProvider.overrideWith((ref, category) {
          final filtering = ref.watch(searchFiltersProvider).lossless;
          final items = switch (category) {
            ItemList.songs => filtering ? const <LibraryItem>[] : songs,
            ItemList.albums => [album, album2, album3],
            ItemList.artists => [artist],
            _ => const <LibraryItem>[],
          };
          return AsyncData(
            (
              shown: items,
              ranked: [
                for (final item in items)
                  (item: item, score: scores[category] ?? 1.0),
              ],
              hidden: category == ItemList.songs && filtering ? 7 : 0,
            ),
          );
        }),
        searchRankerProvider.overrideWith(
          (ref) => SearchRanker(query: 'harbor'),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Scaffold(body: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('results show their count, filters and every section', (
    tester,
  ) async {
    await pump(tester, const DeskSearchPage(query: 'harbor'));

    expect(find.text('harbor'), findsOneWidget);
    expect(find.text('Songs 2'), findsOneWidget);
    expect(find.text('Albums 3'), findsOneWidget);
    expect(find.text('Albums'), findsWidgets);
    expect(find.text('Artists'), findsWidgets);
    expect(find.text('Songs'), findsWidgets);
    expect(find.text('Glass Harbor'), findsOneWidget);
    expect(find.text('Marlow Vance'), findsWidgets);
    expect(find.text('Breakwater'), findsOneWidget);
    expect(find.text('Harbour Lights'), findsOneWidget);
    // The likeliest album is the large card; the rest are small ones.
    expect(find.bySemanticsLabel('Play Glass Harbor'), findsOneWidget);
    expect(find.byType(DeskMediaCard), findsNWidgets(3));
  });

  testWidgets('a search that names a song puts songs above albums', (
    tester,
  ) async {
    await pump(
      tester,
      const DeskSearchPage(query: 'harbor'),
      scores: const {
        ItemList.songs: 3,
        ItemList.albums: 0.2,
        ItemList.artists: 0.2,
      },
    );
    final song = tester.getTopLeft(find.text('Breakwater')).dy;
    final album = tester.getTopLeft(find.text('Glass Harbor')).dy;
    expect(song, lessThan(album));
  });

  testWidgets('the likeliest result is the large card, once', (tester) async {
    await pump(
      tester,
      const DeskSearchPage(query: 'harbor'),
      scores: const {ItemList.albums: 3},
    );
    expect(find.text('Glass Harbor'), findsOneWidget);
    expect(find.bySemanticsLabel('Play Glass Harbor'), findsOneWidget);
  });

  testWidgets('by default an album leads and songs stand beside it', (
    tester,
  ) async {
    await pump(tester, const DeskSearchPage(query: 'harbor'));
    expect(find.bySemanticsLabel('Play Glass Harbor'), findsOneWidget);
    final song = tester.getTopLeft(find.text('Breakwater'));
    final others = tester.getTopLeft(find.text('Low Tide Signals').last);
    expect(song.dy, lessThan(others.dy));
  });

  testWidgets('the type rail narrows the page to one list', (tester) async {
    await pump(tester, const DeskSearchPage(query: 'harbor'));
    await tester.tap(find.text('Songs 2'));
    await tester.pumpAndSettle();

    expect(find.byType(DeskMediaCard), findsNothing);
    expect(find.text('Breakwater'), findsOneWidget);
  });

  testWidgets('the lossless switch hides songs and offers to show them', (
    tester,
  ) async {
    await pump(tester, const DeskSearchPage(query: 'harbor'));
    expect(
      find.text('7 more songs match “harbor” without filters.'),
      findsNothing,
    );

    await tester.tap(find.byType(DeskSwitch).at(1));
    await tester.pumpAndSettle();

    expect(find.text('Breakwater'), findsNothing);
    expect(
      find.text('7 more songs match “harbor” without filters.'),
      findsOneWidget,
    );
    expect(find.textContaining('Lossless'), findsWidgets);

    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();
    expect(find.text('Breakwater'), findsOneWidget);
    expect(
      find.text('7 more songs match “harbor” without filters.'),
      findsNothing,
    );
  });

  testWidgets('a catalogue artist shows its releases and the chosen panel', (
    tester,
  ) async {
    final artist = CatalogArtist(
      source: 'deezer',
      id: 'harbor-static',
      name: 'Harbor Static',
      fans: 214000,
    );
    final wireframe = CatalogAlbum(
      source: 'deezer',
      id: 'wireframe',
      title: 'Wireframe',
      releaseType: CatalogReleaseType.album,
      releaseDate: DateTime(2025),
      artistName: 'Harbor Static',
    );
    final lowVoltage = CatalogAlbum(
      source: 'deezer',
      id: 'low-voltage',
      title: 'Low Voltage',
      releaseType: CatalogReleaseType.album,
      releaseDate: DateTime(2023),
      artistName: 'Harbor Static',
    );
    final signals = CatalogAlbum(
      source: 'deezer',
      id: 'signals',
      title: 'Signals',
      releaseType: CatalogReleaseType.ep,
      releaseDate: DateTime(2024),
      artistName: 'Harbor Static',
    );
    tester.view.physicalSize = const Size(1192, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        catalogArtistProvider.overrideWith((ref, key) async => artist),
        catalogAlbumsProvider.overrideWith(
          (ref, key) async => [wireframe, lowVoltage, signals],
        ),
        catalogAlbumProvider.overrideWith((ref, key) async {
          return switch (key.id) {
            'low-voltage' => CatalogAlbumDetail(
              album: lowVoltage,
              tracks: [
                CatalogTrack(
                  source: 'deezer',
                  id: 'static',
                  title: 'Static',
                  duration: const Duration(minutes: 3),
                  hasPreview: true,
                ),
              ],
            ),
            'signals' => CatalogAlbumDetail(
              album: signals,
              tracks: [
                CatalogTrack(
                  source: 'deezer',
                  id: 'ping',
                  title: 'Ping',
                  duration: const Duration(minutes: 2),
                  hasPreview: true,
                ),
              ],
            ),
            _ => CatalogAlbumDetail(
              album: wireframe,
              tracks: [
                CatalogTrack(
                  source: 'deezer',
                  id: 'signal-path',
                  title: 'Signal Path',
                  duration: const Duration(minutes: 3, seconds: 12),
                  hasPreview: true,
                ),
              ],
            ),
          };
        }),
        catalogBrandProvider.overrideWith(
          (ref, id) => const CatalogBrand(
            name: 'Deezer',
            color: 0,
            logoSvg: '',
            description: '',
          ),
        ),
        lidarrAddVisibleProvider.overrideWithValue(false),
        settingProvider(AppSetting.catalogPreviews).overrideWithValue(true),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Scaffold(
            body: DeskCatalogueArtistPage(
              source: 'deezer',
              id: 'harbor-static',
              initial: artist,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Harbor Static'), findsWidgets);
    expect(find.text('214K fans on Deezer'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('EPs'), findsOneWidget);
    expect(find.text('Wireframe'), findsWidgets);
    expect(find.text('Low Voltage'), findsOneWidget);
    expect(find.text('Signal Path'), findsOneWidget);
    expect(find.text('30-second previews from Deezer'), findsOneWidget);
    expect(find.text('Add to Lidarr'), findsNothing);

    await tester.tap(find.text('Low Voltage'));
    await tester.pumpAndSettle();
    expect(find.text('Static'), findsOneWidget);
    expect(find.text('Signal Path'), findsNothing);

    await tester.tap(find.text('EPs'));
    await tester.pumpAndSettle();
    expect(find.text('Signals'), findsWidgets);
    expect(find.text('Ping'), findsOneWidget);
  });

  testWidgets('a catalogue album shows its details and track list', (
    tester,
  ) async {
    final album = CatalogAlbum(
      source: 'deezer',
      id: 'wireframe',
      title: 'Wireframe',
      releaseType: CatalogReleaseType.album,
      releaseDate: DateTime(2025),
      artistName: 'Harbor Static',
    );
    tester.view.physicalSize = const Size(1192, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        catalogAlbumProvider.overrideWith(
          (ref, key) async => CatalogAlbumDetail(
            album: album,
            tracks: [
              CatalogTrack(
                source: 'deezer',
                id: 'signal-path',
                title: 'Signal Path',
                duration: const Duration(minutes: 3, seconds: 12),
                hasPreview: true,
              ),
            ],
          ),
        ),
        catalogBrandProvider.overrideWith(
          (ref, id) => const CatalogBrand(
            name: 'Deezer',
            color: 0,
            logoSvg: '',
            description: '',
          ),
        ),
        lidarrAddVisibleProvider.overrideWithValue(false),
        settingProvider(AppSetting.catalogPreviews).overrideWithValue(true),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Scaffold(
            body: DeskCatalogueAlbumPage(
              source: 'deezer',
              id: 'wireframe',
              initial: album,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wireframe'), findsOneWidget);
    expect(find.textContaining('Harbor Static'), findsOneWidget);
    expect(find.text('Signal Path'), findsOneWidget);
    expect(find.text('30-second previews from Deezer'), findsOneWidget);
  });
}
