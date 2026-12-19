// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:io';

import 'package:audio_service_platform_interface/audio_service_platform_interface.dart'
    as service;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/playback/local_playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

/// Stands in for the Android side of audio_service: [callbacks] is what the
/// notification, lock screen and home-screen widget buttons end up calling.
class _FakeService extends service.AudioServicePlatform {
  late service.AudioHandlerCallbacks callbacks;

  @override
  Future<void> configure(service.ConfigureRequest request) async {}
  @override
  Future<void> setState(service.SetStateRequest request) async {}
  @override
  Future<void> setQueue(service.SetQueueRequest request) async {}
  @override
  Future<void> setMediaItem(service.SetMediaItemRequest request) async {}
  @override
  Future<void> stopService(service.StopServiceRequest request) async {}
  @override
  Future<void> setAndroidPlaybackInfo(
    service.SetAndroidPlaybackInfoRequest request,
  ) async {}
  @override
  void setHandlerCallbacks(service.AudioHandlerCallbacks callbacks) =>
      this.callbacks = callbacks;
}

class _FakeJustAudio extends JustAudioPlatform {
  late _FakeNative native;

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async =>
      native = _FakeNative(request.id);

  @override
  Future<DisposePlayerResponse> disposePlayer(
    DisposePlayerRequest request,
  ) async => DisposePlayerResponse();
}

/// An ExoPlayer that only knows its queue length, index and position.
class _FakeNative extends AudioPlayerPlatform {
  _FakeNative(super.id);

  final _events = StreamController<PlaybackEventMessage>.broadcast();
  var length = 0;
  var index = 0;
  var position = Duration.zero;

  void _emit([ProcessingStateMessage state = ProcessingStateMessage.ready]) =>
      _events.add(
        PlaybackEventMessage(
          processingState: state,
          updateTime: DateTime.now(),
          updatePosition: position,
          bufferedPosition: position,
          duration: const Duration(minutes: 3),
          icyMetadata: null,
          currentIndex: index,
          androidAudioSessionId: null,
        ),
      );

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;

  @override
  Future<LoadResponse> load(LoadRequest request) async {
    length = (request.audioSourceMessage as ConcatenatingAudioSourceMessage)
        .children
        .length;
    index = request.initialIndex ?? 0;
    position = request.initialPosition ?? Duration.zero;
    _emit(ProcessingStateMessage.loading);
    _emit();
    return LoadResponse(duration: const Duration(minutes: 3));
  }

  @override
  Future<SeekResponse> seek(SeekRequest request) async {
    index = request.index ?? index;
    position = request.position ?? Duration.zero;
    _emit();
    return SeekResponse();
  }

  @override
  Future<ConcatenatingInsertAllResponse> concatenatingInsertAll(
    ConcatenatingInsertAllRequest request,
  ) async {
    length += request.children.length;
    if (request.index <= index) index += request.children.length;
    _emit();
    return ConcatenatingInsertAllResponse();
  }

  @override
  Future<PlayResponse> play(PlayRequest request) async => PlayResponse();
  @override
  Future<PauseResponse> pause(PauseRequest request) async => PauseResponse();
  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) async =>
      SetVolumeResponse();
  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async =>
      SetSpeedResponse();
  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async =>
      SetPitchResponse();
  @override
  Future<SetSkipSilenceResponse> setSkipSilence(
    SetSkipSilenceRequest request,
  ) async => SetSkipSilenceResponse();
  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async =>
      SetLoopModeResponse();
  @override
  Future<SetShuffleModeResponse> setShuffleMode(
    SetShuffleModeRequest request,
  ) async => SetShuffleModeResponse();
  @override
  Future<SetShuffleOrderResponse> setShuffleOrder(
    SetShuffleOrderRequest request,
  ) async => SetShuffleOrderResponse();
  @override
  Future<SetAndroidAudioAttributesResponse> setAndroidAudioAttributes(
    SetAndroidAudioAttributesRequest request,
  ) async => SetAndroidAudioAttributesResponse();
}

TargetTrack _track(String id) => TargetTrack(
  itemId: id,
  uri: Uri.parse('http://server/$id'),
  mimeType: 'audio/flac',
  isHls: false,
  title: id,
  duration: const Duration(minutes: 3),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final session = _FakeService();
  final platform = _FakeJustAudio();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.ryanheise.audio_session'),
          (_) async => null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
    service.AudioServicePlatform.instance = session;
    JustAudioPlatform.instance = platform;
    await JustAudioBackground.init();
  });

  test('system buttons skip in a queue filled in after its start', () async {
    final player = AudioPlayer(handleInterruptions: false);
    final target = LocalPlaybackTarget(player, cubicVolume: false);
    await target.load(
      [_track('c')],
      initialIndex: 0,
      initialPosition: Duration.zero,
      autoPlay: true,
    );
    await pumpEventQueue();

    await target.insertAll(1, [_track('d'), _track('e')]);
    await pumpEventQueue();
    await session.callbacks.skipToNext(const service.SkipToNextRequest());
    await pumpEventQueue();
    expect(platform.native.index, 1);

    await target.insertAll(0, [_track('a'), _track('b')]);
    await pumpEventQueue();
    expect(player.currentIndex, 3);
    await session.callbacks.skipToPrevious(
      const service.SkipToPreviousRequest(),
    );
    await pumpEventQueue();
    expect(platform.native.index, 2);

    await session.callbacks.click(
      const service.ClickRequest(button: service.MediaButtonMessage.next),
    );
    await pumpEventQueue();
    expect(platform.native.index, 3);

    // A skip the app takes care of does not reach the player.
    final taken = <bool>[];
    JustAudioBackground.skipHandler = ({required forward}) {
      taken.add(forward);
      return true;
    };
    addTearDown(() => JustAudioBackground.skipHandler = null);
    await session.callbacks.skipToNext(const service.SkipToNextRequest());
    await session.callbacks.skipToPrevious(
      const service.SkipToPreviousRequest(),
    );
    await pumpEventQueue();
    expect(taken, [true, false]);
    expect(platform.native.index, 3);
    await target.dispose();
    await player.dispose();
  });
}
