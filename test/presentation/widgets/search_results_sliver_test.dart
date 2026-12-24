import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/search_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/widgets/search_results_sliver.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

import '../../app_wrapper.dart';

class _SearchItems extends SearchItemsNotifier {
  _SearchItems(this.items);

  final Map<ItemList, List<LibraryItem>> items;

  @override
  FutureOr<ItemsPage> build(ItemList arg) =>
      ItemsPage(items: items[arg] ?? const []);
}

class _NoSounds extends SoundSearchNotifier {
  @override
  FutureOr<List<LibraryItem>> build() => const [];
}

class _Catalog implements CatalogSource {
  _Catalog({this.foundAlbums = const []});

  final List<CatalogAlbum> foundAlbums;
  final queries = <String>[];

  @override
  String get id => 'test';

  @override
  CatalogBrand get brand => const CatalogBrand(
    name: 'Test',
    color: 0xFFFFFFFF,
    logoSvg: '<svg xmlns="http://www.w3.org/2000/svg"/>',
    description: '',
  );

  @override
  Future<List<CatalogArtist>> searchArtists(
    String query, {
    int limit = 20,
  }) async {
    queries.add('artists:$query');
    return const [];
  }

  @override
  Future<List<CatalogAlbum>> searchAlbums(
    String query, {
    int limit = 20,
  }) async {
    queries.add('albums:$query');
    return foundAlbums;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

CatalogAlbum _album(String id, String title, String artist) => CatalogAlbum(
  source: 'test',
  id: id,
  title: title,
  releaseType: CatalogReleaseType.album,
  artistName: artist,
);

void main() {
  Future<ProviderContainer> pump(
    WidgetTester tester, {
    required _Catalog catalog,
    Map<ItemList, List<LibraryItem>> library = const {},
    bool discovery = true,
  }) async {
    final container = ProviderContainer(
      overrides: [
        isOfflineProvider.overrideWithValue(false),
        searchItemsProvider.overrideWith(() => _SearchItems(library)),
        soundSearchProvider.overrideWith(_NoSounds.new),
        librarySongsProvider.overrideWith((_) async => const []),
        lyricsSearchProvider.overrideWith((_) async => const []),
        catalogSourcesProvider.overrideWithValue(
          discovery ? [catalog] : const [],
        ),
        installedCatalogSourcesProvider.overrideWithValue([catalog]),
      ],
    );
    addTearDown(container.dispose);
    container.read(searchProvider.notifier).state = 'radiohead';

    await tester.binding.setSurfaceSize(const Size(390, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      createTestApp(
        providerContainer: container,
        home: const Scaffold(
          body: CustomScrollView(slivers: [SearchResultsSliver()]),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  testWidgets('outside albums show, owned ones are left out', (tester) async {
    final catalog = _Catalog(
      foundAlbums: [
        _album('1', 'OK Computer', 'Radiohead'),
        _album('2', 'In Rainbows', 'Radiohead'),
      ],
    );
    await pump(
      tester,
      catalog: catalog,
      library: {
        ItemList.albums: [
          const LibraryItem(
            id: 'a1',
            name: 'OK Computer',
            kind: ItemKind.album,
            albumArtist: 'Radiohead',
          ),
        ],
      },
    );

    expect(find.text('Not in your library'), findsOneWidget);
    expect(find.text('In Rainbows'), findsOneWidget);
    expect(catalog.queries, contains('albums:radiohead'));
  });

  testWidgets('catalogue albums alone are enough to show results', (
    tester,
  ) async {
    await pump(
      tester,
      catalog: _Catalog(foundAlbums: [_album('2', 'In Rainbows', 'Radiohead')]),
    );

    expect(find.text('Nothing matches “radiohead”.'), findsOneWidget);
    expect(find.text('Outside your library'), findsOneWidget);
    expect(find.text('In Rainbows'), findsOneWidget);
  });

  testWidgets('with Discover off Deezer is not asked', (tester) async {
    final catalog = _Catalog(
      foundAlbums: [_album('2', 'In Rainbows', 'Radiohead')],
    );
    await pump(tester, catalog: catalog, discovery: false);

    expect(find.text('Outside your library'), findsNothing);
    expect(find.textContaining('Your search text was sent'), findsNothing);
    expect(catalog.queries, isEmpty);
  });
}
