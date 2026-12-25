import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/add_songs_page.dart';

import '../design/board_library.dart';
import '../design/design_harness.dart';
import 'add_songs_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  late FakeFinder finder;
  List<LibraryItem>? added;
  var closed = false;

  setUp(() {
    finder = FakeFinder();
    added = null;
    closed = false;
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(411, 854),
    double textScale = 1,
    double keyboard = 0,
    bool offline = false,
    List<LibraryItem>? inside,
    Future<void> Function(List<LibraryItem>)? save,
    bool skippable = false,
  }) async {
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            added = await showAddSongs(
              context,
              boardPlaylists.first,
              inside: inside ?? insidePlaylist,
              save: save,
              skippable: skippable,
            );
            closed = true;
          },
          child: const Text('open'),
        ),
      ),
      size: size,
      textScale: textScale,
      offline: offline,
      overrides: [songFinderProvider.overrideWithValue(finder)],
    );
    await tester.tap(find.text('open'));
    if (keyboard > 0) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    }
    await settleBoard(tester);
  }

  Finder addButton(int count) =>
      find.text(count == 1 ? 'Add 1 song' : 'Add $count songs');

  testWidgets('ticks survive a new search and are added in their order', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Add to Night drive'), findsOneWidget);
    expect(find.text('Go well with this playlist'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).autofocus,
      isTrue,
    );
    await tester.tick('Undersea');
    await tester.look('line');
    expect(find.text('Go well with this playlist'), findsNothing);
    await tester.tick('Treeline');
    await tester.tick('Fern Line');
    await tester.look('cold');
    await tester.tick('Cold Quay');
    await tester.look('');
    expect(tickedMarks, findsNWidgets(4));

    // Ticked again after being left out: now the last.
    await tester.tick('Treeline');
    expect(addButton(3), findsOneWidget);
    await tester.tick('Treeline');
    await tester.tap(addButton(4));
    await tester.steps();
    expect(
      [for (final song in added!) song.name],
      ['Undersea', 'Fern Line', 'Cold Quay', 'Treeline'],
    );
  });

  testWidgets('a late answer to an earlier search is dropped', (tester) async {
    finder.held['har'] = Completer();
    await open(tester);
    await tester.look('har');
    await tester.look('cold');
    expect(find.text('Cold Quay'), findsOneWidget);
    finder.held['har']!.complete(finder.found('har'));
    await tester.steps(2);
    expect(find.text('Cold Quay'), findsOneWidget);
    expect(find.text('Harbor Wall'), findsNothing);
  });

  testWidgets('one search for words typed quickly', (tester) async {
    await open(tester);
    for (final text in ['c', 'co', 'col', 'cold']) {
      await tester.enterText(find.byType(RondoSearchField), text);
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.steps();
    expect(finder.searches, ['cold']);
  });

  testWidgets('songs already in the playlist can not be ticked', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    await tester.look('harbo');
    expect(find.text('Already in'), findsOneWidget);
    await tester.tick('Harbour Lights');
    expect(tickedMarks, findsNothing);
    expect(find.textContaining(RegExp(r'^Add \d')), findsNothing);
    expect(
      find.bySemanticsLabel('Harbour Lights, Marlow Vance, Already in'),
      findsOneWidget,
    );

    final wall = find.bySemanticsLabel('Harbor Wall, Marlow Vance');
    expect(
      tester.getSemantics(wall),
      matchesSemantics(
        label: 'Harbor Wall, Marlow Vance',
        hasCheckedState: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    await tester.tick('Harbor Wall');
    expect(
      tester.getSemantics(wall),
      matchesSemantics(
        label: 'Harbor Wall, Marlow Vance',
        hasCheckedState: true,
        isChecked: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('a whole album, without what is in the playlist', (tester) async {
    await open(tester);
    await tester.look('low tide');
    await tester.tick('Slack Water');
    expect(find.text('Whole albums'), findsOneWidget);
    await tester.tap(find.text('Add all'));
    await tester.steps(2);
    expect(find.text('Added'), findsOneWidget);
    expect(addButton(4), findsOneWidget);
    await tester.tick('Foghorn');
    expect(find.text('Add 1 more'), findsOneWidget);
    await tester.tap(find.text('Add 1 more'));
    await tester.steps(2);
    await tester.tap(addButton(4));
    await tester.steps();
    expect(
      [for (final song in added!) song.name],
      ['Slack Water', 'Cold Quay', 'Lamplighter', 'Foghorn'],
    );
  });

  testWidgets('the covers show only what is ticked', (tester) async {
    await open(tester);
    await tester.tick('Undersea');
    await tester.tick('Treeline');
    final covers = find.bySemanticsLabel('Show chosen songs');
    await tester.tap(covers);
    await tester.steps(2);
    expect(find.text('Chosen, tap to leave out'), findsOneWidget);
    expect(find.text('Cold Quay'), findsNothing);
    // Left out, but still there to tick again.
    await tester.tick('Undersea');
    expect(find.text('Undersea'), findsOneWidget);
    expect(addButton(1), findsOneWidget);

    await tester.tap(covers);
    await tester.steps(2);
    expect(find.text('Go well with this playlist'), findsOneWidget);
    await tester.tap(covers);
    await tester.steps(2);
    await tester.look('cold');
    expect(find.text('Cold Quay'), findsOneWidget);
    expect(find.text('Chosen, tap to leave out'), findsNothing);

    // Back in the list of what was ticked, leaving out the last one ends it.
    await tester.tap(covers);
    await tester.steps(2);
    await tester.tick('Treeline');
    expect(find.text('Cold Quay'), findsOneWidget);
  });

  testWidgets('going back with ticks asks first', (tester) async {
    await open(tester);
    await tester.tick('Undersea');
    await tester.tap(find.byTooltip('Back'));
    await tester.steps();
    expect(find.text('Leave without adding?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.steps();
    expect(closed, isFalse);
    expect(tickedMarks, findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.steps();
    await tester.tap(find.text('Leave'));
    await tester.steps();
    expect(closed, isTrue);
    expect(added, isNull);
  });

  testWidgets('going back without ticks does not ask', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.steps();
    expect(closed, isTrue);
  });

  testWidgets('suggestions are asked for once and stay put', (tester) async {
    await open(tester);
    double at(String name) => tester.getTopLeft(find.text(name)).dy;
    final before = at('Treeline');
    await tester.tick('Undersea');
    await tester.tick('Cold Quay');
    expect(at('Treeline'), before);
    await tester.look('cold');
    await tester.look('');
    expect(at('Treeline'), before);
    expect(finder.suggestionCalls, 1);
  });

  testWidgets('results wait while a finger is on the list', (tester) async {
    finder.held['har'] = Completer();
    await open(tester);
    await tester.look('cold');
    await tester.look('har');
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Cold Quay')),
    );
    finder.held['har']!.complete(finder.found('har'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Cold Quay'), findsOneWidget);
    await finger.up();
    await tester.steps(2);
    expect(find.text('Harbor Wall'), findsOneWidget);
    // The song the finger was on got the tick.
    expect(addButton(1), findsOneWidget);
    await tester.look('');
    expect(tickedMarks, findsOneWidget);
  });

  testWidgets('nothing found, no answer and trying again', (tester) async {
    await open(tester);
    await tester.look('zzz');
    expect(find.text('Nothing found for “zzz”.'), findsOneWidget);

    finder.searchError = const OfflineException();
    await tester.look('cold');
    expect(find.text('Can’t reach your server'), findsOneWidget);
    finder.searchError = null;
    await tester.tap(find.text('Try again'));
    await tester.steps(2);
    expect(find.text('Cold Quay'), findsOneWidget);
  });

  testWidgets('offline says so in one line', (tester) async {
    finder.onPhoneOnly = true;
    await open(tester, offline: true);
    await tester.look('cold');
    expect(
      find.text('You’re offline. Only songs this phone knows are found.'),
      findsOneWidget,
    );
  });

  testWidgets('played lately when nothing fits', (tester) async {
    finder.lately = true;
    await open(tester);
    expect(find.text('You played these lately'), findsOneWidget);
  });

  testWidgets('a failed save keeps the songs and tries again', (tester) async {
    final saved = <List<String>>[];
    var fail = true;
    await open(
      tester,
      inside: const [],
      save: (songs) async {
        if (fail) throw const OfflineException();
        saved.add([for (final song in songs) song.name]);
      },
    );
    await tester.tick('Undersea');
    await tester.tick('Treeline');
    await tester.tap(addButton(2));
    await tester.steps(2);
    expect(find.text('Could not add the songs'), findsOneWidget);
    expect(
      find.text('Your server didn’t answer. Nothing you chose is lost.'),
      findsOneWidget,
    );
    expect(tickedMarks, findsNWidgets(2));
    fail = false;
    await tester.tap(find.text('Try again'));
    await tester.steps();
    expect(saved, [
      ['Undersea', 'Treeline'],
    ]);
    expect(closed, isTrue);
  });

  testWidgets('saving once, however often Add is tapped', (tester) async {
    final answer = Completer<void>();
    var saves = 0;
    await open(
      tester,
      save: (_) {
        saves++;
        return answer.future;
      },
    );
    await tester.tick('Undersea');
    final add = tester.getCenter(addButton(1));
    await tester.tapAt(add);
    await tester.pump();
    await tester.tapAt(add);
    await tester.tapAt(tester.getCenter(find.text('Treeline')));
    await tester.pump();
    expect(saves, 1);
    answer.complete();
    await tester.steps();
    expect([for (final song in added!) song.name], ['Undersea']);
  });

  testWidgets('Skip gives nothing', (tester) async {
    await open(tester, skippable: true);
    await tester.tap(find.text('Skip'));
    await tester.steps();
    expect(closed, isTrue);
    expect(added, isEmpty);
  });

  group('similar songs', () {
    final heading = find.text('Like Undersea');

    setUp(() {
      finder
        ..fitting = [
          for (final name in ['Harbor Wall', 'Undersea', 'Cold Quay'])
            addSong(name),
          ...addLibrary.sublist(12, 15),
        ]
        ..alike['Undersea'] = [
          // On the list and in the playlist: not repeated.
          addSong('Cold Quay'),
          addSong('Harbour Lights'),
          for (final name in ['Treeline', 'Fern Line', 'Charcoal', 'Low Cloud'])
            addSong(name),
        ]
        ..alike['Treeline'] = [
          addSong('Charcoal'),
          for (final name in ['Slow Orbit', 'Night Bus']) addSong(name),
        ];
    });

    testWidgets('three under the ticked one, and more under those', (
      tester,
    ) async {
      await open(tester);
      final below = tester.getTopLeft(find.text('Undersea')).dy;
      await tester.tick('Undersea');
      await tester.steps(2);
      expect(tester.getTopLeft(find.text('Undersea')).dy, below);
      expect(heading, findsOneWidget);
      for (final name in ['Cold Quay', 'Treeline', 'Fern Line', 'Charcoal']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text('Low Cloud'), findsNothing);

      final indent = tester.getTopLeft(find.text('Treeline')).dx;
      expect(indent, greaterThan(tester.getTopLeft(find.text('Undersea')).dx));
      await tester.tick('Treeline');
      await tester.steps(2);
      expect(find.text('Like Treeline'), findsOneWidget);
      expect(find.text('Charcoal'), findsOneWidget);
      // One indent only.
      expect(tester.getTopLeft(find.text('Slow Orbit')).dx, indent);
    });

    testWidgets('go with their song, unless one is ticked', (tester) async {
      await open(tester);
      await tester.tick('Undersea');
      await tester.steps(2);
      await tester.tick('Undersea');
      expect(heading, findsNothing);
      expect(find.text('Treeline'), findsNothing);

      await tester.tick('Undersea');
      await tester.steps(2);
      await tester.tick('Fern Line');
      await tester.tick('Undersea');
      expect(heading, findsOneWidget);
      await tester.tap(addButton(1));
      await tester.steps();
      expect([for (final song in added!) song.name], ['Fern Line']);
    });

    testWidgets('never hold up the tick', (tester) async {
      finder.similarWaits = Completer();
      await open(tester);
      await tester.tap(find.text('Undersea'));
      await tester.pump();
      expect(tickedMarks, findsOneWidget);
      // Unticked before they came: not shown.
      await tester.tick('Undersea');
      finder.similarWaits!.complete();
      await tester.steps(2);
      expect(heading, findsNothing);
    });

    testWidgets('do not move what is on the screen', (tester) async {
      finder.similarWaits = Completer();
      await open(tester, size: const Size(360, 640), keyboard: 260);
      await tester.tick('Undersea');
      final list = find.byType(Scrollable).last;
      await tester.drag(list, const Offset(0, -150));
      await tester.steps(8);
      expect(
        tester.getRect(find.text('Undersea', skipOffstage: false)).bottom,
        lessThan(tester.getRect(list).top),
      );
      final before = tester.getTopLeft(find.text('Slack Water')).dy;
      finder.similarWaits!.complete();
      await tester.steps(2);
      expect(tester.getTopLeft(find.text('Slack Water')).dy, before);
      await tester.drag(list, const Offset(0, 260));
      await tester.steps(8);
      expect(heading, findsOneWidget);
    });

    testWidgets('nothing alike shows nothing', (tester) async {
      await open(tester);
      await tester.tick('Harbor Wall');
      await tester.steps(2);
      expect(find.textContaining('Like '), findsNothing);
    });
  });

  for (final (name, size, scale, keyboard) in const [
    ('360 × 640', Size(360, 640), 1.0, 0.0),
    ('360 × 640 with the keyboard', Size(360, 640), 1.0, 260.0),
    ('130% text with the keyboard', Size(411, 854), 1.3, 300.0),
    ('360 × 640, 130% text, keyboard', Size(360, 640), 1.3, 260.0),
  ]) {
    testWidgets('fits: $name', (tester) async {
      await open(tester, size: size, textScale: scale, keyboard: keyboard);
      await tester.tick('Undersea');
      await tester.look('mar');
      await tester.look('');
      // The bar is above the keyboard, the last song above the bar.
      final add = find.byType(PrimaryButton);
      expect(
        tester.getRect(add).bottom,
        lessThanOrEqualTo(size.height - keyboard),
      );
      final list = find.byType(Scrollable).last;
      await tester.drag(list, const Offset(0, -3000));
      await tester.steps();
      expect(
        tester.getRect(find.text(finder.fitting.last.name)).bottom,
        lessThan(tester.getRect(add).top),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
