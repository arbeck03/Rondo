import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/play_queue_sync_provider.dart';
import 'package:jplayer/src/presentation/widgets/continue_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';

class _MockSync extends Mock implements PlayQueueSync {}

void main() {
  final offer = ContinueOffer(
    device: 'Pixel 8',
    songs: const [
      LibraryItem(
        id: 'a',
        name: 'Glory Box',
        kind: ItemKind.song,
        artists: [ArtistRef(id: 'p', name: 'Portishead')],
      ),
    ],
    index: 0,
    position: const Duration(minutes: 2, seconds: 4),
    changed: DateTime(2026),
  );
  late _MockSync sync;

  setUpAll(() => registerFallbackValue(offer));

  Future<void> pump(WidgetTester tester, ContinueOffer? shown) async {
    sync = _MockSync();
    when(() => sync.accept(any())).thenAnswer((_) async {});
    when(() => sync.dismiss(any())).thenAnswer((_) async {});
    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(
          overrides: [
            playQueueSyncProvider.overrideWithValue(sync),
            continueOfferProvider.overrideWith((ref) => shown),
          ],
        ),
        home: const Scaffold(
          body: Column(children: [ContinueCard(horizontalPadding: 20)]),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('tells the device, the song and the place in it', (tester) async {
    await pump(tester, offer);

    expect(find.text('Continue from Pixel 8'), findsOneWidget);
    expect(find.text('Glory Box'), findsOneWidget);
    expect(find.text('Portishead · 2:04'), findsOneWidget);

    await tester.tap(find.text('Glory Box'));
    verify(() => sync.accept(offer)).called(1);
    await tester.tap(find.byTooltip('Dismiss'));
    verify(() => sync.dismiss(offer)).called(1);
  });

  testWidgets('takes no room without an offer', (tester) async {
    await pump(tester, null);
    expect(tester.getSize(find.byType(ContinueCard)).height, 0);
  });
}
