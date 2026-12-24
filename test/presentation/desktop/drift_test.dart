import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/drift_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/home_top.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/tune_drift_dialog.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Drift extends StateNotifier<DriftState> implements DriftNotifier {
  _Drift([super.state = const DriftState()]);

  final asked = <Object>[];

  @override
  void refresh() {}

  @override
  Future<DriftResult> press() async {
    asked.add('press');
    return DriftResult.nothing;
  }

  @override
  Future<DriftResult> start(DriftStart start, {LibraryItem? from}) async {
    asked.add(start);
    state = state.copyWith(start: start, from: () => from);
    return DriftResult.started;
  }

  @override
  Future<void> setTune(DriftTune tune) async {
    asked.add(tune);
    state = state.copyWith(tune: tune);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _song = LibraryItem(id: '1', name: 'Pilot Boat', kind: ItemKind.song);

void main() {
  late _Drift drift;

  Future<void> pump(WidgetTester tester, Widget page) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        driftProvider.overrideWith((_) => drift),
        driftShownProvider.overrideWithValue(true),
        driftOnProvider.overrideWithValue(false),
        soundProvider.overrideWith((ref) => SoundNotifier(ref, serverId: '')),
        driftFacesProvider.overrideWith(
          (_) async => {
            DriftStart.everything: _song,
            DriftStart.forgotten: _song,
          },
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Material(child: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => drift = _Drift());

  testWidgets('the ring and its chips start Drift; moods without songs or '
      'sound are left out', (tester) async {
    await pump(tester, const DriftPart());
    expect(find.text('Everything'), findsOneWidget);
    expect(find.text('Forgotten'), findsOneWidget);
    expect(find.text('Never played'), findsNothing);
    expect(find.text('Calm'), findsNothing);

    await tester.tap(find.text('Forgotten'));
    await tester.pumpAndSettle();
    expect(drift.asked, [DriftStart.forgotten]);
  });

  testWidgets('Tune sets how new the songs are and forgets the start', (
    tester,
  ) async {
    drift = _Drift(const DriftState(start: DriftStart.song, from: _song));
    await pump(tester, const TuneDriftDialog());
    expect(find.text('Pilot Boat'), findsOneWidget);

    final slider = find.byWidgetPredicate(
      (w) => w is DeskSlider && w.label == 'What I know, New to me',
    );
    await tester.tapAt(
      tester.getTopRight(slider) +
          Offset(-2, tester.getSize(slider).height / 2),
    );
    await tester.pumpAndSettle();
    expect((drift.asked.last as DriftTune).fresh, greaterThan(0.95));

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is DeskIconButton && w.label == 'Remove Pilot Boat',
      ),
    );
    await tester.pumpAndSettle();
    expect(drift.asked.last, DriftStart.everything);
    expect(find.text('Pilot Boat'), findsNothing);
  });

  testWidgets('a reason is told with its fact', (tester) async {
    await pump(tester, const SizedBox());
    final s = S.of(tester.element(find.byType(SizedBox).first));
    expect(
      driftReasonText(
        s,
        DriftReason(DriftReasonKind.notHeardSince, at: DateTime(2026, 6, 3)),
        now: DateTime(2026, 12, 24),
      ),
      'You haven’t played it since June',
    );
  });
}
