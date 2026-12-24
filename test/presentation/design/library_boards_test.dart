import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/domain/providers/library_filter_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/browse_page.dart';
import 'package:jplayer/src/presentation/widgets/new_playlist_sheets.dart';
import 'package:jplayer/src/presentation/widgets/playlist_picker_sheet.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

import 'board_library.dart';
import 'design_harness.dart';

/// The Library next to its boards in `design/v2` (`Library`, `Wall`, `Rows`,
/// `Artists`, `Playlists`, `Songs`, `Genres`, `SortView`, `AddTo`, `NewList`,
/// `NewPlaylist`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.widgetWithText(RondoChip, name));
    await settleBoard(tester);
  }

  final sortButton = find.byWidgetPredicate(
    (w) => w is RondoIcon && w.icon == RondoIcons.sort,
  );

  testWidgets('Library', (tester) async {
    await pumpBoard(tester, const BrowsePage());
    expect(find.text('Newest first'), findsOneWidget);
    expect(find.text('14 albums'), findsOneWidget);
    await boardGolden(tester, 'library');
  });

  testWidgets('Library at 200% text, light', (tester) async {
    await pumpBoard(
      tester,
      const BrowsePage(),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
    );
    await boardGolden(tester, 'library_200');
  });

  testWidgets('SortView, Wall and Rows', (tester) async {
    final container = await pumpBoard(tester, const BrowsePage());
    await tester.tap(sortButton);
    await settleBoard(tester);
    for (final row in find.byType(RadioRow).evaluate()) {
      expect(row.size!.height, 50);
    }
    await boardGolden(tester, 'sort_view');

    await tester.tap(find.text('Wall'));
    await settleBoard(tester);
    expect(find.text('Slow Weather'), findsNothing);
    await boardGolden(tester, 'wall');

    container
        .read(appSettingsProvider.notifier)
        .setBrowseLayout(ItemList.albums, BrowseLayout.rows);
    await tester.tap(sortButton);
    await settleBoard(tester);
    await tester.tap(find.text('Name'));
    await settleBoard(tester);
    await tester.tapAt(const Offset(200, 20));
    await settleBoard(tester);
    expect(find.text('By name'), findsOneWidget);
    await boardGolden(tester, 'rows');
  });

  testWidgets('Artists', (tester) async {
    await pumpBoard(tester, const BrowsePage());
    await tab(tester, 'Artists');
    expect(find.text('4 albums'), findsOneWidget);
    await boardGolden(tester, 'artists');
  });

  testWidgets('Playlists', (tester) async {
    await pumpBoard(
      tester,
      const BrowsePage(),
      overrides: [
        smartPlaylistItemsProvider.overrideWithValue([
          for (final name in [
            'Never played',
            'Four stars and up',
            'Added this month',
          ])
            LibraryItem(id: name, name: name, kind: ItemKind.playlist),
        ]),
        smartSongCountProvider.overrideWith((_, id) async => id.length * 4),
      ],
    );
    // A playlist, not an album.
    expect(find.text('Favourites'), findsNothing);
    await tab(tester, 'Playlists');
    expect(find.text('Favourites'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Favourites')).dy,
      lessThan(tester.getTopLeft(find.text('42 songs, saved')).dy),
    );
    expect(find.text('42 songs, saved'), findsOneWidget);
    await boardGolden(tester, 'playlists');
  });

  testWidgets('Songs', (tester) async {
    await pumpBoard(
      tester,
      const BrowsePage(),
      overrides: [barSongProvider.overrideWithValue(boardSongs[1])],
    );
    await tab(tester, 'Songs');
    expect(find.text('Most played'), findsOneWidget);
    expect(find.text('88'), findsOneWidget);
    await boardGolden(tester, 'songs');
  });

  testWidgets('Genres', (tester) async {
    await pumpBoard(tester, const BrowsePage());
    await tab(tester, 'Genres');
    expect(find.text('Most albums'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Electronic')).dy -
          tester.getCenter(find.text('Indie')).dy,
      50,
    );
    await boardGolden(tester, 'genres');
  });

  testWidgets('Genres at 200% text', (tester) async {
    await pumpBoard(tester, const BrowsePage(), textScale: 2);
    await tester.ensureVisible(find.text('Genres'));
    await tester.pump();
    await tab(tester, 'Genres');
    expect(tester.takeException(), isNull);
    await boardGolden(tester, 'genres_200');
  });

  testWidgets('an empty filter says so and leads back', (tester) async {
    final container = await pumpBoard(tester, const BrowsePage());
    container.read(libraryFilterProvider(ItemList.albums).notifier).state =
        const LibraryFilter(onPhone: true);
    await settleBoard(tester);
    expect(find.text('Nothing here'), findsOneWidget);

    await tester.tap(find.text('Change'));
    await settleBoard(tester);
    await tester.drag(find.text('Release year'), const Offset(0, -400));
    await settleBoard(tester);
    await tester.tap(find.text('Only what’s on this phone'));
    await settleBoard(tester);
    expect(
      container.read(itemListProvider(ItemList.albums)).requireValue.length,
      14,
    );
  });

  testWidgets('offline', (tester) async {
    await pumpBoard(tester, const BrowsePage(), offline: true);
    expect(find.byType(LoadTrouble), findsWidgets);
  });

  testWidgets('NewList', (tester) async {
    await pumpBoard(tester, const BrowsePage());
    await tab(tester, 'Playlists');
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is RondoIcon && w.icon == RondoIcons.plus,
      ),
    );
    await settleBoard(tester);
    await boardGolden(tester, 'new_list');
  });

  testWidgets('NewPlaylist', (tester) async {
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showNewPlaylistForm(context),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settleBoard(tester);
    await boardGolden(tester, 'new_playlist');
  });

  testWidgets('AddTo', (tester) async {
    List<LibraryItem>? chosen;
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => chosen = await showPlaylistPicker(
            context,
            title: 'Harbour Lights',
            songId: 'song-Harbour Lights',
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settleBoard(tester);
    expect(find.text('Already in here'), findsNWidgets(3));
    await tester.tap(find.text('Sunday'));
    await tester.pump();
    await boardGolden(tester, 'add_to');

    await tester.tap(find.text('Add to 1 playlist'));
    await settleBoard(tester);
    expect(chosen?.map((playlist) => playlist.name), ['Sunday']);
  });
}
