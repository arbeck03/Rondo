import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/play_history_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/search_page.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';
import 'package:mocktail/mocktail.dart';

import 'board_library.dart';
import 'design_harness.dart';

/// `Search`, `Results`, `Ask` and `NoResults` next to their boards.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  LibraryItem timed(
    String name,
    String artist,
    int seconds, {
    double gain = -10,
  }) =>
      boardSong(
        name,
        artist,
      ).copyWith(
        duration: Duration(seconds: seconds),
        gain: gain,
      );

  final library = [
    timed('Copper', 'Vesper Unit', 134),
    timed('Line Out', 'Kaito Brandt', 161),
    timed('Hum', 'Vesper Unit', 118),
    timed('Rebar', 'Odd Meridian', 169),
    timed('Flare', 'Kaito Brandt', 152),
    timed('Slow Orbit', 'The Quiet Arcade', 400, gain: -2),
    for (var i = 0; i < 5200; i++)
      boardSong('Song $i', 'Marlow Vance').copyWith(gain: -5),
  ];
  final harbour = [
    boardSong('Harbour Lights', 'Marlow Vance'),
    boardSong('Harbor Wall', 'Marlow Vance'),
  ];
  final catalog = [
    const CatalogArtist(source: 'deezer', id: '9', name: 'Harbor Static'),
    for (var i = 0; i < 4; i++)
      CatalogArtist(source: 'deezer', id: 'x$i', name: 'Harbor Choir $i'),
  ];

  List<Override> overrides({
    Map<ItemList, List<LibraryItem>> found = const {},
    List<CatalogArtist> artists = const [],
    List<CatalogAlbum> albums = const [],
    bool lyrics = false,
  }) => [
    searchItemsProvider.overrideWith(() => _Found(found)),
    soundSearchProvider.overrideWith(_NoSound.new),
    librarySongsProvider.overrideWith((_) async => library),
    playHistoryDatabaseProvider.overrideWithValue(_History()),
    recommenderProvider.overrideWith((_) async => throw StateError('none')),
    catalogSourcesProvider.overrideWithValue([DeezerCatalogSource()]),
    catalogArtistSearchProvider.overrideWith((_) async => artists),
    catalogAlbumSearchProvider.overrideWith((_) async => albums),
    downloadedIdsProvider.overrideWithValue(const DownloadedIds()),
    barSongProvider.overrideWithValue(harbour.first),
    lyricsSearchProvider.overrideWith(
      (_) async => [
        if (lyrics)
          (
            song: boardSongs.first,
            line: lineAround(
              'and all the harbor kept its lights on for the boats',
              'harbor',
            ),
            at: const Duration(seconds: 72),
          ),
      ],
    ),
  ];

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    FocusManager.instance.primaryFocus?.unfocus();
    await settleBoard(tester);
  }

  testWidgets('Search', (tester) async {
    await pumpBoard(
      tester,
      const SearchPage(),
      prefs: {
        'search_history.boards': jsonEncode({
          'queries': [
            'harbor',
            'second light',
            'juno pale',
            'rebar',
            'jazz',
            'night drive',
          ],
        }),
      },
      overrides: overrides(),
    );
    await boardGolden(tester, 'search');
  });

  final results = {
    ItemList.songs: harbour,
    ItemList.albums: [
      boardAlbum('Glass Harbor', 'Marlow Vance', 2019),
    ],
  };

  testWidgets('Results', (tester) async {
    await pumpBoard(
      tester,
      const SearchPage(),
      overrides: overrides(found: results, artists: catalog, lyrics: true),
    );
    await search(tester, 'glass harbor');
    expect(find.text('Album, Marlow Vance, 2019'), findsOneWidget);
    expect(find.text('In the lyrics'), findsOneWidget);
    await boardGolden(tester, 'results');

    // More shows the rest of what the catalogue found.
    expect(find.text('Harbor Choir 3'), findsNothing);
    await tester.ensureVisible(find.text('More'));
    await settleBoard(tester);
    await tester.tap(find.text('More'));
    await settleBoard(tester);
    expect(
      find.text('Harbor Choir 3', skipOffstage: false),
      findsOneWidget,
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await settleBoard(tester);
    await tester.tap(find.widgetWithText(RondoChip, 'Lyrics'));
    await settleBoard(tester);
    expect(find.textContaining('at 1:12'), findsOneWidget);
    expect(find.text('Harbor Wall'), findsNothing);
  });

  testWidgets('Results at 200% text, light', (tester) async {
    await pumpBoard(
      tester,
      const SearchPage(),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
      overrides: overrides(found: results, artists: catalog, lyrics: true),
    );
    await search(tester, 'glass harbor');
    await boardGolden(tester, 'results_200');
  });

  testWidgets('Ask', (tester) async {
    await pumpBoard(
      tester,
      const SearchPage(),
      overrides: overrides(found: results),
    );
    await search(tester, 'loud and under 3 minutes');
    expect(find.text('Loudness: high'), findsOneWidget);
    expect(find.text('Length: under 3:00'), findsOneWidget);
    expect(find.text('Play 5 songs'), findsOneWidget);
    await boardGolden(tester, 'ask');

    // Keeping it opens the rules of a new playlist.
    await tester.tap(find.text('Keep as playlist'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final editor = tester.widget<SmartPlaylistEditor>(
      find.byType(SmartPlaylistEditor),
    );
    expect(editor.rules!.root.children, hasLength(2));
    Navigator.of(tester.element(find.byType(SmartPlaylistEditor))).pop();
    await tester.pump(const Duration(seconds: 1));

    // Without a chip there are more songs, without any it is a search.
    await tester.tap(find.text('Loudness: high'));
    await settleBoard(tester);
    expect(find.text('Play 5 songs'), findsOneWidget);
    await tester.tap(find.text('Length: under 3:00'));
    await settleBoard(tester);
    expect(find.text('Glass Harbor'), findsOneWidget);
  });

  testWidgets('NoResults', (tester) async {
    final client = overrides(
      albums: [
        CatalogAlbum(
          source: 'deezer',
          id: '1',
          title: 'Wireframe',
          artistName: 'Harbor Static',
          releaseType: CatalogReleaseType.album,
          releaseDate: DateTime(2025),
        ),
      ],
    );
    await pumpBoard(tester, const SearchPage(), overrides: client);
    await search(tester, 'coppre');
    expect(
      find.text('Nothing in 5,206 songs matches “coppre”.'),
      findsOneWidget,
    );
    await boardGolden(tester, 'no_results');

    await tester.tap(find.textContaining('Did you mean'));
    await settleBoard(tester);
    expect(find.widgetWithText(TextField, 'Copper'), findsOneWidget);
  });
}

class _Found extends SearchItemsNotifier {
  _Found(this.found);

  final Map<ItemList, List<LibraryItem>> found;

  @override
  Future<ItemsPage> build(ItemList arg) async =>
      ItemsPage(items: found[arg] ?? const []);
}

class _NoSound extends SoundSearchNotifier {
  @override
  Future<List<LibraryItem>> build() async => const [];
}

class _History extends Mock implements PlayHistoryDatabase {
  @override
  Future<Map<String, DateTime>> lastPlays() async => const {};
}
