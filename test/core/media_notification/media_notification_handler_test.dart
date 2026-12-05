import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/media_notification/media_notification_handler.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:mocktail/mocktail.dart';

import 'notification_test_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  (NotificationTestEnv, MediaNotificationHandler) build({
    bool offline = false,
    PlaybackState? playback,
  }) {
    final env = NotificationTestEnv(offline: offline, playback: playback);
    return (env, MediaNotificationHandler(env.container));
  }

  group('now playing', () {
    test('- shuffle and repeat buttons toggle the app state', () async {
      final (env, handler) = build();

      await handler.customAction(MediaNotificationHandler.shuffleAction, null);
      await handler.customAction(MediaNotificationHandler.repeatAction, null);
      when(() => env.player.loopMode).thenReturn(LoopMode.all);
      await handler.customAction(MediaNotificationHandler.repeatAction, null);
      when(() => env.player.loopMode).thenReturn(LoopMode.one);
      await handler.customAction(MediaNotificationHandler.repeatAction, null);

      verify(() => env.playbackNotifier.setShuffle(enabled: true)).called(1);
      verifyInOrder([
        () => env.player.setLoopMode(LoopMode.all),
        () => env.player.setLoopMode(LoopMode.one),
        () => env.player.setLoopMode(LoopMode.off),
      ]);
    });

    test(
      '- the like button updates the server and the queue, not offline',
      () async {
        final (env, handler) = build(playback: playbackState([song('s1')], 0));

        await handler.customAction(
          MediaNotificationHandler.favouriteAction,
          null,
        );
        env.setOffline(true);
        await handler.customAction(
          MediaNotificationHandler.favouriteAction,
          null,
        );

        verify(() => env.client.setFavorite('s1', favorite: true)).called(1);
        final updated =
            verify(
                  () => env.playbackNotifier.updateSong(captureAny()),
                ).captured.single
                as LibraryItem;
        expect(updated.userData.isFavorite, isTrue);
      },
    );
  });

  group('instant mix', () {
    InstantMix mixOf(LibraryItem seed) => InstantMix.create(
      seed: seed,
      songs: [seed, song('m1'), song('m2')],
      createdAt: DateTime(2026, 11, 30),
    );

    bool hasMixButton(MediaNotificationHandler handler) =>
        handler.customControls().any(
          (c) =>
              c.customAction?.name == MediaNotificationHandler.instantMixAction,
        );

    test(
      '- starts a mix seeded from the current song and moves to its first '
      'new song',
      () async {
        final (env, handler) = build(
          playback: playbackState([song('s1'), song('s2')], 0),
        );
        final mix = mixOf(song('s1'));
        when(
          () => env.instantMixes.create(any()),
        ).thenAnswer((_) async => mix);
        when(() => env.setPlayback.playInstantMix(mix)).thenAnswer((_) async {
          env.playbackNotifier.emit(playbackState(mix.songs, 0));
          return SetPlaybackResult.started;
        });

        expect(hasMixButton(handler), isTrue);
        await handler.customAction(
          MediaNotificationHandler.instantMixAction,
          null,
        );

        final seed =
            verify(() => env.instantMixes.create(captureAny())).captured.single
                as LibraryItem;
        expect(seed.id, 's1');
        verifyInOrder([
          () => env.setPlayback.playInstantMix(mix),
          () => env.playbackNotifier.next(),
        ]);
      },
    );

    test('- stays on the song when the mix brings nothing new', () async {
      final (env, handler) = build(playback: playbackState([song('s1')], 0));
      final mix = InstantMix.create(
        seed: song('s1'),
        songs: [song('s1')],
        createdAt: DateTime(2026, 11, 30),
      );
      when(() => env.instantMixes.create(any())).thenAnswer((_) async => mix);
      when(
        () => env.setPlayback.playInstantMix(mix),
      ).thenAnswer((_) async => SetPlaybackResult.started);

      await handler.customAction(
        MediaNotificationHandler.instantMixAction,
        null,
      );

      verify(() => env.setPlayback.playInstantMix(mix)).called(1);
      verifyNever(() => env.playbackNotifier.next());
    });

    test('- does not rebuild the mix that is already playing', () async {
      final mix = mixOf(song('s1'));
      final (env, handler) = build(
        playback: playbackState(mix.songs, 0).copyWith(album: mix.item),
      );
      when(() => env.instantMixes.byId(mix.item.id)).thenReturn(mix);

      await handler.customAction(
        MediaNotificationHandler.instantMixAction,
        null,
      );

      verifyNever(() => env.instantMixes.create(any()));
    });

    test('- is hidden offline and for radio streams', () {
      final (env, handler) = build(playback: playbackState([song('s1')], 0));
      env.setOffline(true);
      expect(hasMixButton(handler), isFalse);

      final (_, radio) = build(
        playback: playbackState([
          song('r1').copyWith(path: 'https://radio.example/live'),
        ], 0),
      );
      expect(hasMixButton(radio), isFalse);
    });
  });

  test('- covers are served through the content provider', () {
    final rewritten = MediaNotificationHandler.notificationArtUri(
      Uri.file('/data/user/0/app/app_flutter/music/ab12/cover.jpg'),
    );
    final server = Uri.parse('https://music.example/rest/getCoverArt?id=al-1');

    expect(
      rewritten.toString(),
      'content://${MediaNotificationHandler.coverAuthority}/ab12',
    );
    final remote = MediaNotificationHandler.notificationArtUri(server)!;

    expect(remote.authority, MediaNotificationHandler.coverAuthority);
    expect(
      MediaNotificationHandler.remoteCovers.urlFor(remote.pathSegments.last),
      server.toString(),
    );
  });
}
