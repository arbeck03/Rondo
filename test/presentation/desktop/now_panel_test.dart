import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/info_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/lyrics_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/queue_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/sleep_timer_popover.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/lyrics_overlay.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Client extends Mock implements MediaServerClient {}

LibraryItem _song(String name, {String artist = 'Marlow Vance'}) => LibraryItem(
  id: name,
  name: name,
  kind: ItemKind.song,
  albumArtist: artist,
);

void main() {
  late S s;

  setUpAll(() async {
    s = await S.load(const Locale('en'));
    registerFallbackValue(ImageKind.primary);
    registerFallbackValue(_song('fallback'));
  });

  group('song facts', () {
    final now = DateTime(2026, 3, 4, 12);

    test('show only what the song carries, with true minus signs', () {
      final song = LibraryItem(
        id: 'harbour',
        name: 'Harbour Lights',
        kind: ItemKind.song,
        path: 'Marlow Vance/Low Tide Signals/02 Harbour Lights.flac',
        gain: -6.2,
        albumGain: -5.8,
        userData: PlaybackUserData(
          playCount: 22,
          lastPlayed: DateTime(2026, 3, 3, 22, 14),
        ),
        dateAdded: DateTime(2024, 3, 3),
        audioSources: const [
          AudioSourceInfo(
            codec: 'flac',
            bitRate: 1011000,
            sampleRate: 44100,
            bitDepth: 16,
          ),
        ],
      );

      expect(songFacts(s, song, now: now), [
        ('Format', 'FLAC, 16 bit, 44.1 kHz'),
        ('Bitrate', '1011 kbps'),
        ('Loudness', '−6.2 dB track, −5.8 dB album'),
        (
          'On your server',
          'Marlow Vance/Low Tide Signals/02 Harbour Lights.flac',
        ),
        ('Added', '3 March 2024'),
        ('Played', '22 times'),
        ('Last played', 'Yesterday, 22:14'),
      ]);
    });

    test('leave out what the server did not send', () {
      final facts = songFacts(s, _song('Bare'), now: now);
      expect(facts, [('Played', 'Never')]);
    });

    test('name today and yesterday, and dates further back', () {
      expect(
        formatWhen(s, DateTime(2026, 3, 4, 9, 5), now: now),
        'Today, 09:05',
      );
      expect(
        formatWhen(s, DateTime(2026, 3, 3, 23, 59), now: now),
        'Yesterday, 23:59',
      );
      expect(formatWhen(s, DateTime(2025, 12, 1), now: now), '1 December 2025');
    });
  });

  group('lyrics look', () {
    test("the phone's fade is unchanged", () {
      expect(LyricsLook.phoneFade(0), 0.4);
      expect(LyricsLook.phoneFade(1), closeTo(0.42, 1e-9));
      expect(LyricsLook.phoneFade(-1), closeTo(0.42, 1e-9));
      expect(LyricsLook.phoneFade(9), 0.25);
    });

    test("the desktop fade follows the boards' opacities", () {
      expect(
        [
          for (final d in [-2, -1, 1, 2, 3, 4, 8]) deskLyricsFade(d),
        ],
        [0.55, 0.7, 0.75, 0.65, 0.55, 0.47, 0.4],
      );
    });
  });

  group('sleep timer', () {
    final now = DateTime(2026, 3, 4, 22);

    test('says how long is left', () {
      expect(
        sleepTimeLeft(s, now.add(const Duration(minutes: 24)), now: now),
        '24 min',
      );
      expect(
        sleepTimeLeft(s, now.add(const Duration(minutes: 65)), now: now),
        '1 h 05 min',
      );
    });

    test('names what a running timer will do', () {
      expect(
        sleepTimerState(
          s,
          const SleepTimerState.tracks(tracks: 1, tracksLeft: 1),
        ),
        'Stops after this song',
      );
      expect(
        sleepTimerState(
          s,
          SleepTimerState.time(endsAt: DateTime(2026, 3, 4, 23, 30)),
        ),
        'Stops at 23:30',
      );
    });

    test('remembers timers longer than the phone slider', () {
      expect(SleepTimerSelection.parse('minutes:90').minutes, 90);
      expect(SleepTimerSelection.parse('minutes:500').minutes, isNull);
    });
  });

  group('queue tab', () {
    late _Client client;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      client = _Client();
      when(
        () => client.capabilities,
      ).thenReturn(const MediaServerCapabilities());
      when(
        () => client.imageUri(
          any(),
          kind: any(named: 'kind'),
          size: any(named: 'size'),
        ),
      ).thenReturn(null);
    });

    Future<void> pump(
      WidgetTester tester, {
      required List<LibraryItem> songs,
      required int current,
      Set<String> added = const {},
    }) async {
      tester.view.physicalSize = const Size(372, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = createProviderContainer(
        overrides: [
          mediaServerClientProvider.overrideWith((_) => client),
          isOfflineProvider.overrideWithValue(false),
          barQueueProvider.overrideWithValue(songs),
          barQueueIndexProvider.overrideWithValue(current),
          barShuffleProvider.overrideWithValue(false),
          queueAddedProvider.overrideWithValue(added),
          queueSourceProvider.overrideWithValue(
            const LibraryItem(
              id: 'low-tide',
              name: 'Low Tide Signals',
              kind: ItemKind.album,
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
            home: const Material(child: DeskQueueTab()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('groups what played, what plays and what comes next', (
      tester,
    ) async {
      await pump(
        tester,
        songs: [
          _song('Breakwater'),
          _song('Harbour Lights'),
          _song('Undertow'),
          _song('Fern Line', artist: 'Ilse Harrow'),
        ],
        current: 1,
        added: {'Fern Line'},
      );

      expect(find.text('Played'), findsOneWidget);
      expect(find.text('Next from Low Tide Signals'), findsOneWidget);
      expect(find.text('Infinite playback'), findsOneWidget);
      expect(find.text('Save as playlist'), findsOneWidget);
      expect(find.bySemanticsLabel('Shuffle queue'), findsOneWidget);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Breakwater'), lessThan(top('Harbour Lights')));
      expect(top('Harbour Lights'), lessThan(top('Undertow')));
      expect(top('Undertow'), lessThan(top('Infinite playback')));
      expect(top('Infinite playback'), lessThan(top('Fern Line')));
    });

    testWidgets('every row has a named options button', (tester) async {
      await pump(tester, songs: [_song('Harbour Lights')], current: 0);

      expect(
        find.bySemanticsLabel('Options for Harbour Lights'),
        findsOneWidget,
      );
      // Nothing comes next, so there is nothing to clear.
      expect(
        find.bySemanticsLabel('Clear the songs after this one'),
        findsNothing,
      );
    });
  });
}
