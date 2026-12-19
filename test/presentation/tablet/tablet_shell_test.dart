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
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/tablet/tablet_player_bar.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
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
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabletNavRail(
            items: [
              TabletRailItem(icon: RondoIcons.home, label: s.tabHome),
              TabletRailItem(icon: RondoIcons.disc, label: s.tabBrowse),
              TabletRailItem(icon: RondoIcons.download, label: s.tabDownloads),
              TabletRailItem(icon: RondoIcons.sliders, label: s.tabSettings),
            ],
            selected: 1,
            onSelected: (_) {},
          ),
          const Expanded(
            child: Column(
              children: [
                Expanded(child: SizedBox.expand()),
                BottomPlayer(),
              ],
            ),
          ),
        ],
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

    Future<void> pumpFrame(WidgetTester tester) async {
      useWindow(tester, 1280, 800);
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
          child: designApp(const _Frame()),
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

    testWidgets('- the bar opens the player with the queue', (tester) async {
      await pumpFrame(tester);
      await tester.tap(find.byTooltip('Queue'));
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
