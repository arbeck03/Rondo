import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/drift/sound_data.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/drift_ring.dart';
import 'package:jplayer/src/presentation/pages/home/drift_section.dart';
import 'package:jplayer/src/presentation/pages/home/drift_sheets.dart';
import 'package:jplayer/src/presentation/pages/pages.dart' hide LibraryPage;
import 'package:jplayer/src/presentation/widgets/widgets.dart';

import '../../core/drift/sound_file.dart';
import 'board_library.dart';
import 'design_harness.dart';

final _now = DateTime(2026, 12, 22, 21, 20);
final LibraryItem _harbour = boardSongs[1];
final LibraryItem _fern = boardSongs[2];

const _why = [
  DriftReason(
    DriftReasonKind.sound,
    name: 'Night Ferry',
    other: 'Juno Pale',
  ),
  DriftReason(DriftReasonKind.sameArtist, name: 'Pilot Boat'),
  DriftReason(
    DriftReasonKind.rarelySkipped,
    name: 'Marlow Vance',
    count: 2,
    total: 74,
  ),
];

/// Does nothing but remember what was asked.
class _Drift extends StateNotifier<DriftState> implements DriftNotifier {
  _Drift(super.state);

  final asked = <String>[];
  DriftResult result = DriftResult.started;

  @override
  void refresh() {}

  @override
  Future<DriftResult> press() async {
    asked.add('press');
    return result;
  }

  @override
  Future<DriftResult> start(DriftStart start, {LibraryItem? from}) async {
    asked.add('start ${start.name} ${from?.name ?? ''}'.trim());
    return result;
  }

  @override
  Future<void> setTune(DriftTune tune) async {
    asked.add('tune');
    state = state.copyWith(tune: tune);
  }

  @override
  Future<void> moreLike(LibraryItem song) async => asked.add('more');

  @override
  Future<void> lessOfArtist(LibraryItem song) async => asked.add('less');

  @override
  Future<void> setNever(LibraryItem song, {required bool never}) async =>
      asked.add(never ? 'never' : 'back');

  @override
  Future<void> onSkipped() async {}
}

class _Sound extends StateNotifier<SoundData?> implements SoundNotifier {
  _Sound(super.state);

  @override
  Future<void> ready = Future.value();

  @override
  Future<void> checkIfDue() async {}
}

class _History extends ListeningHistoryNotifier {
  @override
  Future<ListeningHistory> build() async => ListeningHistory(
    plays: [
      for (final (i, song) in boardSongs.indexed)
        (song: song, at: _now.subtract(Duration(hours: 9 - i))),
    ],
  );
}

final Recommender _recommender = () {
  final library = LibraryIndex(boardSongs);
  final plays = [
    for (final song in boardSongs.take(5))
      (
        key: library.keyOf(song)!,
        at: _now.toUtc().subtract(const Duration(days: 9)),
      ),
  ];
  return Recommender(
    library: library,
    profile: TasteProfile.build(library: library, plays: plays, now: _now),
    plays: plays,
    clock: () => _now,
  );
}();

({List<Override> overrides, _Drift drift}) _setup({
  bool on = false,
  bool playing = true,
  DriftStart start = DriftStart.everything,
  LibraryItem? song,
  bool sound = true,
}) {
  final drift = _Drift(
    DriftState(
      start: start,
      why: {
        _harbour.id: _why,
        _fern.id: const [DriftReason(DriftReasonKind.calm)],
      },
    ),
  );
  return (
    drift: drift,
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      driftProvider.overrideWith((_) => drift),
      driftOnProvider.overrideWithValue(on),
      barSongProvider.overrideWithValue(song),
      barPlayingProvider.overrideWithValue(on && playing),
      soundProvider.overrideWith(
        (_) => _Sound(
          sound
              ? SoundData.parse(
                  soundFile({
                    for (final song in boardSongs) song.id: [1, 2],
                  }),
                )
              : null,
        ),
      ),
      librarySongsProvider.overrideWith((_) async => boardSongs),
      recommenderProvider.overrideWith((_) async => _recommender),
      driftFacesProvider.overrideWith(
        (_) async => {
          for (final start in DriftStart.values) start: boardSongs[start.index],
        },
      ),
      listeningHistoryProvider.overrideWith(_History.new),
      jumpBackInProvider.overrideWithValue(const []),
      homeMixesProvider.overrideWith((_) => const AsyncData([])),
    ],
  );
}

Future<BuildContext> _section(WidgetTester tester) async =>
    tester.element(find.byType(DriftSection));

void main() {
  setUpAll(loadDesignFonts);

  testWidgets('Drift, before it plays', (tester) async {
    final (:overrides, :drift) = _setup();
    await pumpBoard(tester, const HomePage(), overrides: overrides);
    expect(find.text('Drift'), findsOneWidget);
    expect(find.text('Music that suits you, without end'), findsOneWidget);
    for (final name in ['Everything', 'A song', 'Calm', 'Loud', 'Forgotten']) {
      expect(find.text(name), findsOneWidget);
    }
    await boardGolden(tester, 'drift');

    await tester.tap(find.text('Drift'));
    await tester.pump();
    expect(drift.asked, ['press']);
  });

  testWidgets('DriftOn, tuned to calm', (tester) async {
    final (:overrides, drift: _) = _setup(
      on: true,
      start: DriftStart.calm,
      song: _fern,
    );
    await pumpBoard(
      tester,
      const MediaQuery(
        data: MediaQueryData(size: Size(411, 854), disableAnimations: true),
        child: HomePage(),
      ),
      overrides: overrides,
    );
    expect(find.text('Fern Line'), findsOneWidget);
    expect(find.text('One of your calmer songs'), findsOneWidget);
    await boardGolden(tester, 'drift_on');
  });

  testWidgets('the measures of Drift', (tester) async {
    await pumpBoard(
      tester,
      const HomePage(),
      overrides: _setup(on: true, playing: false, song: _harbour).overrides,
    );
    final ring = tester.getRect(find.byType(DriftRing));
    expect(ring.size, const Size(300, 300));
    expect(ring.center.dx, 205.5);
    final cover = tester.getRect(
      find.descendant(
        of: find.byType(DriftRing),
        matching: find.byType(CoverArt),
      ),
    );
    expect(cover.width, closeTo(74, 0.01));
    expect(cover.left - ring.left, closeTo(210.6, 0.01));
    expect(cover.top - ring.top, closeTo(15.4, 0.01));
    final small = tester.getRect(find.byType(DriftMixRing).first);
    expect(small.size, const Size(72, 72));
    expect(small.left, 20);
  });

  testWidgets('without sound there is no Calm or Loud', (tester) async {
    await pumpBoard(
      tester,
      const HomePage(),
      overrides: _setup(sound: false).overrides,
    );
    expect(find.text('Calm'), findsNothing);
    expect(find.text('Loud'), findsNothing);
    expect(find.text('Forgotten'), findsOneWidget);
    await tester.tap(find.text('Tune'));
    await tester.pumpAndSettle();
    expect(find.text('Calm'), findsNothing);
    expect(find.text('Party'), findsNothing);
    expect(find.text('Known and new, mixed'), findsOneWidget);
    await boardGolden(tester, 'drift_tune_no_sound');
  });

  testWidgets('says so when nothing fits', (tester) async {
    final (:overrides, :drift) = _setup();
    drift.result = DriftResult.nothing;
    await pumpBoard(tester, const HomePage(), overrides: overrides);
    await tester.tap(find.text('Forgotten'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(drift.asked, ['start forgotten']);
    expect(find.text('No songs for this yet'), findsOneWidget);
  });

  testWidgets('DriftTune', (tester) async {
    final (:overrides, :drift) = _setup();
    await pumpBoard(tester, const HomePage(), overrides: overrides);
    await tester.tap(find.text('Tune'));
    await tester.pumpAndSettle();
    expect(find.text('Any mood, known and new, mixed'), findsOneWidget);
    await boardGolden(tester, 'drift_tune');

    final pad = tester.getRect(find.byType(DriftPad));
    expect(pad.height, 270);
    final drag = await tester.startGesture(pad.center);
    await drag.moveTo(pad.center + const Offset(40, 40));
    await drag.moveTo(pad.topRight + const Offset(-20, 20));
    await tester.pump();
    expect(find.text('Calm, mostly new to you'), findsOneWidget);
    expect(drift.asked, isEmpty, reason: 'still being dragged');
    await drag.up();
    await tester.pump();
    expect(drift.asked, ['tune']);
    expect(drift.state.tune.fresh, 1);
    expect(drift.state.tune.loud, closeTo(0, 0.01));
    expect(find.text('Calm, mostly new to you'), findsOneWidget);

    await tester.tapAt(pad.bottomLeft + const Offset(20, -20));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Loud, mostly songs you know'), findsOneWidget);
    await tester.tap(find.text('Usual'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(drift.state.tune, const DriftTune());
    await tester.tap(find.text('Only what’s on this phone'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(drift.state.tune.savedOnly, isTrue);
  });

  testWidgets('DriftSong', (tester) async {
    final (:overrides, :drift) = _setup(song: _harbour);
    await pumpBoard(tester, const HomePage(), overrides: overrides);
    await tester.tap(find.text('A song'));
    await tester.pumpAndSettle();
    expect(find.text('On now'), findsOneWidget);
    expect(find.text('Played lately'), findsOneWidget);
    expect(find.text('Harbour Lights'), findsOneWidget);
    await boardGolden(tester, 'drift_song');

    await tester.enterText(find.byType(TextField), 'orbit quiet');
    await tester.pump();
    expect(find.text('Harbour Lights'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Nothing called “zzz”'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'orb');
    await tester.pump();
    await tester.tap(find.text('Slow Orbit'));
    await tester.pumpAndSettle();
    expect(drift.asked, ['start song Slow Orbit']);
  });

  testWidgets('Start from an artist', (tester) async {
    final (:overrides, :drift) = _setup(song: _harbour);
    await pumpBoard(tester, const HomePage(), overrides: overrides);
    await tester.drag(find.text('Loud'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('An artist'));
    await tester.pumpAndSettle();
    expect(find.text('Played most'), findsOneWidget);
    await boardGolden(tester, 'drift_artist');
    await tester.tap(find.text('Vesper Unit'));
    await tester.pumpAndSettle();
    expect(drift.asked, ['start artist Vesper Unit']);
  });

  testWidgets('DriftWhy', (tester) async {
    final (:overrides, :drift) = _setup(
      on: true,
      playing: false,
      song: _harbour,
    );
    final container = await pumpBoard(
      tester,
      const HomePage(),
      overrides: overrides,
    );
    Future<void> open() async {
      await tester.tap(find.text('It sounds like Night Ferry'));
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.text('2 skips in 74 plays'), findsOneWidget);
    await boardGolden(tester, 'drift_why');

    await tester.tap(find.text('Never play this song in Drift'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await open();
    await tester.tap(find.text('Less Marlow Vance today'));
    await tester.pumpAndSettle();
    await open();
    await tester.tap(find.text('More like this'));
    await tester.pumpAndSettle();
    expect(drift.asked, ['never', 'back', 'less', 'more']);
    await open();
    await tester.tap(find.text('See what comes next'));
    await tester.pumpAndSettle();
    expect(container.read(openPlayerRequestProvider).queue, isTrue);
  });

  testWidgets('Drift offline, with and without music on the phone', (
    tester,
  ) async {
    await pumpBoard(
      tester,
      const HomePage(),
      offline: true,
      overrides: [
        ..._setup().overrides,
        downloadedSongsProvider.overrideWith((_) async => const []),
      ],
    );
    expect(find.byType(DriftSection), findsNothing);
    expect(find.byType(LoadTrouble), findsOneWidget);
  });

  testWidgets('can be switched off', (tester) async {
    final container = await pumpBoard(
      tester,
      const HomePage(),
      overrides: _setup().overrides,
    );
    expect(find.byType(DriftSection), findsOneWidget);
    container
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.driftHidden, value: true);
    await settleBoard(tester);
    expect(find.byType(DriftSection), findsNothing);
  });

  testWidgets('large letters, a narrow phone, light colours', (tester) async {
    await pumpBoard(
      tester,
      const HomePage(),
      size: const Size(320, 700),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
      overrides: _setup(on: true, playing: false, song: _harbour).overrides,
    );
    expect(tester.takeException(), isNull);
    await boardGolden(tester, 'drift_large_text');
    for (final open in [
      (BuildContext context) => showDriftWhy(context, _harbour),
      (BuildContext context) => showDriftFrom(context, artists: false),
      (BuildContext context) =>
          showRondoSheet<void>(context, builder: (_) => const DriftTuneSheet()),
    ]) {
      final context = await _section(tester);
      open(context).ignore();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      Navigator.of(context, rootNavigator: true).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a tablet', (tester) async {
    await pumpBoard(
      tester,
      const HomePage(),
      size: const Size(1280, 800),
      theme: ColorTheme.mistPlum,
      overrides: _setup(on: true, playing: false, song: _harbour).overrides,
    );
    expect(tester.takeException(), isNull);
    await boardGolden(tester, 'drift_tablet');
  });
}
