import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_frame.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/tablet/tablet_player_bar.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';
import '../design/design_harness.dart';

class FakePlaybackNotifier extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  FakePlaybackNotifier(super.state);
}

class MockMediaServerClient extends Mock implements MediaServerClient {}

const _songs = [
  LibraryItem(
    id: 'song-1',
    name: 'Breakwater',
    kind: ItemKind.song,
    albumArtist: 'Marlow Vance',
    albumName: 'Low Tide Signals',
    duration: Duration(minutes: 3, seconds: 42),
  ),
  LibraryItem(
    id: 'song-2',
    name: 'Harbour Lights',
    kind: ItemKind.song,
    albumArtist: 'Marlow Vance',
    albumName: 'Low Tide Signals',
    duration: Duration(minutes: 4, seconds: 8),
    hasLyrics: true,
  ),
  LibraryItem(
    id: 'song-3',
    name: 'Undertow',
    kind: ItemKind.song,
    albumArtist: 'Marlow Vance',
    albumName: 'Low Tide Signals',
    duration: Duration(minutes: 3, seconds: 15),
  ),
];

final _state = PlaybackState(
  album: null,
  songs: _songs,
  status: PlaybackStatus.paused,
  position: const Duration(minutes: 1, seconds: 34),
  totalDuration: const Duration(minutes: 4, seconds: 8),
  cacheProgress: const Duration(minutes: 2),
  currentMediaIndex: 1,
);

/// The tablet frame as MainPage builds it, around an empty page.
class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      body: TabletFrame(
        items: [
          TabletRailItem(icon: RondoIcons.home, label: s.tabHome),
          TabletRailItem(icon: RondoIcons.library, label: s.tabLibrary),
          TabletRailItem(icon: RondoIcons.search, label: s.tabSearch),
          TabletRailItem(icon: RondoIcons.download, label: s.onThisPhone),
        ],
        selected: 1,
        onSelected: (_) {},
        page: const SizedBox.expand(),
        player: const BottomPlayer(),
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    registerFallbackValue(_songs.first);
    await loadDesignFonts();
  });

  group('TabletLayout.matches', () {
    test('- a tablet held sideways', () {
      expect(TabletLayout.matches(const Size(1280, 800)), isTrue);
      expect(TabletLayout.matches(const Size(1024, 768)), isTrue);
    });

    test('- not upright, and not a phone', () {
      expect(TabletLayout.matches(const Size(800, 1280)), isFalse);
      expect(TabletLayout.matches(const Size(844, 390)), isFalse);
      expect(TabletLayout.matches(const Size(390, 844)), isFalse);
    });
  });

  group('Tablet frame', () {
    late FakePlaybackNotifier playback;
    late MockMediaServerClient client;

    setUp(() {
      playback = FakePlaybackNotifier(_state);
      client = MockMediaServerClient();
      when(
        () => client.capabilities,
      ).thenReturn(const MediaServerCapabilities());
      when(() => playback.updateSong(any())).thenReturn(null);
    });

    Future<void> pumpFrame(
      WidgetTester tester, {
      double width = 1280,
      double height = 800,
      double textScale = 1,
    }) async {
      useWindow(tester, width, height);
      stubScreenPlugins();
      final container = createProviderContainer(
        overrides: [
          playbackProvider.overrideWith((_) => playback),
          mediaServerClientProvider.overrideWith((_) => client),
          isSongDownloadedProvider.overrideWith((_, _) => false),
          ratingsEnabledProvider.overrideWithValue(true),
          isOfflineProvider.overrideWithValue(false),
          for (final song in _songs)
            lyricsProvider(song.id).overrideWith(
              (_) async => const Lyrics(
                lines: [
                  LyricLine(text: 'The pier lights blink out one by one'),
                  LyricLine(text: 'and the water keeps the time we lost'),
                  LyricLine(text: 'Hold the rope, the harbour’s calling'),
                  LyricLine(text: 'every lantern turning gold'),
                ],
              ),
            ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: designApp(const _Frame(), textScale: textScale),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('- the rail and the player bar', (tester) async {
      await pumpFrame(tester);
      expect(find.byType(TabletPlayerBar), findsOneWidget);
      expect(find.byType(MiniPlayer), findsNothing);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tablet_frame.png'),
      );
    });

    testWidgets('- Queue puts the queue next to the page', (tester) async {
      await pumpFrame(tester);
      expect(find.byType(NowPlayingQueueView), findsNothing);
      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();
      expect(find.byType(NowPlayingQueueView), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tablet_queue_panel.png'),
      );
      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();
      expect(find.byType(NowPlayingQueueView), findsNothing);
    });

    testWidgets('- a small tablet opens the player instead', (tester) async {
      await pumpFrame(tester, width: 1024, height: 600);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tablet_small.png'),
      );
      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Close player'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tablet_small_player.png'),
      );
    });

    testWidgets('- large text fits', (tester) async {
      await pumpFrame(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Harbour Lights'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Close player'), findsOneWidget);
    });

    testWidgets('- the player shows the queue when asked', (tester) async {
      await pumpFrame(tester);
      await tester.tap(find.text('Harbour Lights'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Queue').last);
      await tester.pumpAndSettle();
      expect(find.byType(NowPlayingQueueView), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tablet_now_playing_queue.png'),
      );
    });

    testWidgets('- and with the lyrics', (tester) async {
      await pumpFrame(tester);
      await tester.tap(find.byTooltip('Lyrics'));
      await tester.pumpAndSettle();
      expect(find.byType(LyricsView), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tablet_now_playing_lyrics.png'),
      );
    });
  });
}
