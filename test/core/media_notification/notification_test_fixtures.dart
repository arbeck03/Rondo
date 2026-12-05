import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/player_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

class MockAudioPlayer extends Mock implements AudioPlayer {}

class FakeSetPlayback extends StateNotifier<String?>
    with Mock
    implements SetPlaybackNotifier {
  FakeSetPlayback() : super(null);
}

class FakePlaybackNotifier extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  FakePlaybackNotifier(super.state);

  void emit(PlaybackState next) => state = next;
}

class FakeInstantMixes extends StateNotifier<List<InstantMix>>
    with Mock
    implements InstantMixesNotifier {
  FakeInstantMixes() : super(const []);
}

LibraryItem song(String id, {String albumId = 'album-1'}) => LibraryItem(
  id: id,
  name: 'Song $id',
  kind: ItemKind.song,
  albumId: albumId,
  albumName: 'Album $albumId',
  albumArtist: 'Artist',
  duration: const Duration(minutes: 3),
);

PlaybackState playbackState(List<LibraryItem> songs, int? index) =>
    PlaybackState(
      album: null,
      songs: songs,
      status: PlaybackStatus.playing,
      position: Duration.zero,
      cacheProgress: Duration.zero,
      currentMediaIndex: index,
    );

/// Providers the media notification buttons read and drive.
class NotificationTestEnv {
  NotificationTestEnv({bool offline = false, PlaybackState? playback}) {
    SharedPreferences.setMockInitialValues({});
    offlineState = StateProvider<bool>((_) => offline);
    registerFallbackValue(song('fallback'));
    registerFallbackValue(LoopMode.off);
    when(() => client.capabilities).thenReturn(const MediaServerCapabilities());
    playbackNotifier = FakePlaybackNotifier(
      playback ?? playbackState(const [], null),
    );
    _stubPlayback();

    container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWithValue(client),
        isOfflineProvider.overrideWith((ref) => ref.watch(offlineState)),
        setPlaybackProvider.overrideWith((_) => setPlayback),
        instantMixesProvider.overrideWith((_) => instantMixes),
        playbackProvider.overrideWith((_) => playbackNotifier),
        playerProvider.overrideWithValue(player),
      ],
    );
  }

  final client = MockMediaServerClient();
  late final StateProvider<bool> offlineState;
  final player = MockAudioPlayer();
  final setPlayback = FakeSetPlayback();
  final instantMixes = FakeInstantMixes();
  late FakePlaybackNotifier playbackNotifier;
  late final ProviderContainer container;

  void _stubPlayback() {
    when(() => playbackNotifier.next()).thenAnswer((_) async {});
    when(
      () => playbackNotifier.setShuffle(enabled: any(named: 'enabled')),
    ).thenAnswer((_) async {});
    when(() => player.loopMode).thenReturn(LoopMode.off);
    when(
      () => client.setFavorite(any(), favorite: any(named: 'favorite')),
    ).thenAnswer((_) async {});
    when(() => playbackNotifier.updateSong(any())).thenReturn(null);
    when(() => player.setLoopMode(any())).thenAnswer((_) async {});
  }

  void setOffline(bool value) =>
      container.read(offlineState.notifier).state = value;
}
