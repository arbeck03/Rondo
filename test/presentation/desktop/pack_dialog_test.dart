import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/pack_dialog.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Packer extends StateNotifier<Trip?> implements TripPacker {
  _Packer() : super(null);

  final packed = <(int, TripKind, bool)>[];

  @override
  Future<void> pack(
    PackPlan plan, {
    required TripKind kind,
    required bool removeWhenHome,
  }) async => packed.add((plan.albums.length, kind, removeWhenHome));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Packer packer;
  late int? free;

  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1120, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        tripProvider.overrideWith((_) => packer),
        diskFreeProvider.overrideWith((_) async => free),
        // One album an hour, and none without unplayed ones.
        packPlanProvider.overrideWith(
          (ref, wish) => AsyncData(
            PackPlan([
              if (wish.unplayed)
                for (var i = 0; i < wish.hours; i++)
                  (
                    album: LibraryItem(
                      id: '$i',
                      name: 'Album $i',
                      kind: ItemKind.album,
                    ),
                    length: const Duration(hours: 1),
                    bytes: 1 << 28,
                    songs: 10,
                  ),
            ], enough: true),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showPackDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    packer = _Packer();
    free = 200 << 30;
  });

  testWidgets('the hours and wishes choose the bag, and it is packed', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('8 albums'), findsOneWidget);
    expect(find.text('2.0 GB, 200.0 GB free on this disk'), findsOneWidget);

    await tester.tap(find.text('Weekend'));
    await tester.pumpAndSettle();
    expect(find.text('16 albums'), findsOneWidget);
    expect(find.text('and 7 more'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final remove = find.byWidgetPredicate(
      (w) => w is DeskSwitch && w.label == 'Remove it all when I’m home',
    );
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pack it'));
    await tester.pumpAndSettle();
    expect(packer.packed, [(16, TripKind.weekend, false)]);
    expect(find.byType(PackDialog), findsNothing);
  });

  testWidgets('nothing is packed without albums or without room', (
    tester,
  ) async {
    free = 1 << 30;
    await pump(tester);
    expect(
      find.text('2.0 GB needed, only 1.0 GB free on this disk'),
      findsOneWidget,
    );
    await tester.tap(find.text('Pack it'));
    await tester.pumpAndSettle();
    expect(packer.packed, isEmpty);

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is DeskSwitch && w.label == 'Something I’ve never played',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing to pack'), findsOneWidget);
  });
}
