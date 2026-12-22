import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/pages/continue_card.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/replaced_songs.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _MockSync extends Mock implements PlayQueueSync {}

class _MockKeeper extends Mock implements LibraryKeeperService {}

void main() {
  const song = LibraryItem(
    id: 'a',
    name: 'Glory Box',
    kind: ItemKind.song,
    artists: [ArtistRef(id: 'p', name: 'Portishead')],
  );

  Future<void> pump(
    WidgetTester tester,
    List<Override> overrides,
    Widget child,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: createProviderContainer(overrides: overrides),
        child: MaterialApp(
          theme: Themes.of(ColorTheme.graphiteAmber),
          localizationsDelegates: const [S.delegate],
          home: Material(
            child: Align(alignment: Alignment.topCenter, child: child),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('Home offers to go on from another device', (tester) async {
    final offer = ContinueOffer(
      device: 'Pixel 8',
      songs: const [song],
      index: 0,
      position: const Duration(minutes: 2, seconds: 4),
      changed: DateTime(2026),
    );
    final sync = _MockSync();
    when(() => sync.accept(offer)).thenAnswer((_) async {});
    when(() => sync.dismiss(offer)).thenAnswer((_) async {});
    await pump(tester, [
      playQueueSyncProvider.overrideWithValue(sync),
      continueOfferProvider.overrideWith((ref) => offer),
    ], const DeskContinueCard());

    expect(find.text('Continue from Pixel 8'), findsOneWidget);
    expect(find.text('Glory Box · Portishead · 2:04'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    verify(() => sync.accept(offer)).called(1);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Close'));
    verify(() => sync.dismiss(offer)).called(1);
  });

  testWidgets('a playlist offers its replaced songs back', (tester) async {
    const repair = (playlistId: 'pl', replacements: {'old': song});
    final keeper = _MockKeeper();
    when(() => keeper.repair(repair)).thenAnswer((_) async => true);
    var repaired = 0;
    await pump(
      tester,
      [
        libraryKeeperProvider.overrideWithValue(keeper),
        playlistRepairsProvider.overrideWith((ref) => {'pl': repair}),
      ],
      DeskReplacedSongs(playlistId: 'pl', onRepaired: () => repaired++),
    );

    await tester.tap(find.text('Put back'));
    await tester.pump();
    expect(repaired, 1);
  });
}
