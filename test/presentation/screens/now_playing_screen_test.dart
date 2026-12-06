import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';
import '../design/design_harness.dart';

class _FakePlayback extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  _FakePlayback(super.state);
}

class _MockClient extends Mock implements MediaServerClient {}

// Placeholder data for the test only.
const _song = LibraryItem(
  id: 'song-1',
  name: 'Song title',
  kind: ItemKind.song,
  albumArtist: 'Artist name',
  albumName: 'Album name',
);

void main() {
  setUpAll(() async {
    registerFallbackValue(_song);
    await loadDesignFonts();
  });

  Future<void> openPlayer(
    WidgetTester tester,
    double width, {
    Map<String, Object> prefs = const {},
  }) async {
    useWindow(tester, width, 844);
    SharedPreferences.setMockInitialValues(prefs);
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      pathProvider,
      (_) async => Directory.systemTemp.path,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(pathProvider, null));
    for (final name in [
      'dev.fluttercommunity.plus/connectivity',
      'dev.fluttercommunity.plus/connectivity_status',
    ]) {
      final channel = MethodChannel(name);
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'check' ? ['wifi'] : null,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    }
    final playback = _FakePlayback(
      PlaybackState(
        album: null,
        songs: const [_song],
        status: PlaybackStatus.playing,
        position: const Duration(seconds: 94),
        cacheProgress: const Duration(seconds: 120),
        currentMediaIndex: 0,
      ),
    );
    final client = _MockClient();
    when(() => client.capabilities).thenReturn(const MediaServerCapabilities());
    when(playback.playPause).thenAnswer((_) async {});
    final container = createProviderContainer(
      overrides: [
        playbackProvider.overrideWith((_) => playback),
        mediaServerClientProvider.overrideWith((_) => client),
        isSongDownloadedProvider.overrideWith((_, _) => false),
        ratingsEnabledProvider.overrideWithValue(true),
        isOfflineProvider.overrideWithValue(false),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [
            DefaultWidgetsLocalizations.delegate,
            DefaultMaterialLocalizations.delegate,
            S.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const Scaffold(
            body: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [BottomPlayer()],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Song title').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  for (final width in [360.0, 390.0]) {
    testWidgets('now playing at $width px', (tester) async {
      await openPlayer(tester, width);
      expect(find.byTooltip('Close player'), findsOneWidget);
      expect(find.text('Playing from album'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/now_playing_${width.toInt()}.png'),
      );
    });
  }

  testWidgets('queue mode keeps the transport and titles the header', (
    tester,
  ) async {
    await openPlayer(tester, 390);
    await tester.tap(find.text('Queue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('1 song'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.text('Song title'), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/now_playing_queue_390.png'),
    );
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('sleep timer sheet at $width px', (tester) async {
      // A fixed clock time; otherwise the sheet offers "now + 1 hour".
      await openPlayer(
        tester,
        width,
        prefs: {'app_settings': '{"sleep_timer_last":"time:23:30"}'},
      );
      await tester.tap(find.text('Sleep'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Stop in'), findsOneWidget);
      expect(find.text('Or stop after'), findsOneWidget);
      expect(find.text('11:30 PM'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/sleep_timer_${width.toInt()}.png'),
      );
    });
  }
}
