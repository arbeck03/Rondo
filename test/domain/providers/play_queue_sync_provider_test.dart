import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/play_queue_sync_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Playback extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  _Playback() : super(PlaybackState.initial());

  void show(PlaybackState next) => state = next;
}

/// Holds the one queue all devices share, as the server does.
class _Client extends Mock implements SubsonicClient {
  SavedPlayQueue? queue;
  var saves = 0;
  var time = DateTime.now().subtract(const Duration(hours: 1));

  @override
  Future<void> savePlayQueue({
    required List<String> songIds,
    required int index,
    required Duration position,
    required String device,
  }) async {
    saves++;
    time = time.add(const Duration(seconds: 1));
    queue = (
      songs: [for (final id in songIds) _song(id)],
      currentId: songIds[index],
      position: position,
      changed: time,
      changedBy: device,
    );
  }

  @override
  Future<SavedPlayQueue?> getPlayQueue() async => queue;
}

LibraryItem _song(String id, {bool octo = false}) => LibraryItem(
  id: id,
  name: 'song $id',
  kind: ItemKind.song,
  duration: const Duration(minutes: 3),
  octoExternal: octo,
);

PlaybackState _state(
  PlaybackStatus status, {
  int index = 0,
  int seconds = 0,
  List<LibraryItem>? songs,
}) => PlaybackState(
  album: null,
  songs: songs ?? [_song('a'), _song('b'), _song('c')],
  status: status,
  position: Duration(seconds: seconds),
  cacheProgress: Duration.zero,
  currentMediaIndex: index,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final offline = StateProvider<bool>((ref) => false);
  late _Client client;
  late _Playback playback;
  late ProviderContainer container;
  late Provider<PlayQueueSync> provider;

  setUpAll(() {
    registerFallbackValue(_song('x'));
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
    playback = _Playback();
  });

  /// Each start is the app opened anew on this device.
  Future<void> start({bool enabled = true}) async {
    container = createProviderContainer(
      overrides: [
        playbackProvider.overrideWith((ref) => playback),
        isOfflineProvider.overrideWith((ref) => ref.watch(offline)),
        manualOfflineProvider.overrideWith((ref) => false),
        deviceNameProvider.overrideWithValue('Pixel 8'),
        settingProvider(AppSetting.queueSync).overrideWithValue(enabled),
      ],
    );
    provider = Provider((ref) {
      final sync = PlayQueueSync(ref, client, account: 's.joe');
      ref.onDispose(sync.dispose);
      return sync;
    });
    container.read(provider);
    await pumpEventQueue();
  }

  ContinueOffer? offer() => container.read(continueOfferProvider);

  Future<void> otherDevicePlays(
    List<String> ids, {
    int index = 0,
    int seconds = 60,
    String device = 'Rondo (Laptop)',
  }) => client.savePlayQueue(
    songIds: ids,
    index: index,
    position: Duration(seconds: seconds),
    device: device,
  );

  group('saving', () {
    test('- happens on pause, not for a queue only restored', () async {
      await start();
      playback.show(_state(PlaybackStatus.paused, index: 1, seconds: 5));
      await pumpEventQueue();
      expect(client.saves, 0);

      playback.show(_state(PlaybackStatus.playing, index: 1, seconds: 5));
      playback.show(_state(PlaybackStatus.paused, index: 1, seconds: 42));
      await pumpEventQueue();

      expect(client.queue?.currentId, 'b');
      expect(client.queue?.position, const Duration(seconds: 42));
      expect(client.queue?.changedBy, 'Rondo (Pixel 8)');
    });

    test('- waits for the song stayed with, then goes on', () {
      fakeAsync((async) {
        unawaited(start());
        async.flushMicrotasks();
        for (var index = 0; index < 3; index++) {
          playback.show(_state(PlaybackStatus.playing, index: index));
          async.elapse(const Duration(seconds: 1));
        }
        expect(client.saves, 0);
        async.elapse(const Duration(seconds: 5));
        expect(client.saves, 1);
        expect(client.queue?.currentId, 'c');
        async.elapse(const Duration(minutes: 3));
        expect(client.saves, 4);
        container.dispose();
      });
    });

    test('- leaves out songs the server does not have', () async {
      await start();
      final songs = [_song('o', octo: true), _song('a'), _song('b')];
      playback
        ..show(_state(PlaybackStatus.playing, songs: songs, index: 2))
        ..show(_state(PlaybackStatus.paused, songs: songs, index: 2));
      await pumpEventQueue();
      expect([for (final song in client.queue!.songs) song.id], ['a', 'b']);
      expect(client.queue?.currentId, 'b');

      playback
        ..show(_state(PlaybackStatus.playing, songs: songs))
        ..show(_state(PlaybackStatus.paused, songs: songs));
      await pumpEventQueue();
      expect(client.saves, 1);
    });

    test('- stops while offline or switched off', () async {
      await start(enabled: false);
      playback
        ..show(_state(PlaybackStatus.playing))
        ..show(_state(PlaybackStatus.paused));
      await pumpEventQueue();
      expect(client.saves, 0);
    });
  });

  group('the offer', () {
    test('- shows what another device played', () async {
      await otherDevicePlays(['x', 'y'], index: 1);
      await start();

      expect(offer()?.device, 'Laptop');
      expect(offer()?.song.id, 'y');
      expect(offer()?.position, const Duration(seconds: 60));
    });

    test('- is not made for our own queue, after a restart too', () async {
      await start();
      playback
        ..show(_state(PlaybackStatus.playing))
        ..show(_state(PlaybackStatus.paused, seconds: 9));
      await pumpEventQueue();
      expect(client.saves, 1);
      container.dispose();
      playback = _Playback();

      await start();
      expect(offer(), isNull);
    });

    test('- is made for a device of the same name', () async {
      await otherDevicePlays(['x'], device: 'Rondo (Pixel 8)');
      await start();
      expect(offer()?.song.id, 'x');
    });

    test('- stays away once dismissed, until something new', () async {
      await otherDevicePlays(['x']);
      await start();
      await container.read(provider).dismiss(offer()!);
      expect(offer(), isNull);
      await container.read(provider).check();
      expect(offer(), isNull);

      await otherDevicePlays(['y']);
      await container.read(provider).check();
      expect(offer()?.song.id, 'y');
    });

    test('- goes away when music starts here', () async {
      await otherDevicePlays(['x']);
      await start();
      playback.show(_state(PlaybackStatus.playing));
      expect(offer(), isNull);
      await container.read(provider).check();
      expect(offer(), isNull);
    });

    test('- skips a finished queue and moves past a finished song', () async {
      await otherDevicePlays(['x', 'y'], index: 1, seconds: 178);
      await start();
      expect(offer(), isNull);

      await otherDevicePlays(['x', 'y'], seconds: 178);
      await container.read(provider).check();
      expect(offer()?.song.id, 'y');
      expect(offer()?.position, Duration.zero);
    });

    test('- plays from where the other device is by now', () async {
      await otherDevicePlays(['x', 'y']);
      await start();
      final shown = offer()!;
      await otherDevicePlays(['x', 'y'], index: 1, seconds: 90);
      when(
        () => playback.play(
          any(),
          any(),
          any(),
          sourceId: any(named: 'sourceId'),
          initialPosition: any(named: 'initialPosition'),
          reshuffle: any(named: 'reshuffle'),
        ),
      ).thenAnswer((_) async {});

      await container.read(provider).accept(shown);

      final played = verify(
        () => playback.play(
          captureAny(),
          any(),
          any(),
          sourceId: any(named: 'sourceId'),
          initialPosition: captureAny(named: 'initialPosition'),
          reshuffle: false,
        ),
      ).captured;
      expect((played[0] as LibraryItem).id, 'y');
      expect(played[1], const Duration(seconds: 90));
    });
  });
}
