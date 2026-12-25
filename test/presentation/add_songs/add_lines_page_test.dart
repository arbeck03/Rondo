import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/add_lines_page.dart';
import 'package:jplayer/src/presentation/pages/add_songs_page.dart';

import '../design/board_library.dart';
import '../design/design_harness.dart';
import 'add_songs_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  late FakeFinder finder;
  List<LibraryItem>? added;
  setUp(() {
    finder = FakeFinder();
    added = null;
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(411, 854),
    double textScale = 1,
    double keyboard = 0,
  }) async {
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => added = await showAddSongs(
            context,
            boardPlaylists.first,
            inside: insidePlaylist,
          ),
          child: const Text('open'),
        ),
      ),
      size: size,
      textScale: textScale,
      overrides: [songFinderProvider.overrideWithValue(finder)],
    );
    await tester.tap(find.text('open'));
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    await settleBoard(tester);
  }

  final box = find.descendant(
    of: find.byType(AddLinesPage),
    matching: find.byType(TextField),
  );

  Future<void> paste(WidgetTester tester, String text) async {
    await tester.tap(find.text('Paste a list'));
    await tester.steps();
    await tester.enterText(box, text);
    await tester.steps(8);
  }

  testWidgets('a list is ticked in its order', (tester) async {
    await open(tester);
    await tester.tick('Undersea');
    await paste(
      tester,
      '1. Low Cloud\n2. ilse harrow - FERN LINE\nharbor\nHarbour Lights\n'
      'low cloud\nTide Machine',
    );
    expect(find.text('Found 5 of 6'), findsOneWidget);
    expect(find.text('Already in'), findsOneWidget);
    expect(find.text('Not in your library'), findsOneWidget);
    expect(find.text('1 not found'), findsOneWidget);
    expect(find.text('Harbor Wall'), findsOneWidget);
    await tester.tap(find.text('1 of 2'));
    await tester.pump();
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('Glass Harbor'), findsOneWidget);
    // Low Cloud counts once.
    await tester.tap(find.text('Add 3 songs'));
    await tester.steps();
    await tester.tap(find.text('Add 4 songs'));
    await tester.steps();
    expect(
      [for (final song in added!) song.name],
      ['Undersea', 'Low Cloud', 'Fern Line', 'Glass Harbor'],
    );
  });

  testWidgets('only while nothing is searched', (tester) async {
    await open(tester);
    await tester.look('cold');
    expect(find.text('Paste a list'), findsNothing);
  });

  testWidgets('also when there is nothing to suggest', (tester) async {
    finder.fitting = const [];
    await open(tester);
    expect(find.text('Paste a list'), findsOneWidget);
    expect(tester.getSize(find.byType(TextButton).last).height, 48);
  });

  testWidgets('200 lines, a few at a time', (tester) async {
    finder.library = [
      for (var i = 0; i < 230; i++) boardSong('Песня № $i', 'Хор'),
    ];
    await open(tester);
    await paste(
      tester,
      [for (var i = 0; i < 230; i++) 'Хор - Песня № $i'].join('\n'),
    );
    await tester.steps(10);
    expect(finder.mostLooking, 4);
    expect(finder.looked, hasLength(200));
    expect(
      find.text('The list is too long. Only the first 200 lines are used.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add 200 songs'));
    await tester.steps();
    await tester.tap(find.text('Add 200 songs'));
    await tester.steps();
    expect(added, finder.library.take(200));
  });

  testWidgets('no answer is not the same as not in the library', (
    tester,
  ) async {
    finder.silent = true;
    await open(tester);
    await paste(tester, 'Undersea\nTide Machine');
    expect(find.text('Can’t reach your server'), findsOneWidget);
    expect(find.text('Couldn’t look it up'), findsOneWidget);
    finder.silent = false;
    await tester.tap(find.text('Try again'));
    await tester.steps();
    expect(find.text('Not in your library'), findsOneWidget);
    expect(find.text('Can’t reach your server'), findsNothing);
  });

  testWidgets('going back with songs found asks first', (tester) async {
    await open(tester);
    await paste(tester, 'Undersea');
    await tester.tap(find.byTooltip('Back'));
    await tester.steps();
    await tester.tap(find.text('Leave'));
    await tester.steps();
    expect(find.byType(AddLinesPage), findsNothing);
    expect(tickedMarks, findsNothing);
  });

  testWidgets('fits 360 × 640, 130% text, with the keyboard', (tester) async {
    await open(
      tester,
      size: const Size(360, 640),
      textScale: 1.3,
      keyboard: 260,
    );
    await paste(tester, 'harbor\nTide Machine\nFern Line\nLow Cloud');
    await tester.drag(
      find
          .descendant(
            of: find.byType(AddLinesPage),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, -1000),
    );
    await tester.steps();
    final add = tester.getRect(find.byType(PrimaryButton));
    expect(add.bottom, lessThanOrEqualTo(380));
    expect(
      tester.getRect(find.text('Low Cloud')).bottom,
      lessThan(add.top),
    );
    expect(tester.takeException(), isNull);
  });
}
