import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/pages/add_lines_page.dart';
import 'package:jplayer/src/presentation/pages/add_songs_page.dart';

import '../add_songs/add_songs_harness.dart';
import 'board_library.dart';
import 'design_harness.dart';

/// `AddBasket` and what grew from it, next to their boards.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(411, 854),
    double textScale = 1,
    double keyboard = 0,
    List<LibraryItem>? inside,
    bool lately = false,
    FakeFinder? finder,
  }) async {
    await pumpBoard(
      tester,
      AddSongsPage(
        playlist: boardPlaylists.first,
        inside: inside ?? insidePlaylist,
        skippable: lately,
      ),
      size: size,
      textScale: textScale,
      overrides: [
        songFinderProvider.overrideWithValue(
          (finder ?? FakeFinder())..lately = lately,
        ),
      ],
    );
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    // A steady cursor.
    tester.testTextInput.hide();
    FocusManager.instance.primaryFocus?.unfocus();
    await settleBoard(tester);
  }

  Future<void> done(WidgetTester tester, String name) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await settleBoard(tester);
    await boardGolden(tester, name);
  }

  testWidgets('AddBasket', (tester) async {
    await open(tester);
    for (final name in ['Treeline', 'Cold Quay', 'Harbor Wall']) {
      await tester.tick(name);
    }
    await done(tester, 'add_basket');
    await tester.look('har');
    await done(tester, 'add_basket_search');
  });

  testWidgets('AddChain', (tester) async {
    List<LibraryItem> songs(List<String> names) => [...names.map(addSong)];
    await open(
      tester,
      finder: FakeFinder()
        ..fitting = songs([
          'Cold Quay',
          'Treeline',
          'Slow Orbit',
          'Fern Line',
          'Low Cloud',
          'High Wire',
        ])
        ..alike['Cold Quay'] = songs(['Undersea', 'Night Bus', 'Foghorn'])
        ..alike['Undersea'] = songs([
          'Harbor Wall',
          'Glass Harbor',
          'Slack Water',
        ]),
    );
    await tester.tick('Cold Quay');
    await tester.steps(2);
    await tester.tick('Undersea');
    await tester.steps(2);
    await done(tester, 'add_chain');
  });

  testWidgets('NewAdd', (tester) async {
    await open(tester, inside: const [], lately: true);
    await done(tester, 'new_add');
  });

  testWidgets('AddBasket on a small phone, 130% text', (tester) async {
    await open(
      tester,
      size: const Size(360, 640),
      textScale: 1.3,
      keyboard: 240,
    );
    for (final name in ['Harbor Wall', 'Undersea']) {
      await tester.tick(name);
    }
    await done(tester, 'add_basket_small');
  });

  for (final small in [false, true]) {
    testWidgets('AddLines${small ? ', small, 130% text' : ''}', (tester) async {
      await pumpBoard(
        tester,
        AddLinesPage(playlist: boardPlaylists.first, inside: insidePlaylist),
        size: small ? const Size(360, 640) : const Size(411, 854),
        textScale: small ? 1.3 : 1,
        overrides: [songFinderProvider.overrideWithValue(FakeFinder())],
      );
      await tester.enterText(
        find.byType(TextField),
        'low cloud\nfern line\nharbor\nharbour lights\ntide machine',
      );
      await tester.steps(8);
      await done(tester, small ? 'add_lines_small' : 'add_lines');
    });
  }
}
