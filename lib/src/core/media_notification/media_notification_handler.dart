import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/media_notification/cover_art_uri.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_toggles.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/audio_handler.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/player_provider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:just_audio_background/just_audio_background.dart';

/// Buttons and artwork of the Android media notification and lock screen.
class MediaNotificationHandler {
  MediaNotificationHandler(this._ref);

  static String get coverAuthority => coverArtAuthority;

  static const shuffleAction = 'rondo.shuffle';
  static const repeatAction = 'rondo.repeat';
  static const favouriteAction = 'rondo.favourite';
  static const instantMixAction = 'rondo.instant_mix';

  final ProviderContainer _ref;

  static void initialize(ProviderContainer ref) {
    // Desktop media keys (MPRIS, the Windows overlay) wait for a song still
    // being looked up, as the app's own buttons do.
    RondoAudioHandler.skipHandler = ({required forward}) =>
        ref.read(playbackProvider.notifier).skipOnceFilled(forward: forward);
    if (!Platform.isAndroid) return;
    final handler = MediaNotificationHandler(ref);
    JustAudioBackground.shuffleModeHandler = handler.setShuffleMode;
    JustAudioBackground.skipHandler = ref
        .read(playbackProvider.notifier)
        .skipOnceFilled;
    JustAudioBackground.customActionHandler = handler.customAction;
    JustAudioBackground.customControls = handler.customControls;
    const MethodChannel(coverArtChannel).setMethodCallHandler((call) async {
      if (call.method != 'artwork') throw MissingPluginException();
      final url = remoteCovers.urlFor(call.arguments as String? ?? '');
      return url == null ? null : ArtworkCache.instance.pathFor(url);
    });
    ref
      ..listen(
        playbackProvider.select((s) => s.shuffleEnabled),
        fireImmediately: true,
        (previous, enabled) {
          JustAudioBackground.reportShuffleMode(
            enabled
                ? AudioServiceShuffleMode.all
                : AudioServiceShuffleMode.none,
          );
          JustAudioBackground.refreshPlaybackState();
        },
      )
      ..listen(
        playbackProvider.select(_favouriteKey),
        (previous, next) => JustAudioBackground.refreshPlaybackState(),
      )
      ..listen(
        isOfflineProvider,
        (previous, next) => JustAudioBackground.refreshPlaybackState(),
      );
    ref
        .read(playerProvider)
        .loopModeStream
        .listen((_) => JustAudioBackground.refreshPlaybackState());
  }

  bool get _offline => _ref.read(isOfflineProvider);

  Future<void> setShuffleMode(AudioServiceShuffleMode mode) => _ref
      .read(playbackProvider.notifier)
      .setShuffle(enabled: mode != AudioServiceShuffleMode.none);

  List<MediaControl> customControls() {
    final state = _ref.read(playbackProvider);
    final shuffled = state.shuffleEnabled;
    final loop = _ref.read(playerProvider).loopMode;
    final song = _currentSong(state);
    final liked = song?.userData.isFavorite ?? false;
    return [
      MediaControl.custom(
        androidIcon: shuffled
            ? 'drawable/ic_auto_shuffle_on'
            : 'drawable/ic_auto_shuffle',
        label: shuffled ? 'Shuffle on' : 'Shuffle',
        name: shuffleAction,
      ),
      MediaControl.custom(
        androidIcon: switch (loop) {
          LoopMode.off => 'drawable/ic_auto_repeat',
          LoopMode.all => 'drawable/ic_auto_repeat_on',
          LoopMode.one => 'drawable/ic_auto_repeat_one_on',
        },
        label: switch (loop) {
          LoopMode.off => 'Repeat',
          LoopMode.all => 'Repeat all',
          LoopMode.one => 'Repeat one',
        },
        name: repeatAction,
      ),
      if (song != null)
        MediaControl.custom(
          androidIcon: liked
              ? 'drawable/ic_auto_favourite'
              : 'drawable/ic_auto_favourite_border',
          label: liked ? 'Liked' : 'Like',
          name: favouriteAction,
        ),
      if (song != null &&
          !song.isRadioStream &&
          !song.octoExternal &&
          !_offline)
        MediaControl.custom(
          androidIcon: 'drawable/ic_auto_instant_mix',
          label: 'Instant mix',
          name: instantMixAction,
        ),
    ];
  }

  Future<dynamic> customAction(
    String name,
    Map<String, dynamic>? extras,
  ) async {
    final toggles = PlaybackToggles(_ref);
    switch (name) {
      case shuffleAction:
        await toggles.toggleShuffle();
      case repeatAction:
        await toggles.toggleRepeat();
      case favouriteAction:
        await toggles.toggleFavourite();
      case instantMixAction:
        await toggles.startInstantMix();
    }
  }

  static LibraryItem? _currentSong(PlaybackState state) {
    final index = state.currentMediaIndex;
    return index == null ? null : state.songs.elementAtOrNull(index);
  }

  static (String?, bool) _favouriteKey(PlaybackState state) {
    final song = _currentSong(state);
    return (song?.id, song?.userData.isFavorite ?? false);
  }

  static final remoteCovers = RemoteCoverArt();

  static Uri? notificationArtUri(Uri? uri) =>
      androidCoverArtUri(uri, remote: remoteCovers);
}
