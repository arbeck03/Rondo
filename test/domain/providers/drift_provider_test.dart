import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/drift/sound_data.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playback_report.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/drift_provider.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/skip_recorder_provider.dart';
import 'package:jplayer/src/domain/providers/sound_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/drift/sound_file.dart';

/// A player that keeps count of its place when songs come and go.
class _Player implements PlaybackTarget {
  final _controller = StreamController<TargetPlaybackState>.broadcast();
  TargetPlaybackState _state = TargetPlaybackState.idle;
  int loads = 0;

  @override
  PlaybackTargetKind get kind => PlaybackTargetKind.local;

  @override
  String get id => 'local';

  @override
  String get name => 'This device';

  @override
  StreamTargetProfile get streamProfile =>
      StreamTargetProfile.localPlayer(isAndroid: false);

  @override
  bool get supportsLocalFiles => true;

  @override
  TargetPlaybackState get state => _state;

  @override
  Stream<TargetPlaybackState> get stateStream => _controller.stream;

  void moveTo(
    int index, {
    bool playing = true,
    Duration position = Duration.zero,
  }) {
    _state = TargetPlaybackState(
      status: playing ? PlaybackStatus.playing : PlaybackStatus.paused,
      position: position,
      currentIndex: index,
    );
    _controller.add(_state);
  }

  @override
  Future<void> load(
    List<TargetTrack> tracks, {
    required int initialIndex,
    required Duration initialPosition,
    required bool autoPlay,
  }) async {
    loads++;
    moveTo(initialIndex, playing: autoPlay);
  }

  @override
  Future<void> insertAll(
    int index,
    List<TargetTrack> tracks, {
    bool playNext = false,
  }) async {}

  @override
  Future<void> replaceAroundCurrent(int index, List<TargetTrack> after) async =>
      moveTo(0);

  @override
  Future<void> remove(int index) async {
    final current = _state.currentIndex;
    if (current != null && index < current) moveTo(current - 1);
  }

  @override
  Future<void> seekToNext() async => moveTo((_state.currentIndex ?? 0) + 1);

  @override
  Future<void> play() async => moveTo(_state.currentIndex ?? 0);

  @override
  Future<void> pause() async =>
      moveTo(_state.currentIndex ?? 0, playing: false);

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async => _controller.close();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isMethod) return Future<void>.value();
    return super.noSuchMethod(invocation);
  }
}

class _Client extends Mock implements MediaServerClient {}

class _User extends Mock implements User {
  @override
  String get userId => 'sam';

  @override
  String get token => 'token';
}

class _Downloads extends DownloadDatabase {
  List<LibraryItem> saved = [];

  @override
  Future<List<DownloadedSong>> getCompletedSongs() async => [
    for (final song in saved) _Saved(song),
  ];

  @override
  Future<Map<String, String>> downloadedPathsFor(Iterable<String> ids) async =>
      {
        for (final id in ids)
          if (saved.any((song) => song.id == id)) id: '/music/$id.flac',
      };

  @override
  Future<String?> getDownloadedSongPath(String id) async =>
      (await downloadedPathsFor([id]))[id];
}

class _Saved extends Mock implements DownloadedSong {
  _Saved(this.item);

  @override
  final LibraryItem item;
}

class _Sound extends SoundNotifier {
  _Sound(super.ref, SoundData? data) : super(serverId: '') {
    state = data;
  }

  @override
  Future<void> checkIfDue() async {}
}

final DateTime _start = DateTime(2026, 12, 24, 20);

final List<LibraryItem> _library = [
  for (var artist = 0; artist < 12; artist++)
    for (var i = 0; i < 6; i++)
      LibraryItem(
        id: '$artist-$i',
        name: 'Song $artist-$i',
        kind: ItemKind.song,
        artists: [ArtistRef(id: 'artist-$artist', name: 'Artist $artist')],
        genres: [
          const ['Rock', 'Jazz', 'Folk'][artist % 3],
        ],
        duration: const Duration(minutes: 4),
      ),
];

LibraryItem _song(String id) => _library.firstWhere((song) => song.id == id);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late ProviderContainer container;
  late _Player player;
  late _Downloads downloads;
  late DateTime now;

  setUpAll(() async {
    final folder = await Directory.systemTemp.createTemp('drift_db');
    await databaseFactory.setDatabasesPath(folder.path);
    registerFallbackValue(_library.first);
    registerFallbackValue(StreamTargetProfile.download(isAndroid: false));
    registerFallbackValue(
      const PlaybackReport(itemId: 'x', playSessionId: 'x'),
    );
  });

  Recommender recommender({List<LibraryItem>? songs}) {
    final library = LibraryIndex(songs ?? _library);
    final plays = <PlayRecord>[
      for (final song in library.songs)
        if (song.id.endsWith('-0') || song.id.endsWith('-1'))
          for (final days in [6, 11, 17])
            (
              key: library.keyOf(song)!,
              at: _start.toUtc().subtract(Duration(days: days)),
            ),
    ];
    return Recommender(
      library: library,
      profile: TasteProfile.build(
        library: library,
        plays: plays,
        now: _start.toUtc(),
      ),
      plays: plays,
      random: Random(1),
      clock: () => now,
    );
  }

  ProviderContainer make({
    SoundData? sound,
    bool offline = false,
    Recommender? taste,
  }) {
    deviceId = 'test-device';
    player = _Player();
    final client = _Client();
    when(
      () => client.resolveStreamSource(
        any(),
        playSessionId: any(named: 'playSessionId'),
        target: any(named: 'target'),
      ),
    ).thenAnswer(
      (_) async => StreamSource(
        uri: Uri.parse('http://server/audio/stream'),
        isHls: false,
        outputContainer: 'flac',
        mimeType: 'audio/flac',
      ),
    );
    when(() => client.reportPlaybackStarted(any())).thenAnswer((_) async {});
    when(() => client.reportPlaybackStopped(any())).thenAnswer((_) async {});
    when(() => client.reportPlaybackProgress(any())).thenAnswer((_) async {});
    return ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          currentUserProvider.overrideWith((_) => _User()),
          currentServerIdProvider.overrideWith((_) => 'server'),
          playbackProvider.overrideWith(
            (ref) => PlaybackNotifier(
              ref,
              queueEditTimeout: const Duration(milliseconds: 50),
            ),
          ),
          driftProvider.overrideWith(
            (ref) => DriftNotifier(ref, random: Random(3)),
          ),
          recommenderProvider.overrideWith((_) async => taste ?? recommender()),
          soundProvider.overrideWith((ref) => _Sound(ref, sound)),
          downloadDatabaseProvider.overrideWithValue(downloads),
          localPlaybackTargetProvider.overrideWithValue(player),
          remoteRendererProvider.overrideWithValue(null),
          mediaServerClientProvider.overrideWith((_) => client),
          isOfflineProvider.overrideWithValue(offline),
        ],
      )
      ..listen(driftProvider, (_, _) {})
      ..listen(infinitePlayProvider, (_, _) {})
      ..listen(skipRecorderProvider, (_, _) {});
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    downloads = _Downloads();
    now = _start;
  });

  Future<void> close() async {
    await container.read(playbackProvider.notifier).clear();
    container.dispose();
  }

  tearDown(close);

  Future<void> settle() async {
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  DriftNotifier drift() => container.read(driftProvider.notifier);
  PlaybackNotifier playback() => container.read(playbackProvider.notifier);
  List<String> queue() => [
    for (final song in container.read(playbackProvider).songs) song.id,
  ];
  int at() => container.read(playbackProvider).currentMediaIndex!;
  List<String> ahead() => queue().skip(at() + 1).toList();

  test('- starts with nothing playing and stays three ahead', () async {
    container = make();
    expect(await drift().press(), DriftResult.started);
    await settle();
    expect(container.read(driftOnProvider), isTrue);
    expect(ahead(), hasLength(3));
    player.moveTo(1);
    await settle();
    expect(ahead(), hasLength(3));
    player.moveTo(3);
    await settle();
    expect(ahead(), hasLength(3));
    expect(queue().toSet(), hasLength(queue().length));
    expect(container.read(infinitePlayProvider), isEmpty);
  });

  test('- the ring pauses and goes on', () async {
    container = make();
    await drift().press();
    await settle();
    await drift().press();
    await settle();
    expect(
      container.read(playbackProvider).status,
      PlaybackStatus.paused,
    );
    await drift().press();
    await settle();
    expect(container.read(playbackProvider).status.isPlaying, isTrue);
    expect(player.loads, 1);
  });

  test('- goes on from what plays without stopping it', () async {
    container = make();
    const album = LibraryItem(id: 'album', name: 'Album', kind: ItemKind.album);
    final songs = [for (var i = 0; i < 6; i++) _song('0-$i')];
    await playback().play(songs.first, songs, album, sourceId: 'album');
    player.moveTo(1);
    await settle();
    await drift().press();
    await settle();
    expect(player.loads, 1);
    expect(queue().first, '0-1');
    expect(ahead(), hasLength(3));
    expect(ahead(), isNot(contains('0-0')), reason: 'just played');
  });

  test('- songs queued by hand come first and stay', () async {
    container = make();
    await drift().press();
    await settle();
    final waiting = _library.firstWhere((s) => !queue().contains(s.id));
    await playback().addToQueue(waiting);
    await settle();
    expect(ahead().first, waiting.id);
    expect(ahead(), hasLength(4));

    await drift().setTune(const DriftTune(fresh: 1));
    await settle();
    expect(ahead().first, waiting.id);
    expect(ahead(), hasLength(4));
  });

  test('- a song queued by hand before Drift plays before its own', () async {
    container = make();
    const album = LibraryItem(id: 'album', name: 'Album', kind: ItemKind.album);
    await playback().play(
      _song('0-0'),
      [_song('0-0'), _song('0-1')],
      album,
      sourceId: 'album',
    );
    await playback().playNext(_song('7-3'));
    await settle();
    await drift().press();
    await settle();
    expect(ahead().first, '7-3');
    expect(ahead(), hasLength(4));
  });

  test('- a skip, a heart and Tune choose the next ones anew', () async {
    container = make();
    await drift().press();
    await settle();

    var before = ahead().skip(1).toSet();
    await playback().next();
    await settle();
    expect(ahead(), hasLength(3));
    expect(ahead().toSet(), isNot(before), reason: 'after a skip');

    final song = container.read(playbackProvider).songs[at()];
    before = ahead().toSet();
    playback().updateSong(
      song.copyWith(userData: song.userData.copyWith(isFavorite: true)),
    );
    await settle();
    expect(ahead(), hasLength(3));
    expect(ahead().toSet(), isNot(before), reason: 'after a heart');

    before = ahead().toSet();
    await drift().setTune(const DriftTune(fresh: 1));
    await settle();
    expect(ahead(), hasLength(3));
    expect(ahead().toSet(), isNot(before), reason: 'after Tune');
  });

  test('- going back to the previous song keeps the next song in place', () async {
    container = make();
    await drift().press();
    await settle();
    final first = queue()[0];
    final nextSong = queue()[1];

    // Listen to the first song to completion, then the next song starts.
    player.moveTo(0, position: const Duration(minutes: 3, seconds: 55));
    await settle();
    player.moveTo(1, position: const Duration(seconds: 2));
    await settle();
    final upcomingAfterAdvance = queue().skip(1).toList();
    expect(upcomingAfterAdvance.first, nextSong);

    // Go back to the first song: the queue must stay untouched.
    player.moveTo(0);
    await settle();
    expect(queue()[0], first);
    expect(queue().skip(1).toList(), upcomingAfterAdvance);
    expect(
      container.read(sessionFeedbackProvider).skippedIds,
      isNot(contains(nextSong)),
    );
  });

  test('- skipped songs count as chosen by Rondo', () async {
    container = make();
    await drift().press();
    await settle();
    player.moveTo(1);
    await settle();
    await playback().next();
    await settle();
    final events = container.read(sessionFeedbackProvider).events;
    expect(events, isNotEmpty);
    expect(events.every((event) => event.suggested), isTrue);
  });

  test('- starts with a song, and with an artist', () async {
    container = make();
    await drift().start(DriftStart.song, from: _song('4-3'));
    await settle();
    expect(queue().first, '4-3');
    expect(
      container.read(driftProvider).why['4-3']!.single.kind,
      DriftReasonKind.startSong,
    );

    await drift().start(
      DriftStart.artist,
      from: const LibraryItem(
        id: 'whatever',
        name: 'Artist 5',
        kind: ItemKind.artist,
      ),
    );
    await settle();
    expect(queue().first, startsWith('5-'));
  });

  test('- a mix without songs says so and changes nothing', () async {
    container = make();
    await drift().press();
    await settle();
    final before = queue();
    expect(await drift().start(DriftStart.forgotten), DriftResult.nothing);
    expect(queue(), before);
    expect(container.read(driftProvider).start, DriftStart.everything);
    expect(container.read(driftProvider).busy, isFalse);
  });

  test('- never played plays only that', () async {
    container = make();
    await drift().start(DriftStart.neverPlayed);
    await settle();
    expect(
      queue().where((id) => id.endsWith('-0') || id.endsWith('-1')),
      isEmpty,
    );
  });

  test('- offline, and when asked, only what is on the phone', () async {
    downloads.saved = [for (var a = 0; a < 12; a++) _song('$a-2')];
    container = make(offline: true);
    await drift().press();
    await settle();
    expect(ahead(), hasLength(3));
    expect(queue(), everyElement(endsWith('-2')));
    await close();

    container = make();
    await drift().setTune(const DriftTune(savedOnly: true));
    await drift().press();
    await settle();
    expect(queue(), everyElement(endsWith('-2')));
  });

  test('- offline without downloads there is nothing', () async {
    container = make(offline: true);
    expect(await drift().press(), DriftResult.nothing);
    expect(queue(), isEmpty);
  });

  test('- never stops with only a few songs', () async {
    final few = _library.take(8).toList();
    container = make(taste: recommender(songs: few));
    await drift().press();
    await settle();
    for (var i = 0; i < 12; i++) {
      expect(ahead(), isNotEmpty, reason: 'after $i songs');
      now = now.add(const Duration(minutes: 4));
      player.moveTo(at() + 1);
      await settle();
    }
    expect(queue().toSet(), hasLength(queue().length));
  });

  test('- Never keeps a song out, and it can come back', () async {
    container = make();
    await drift().press();
    await settle();
    final song = container.read(playbackProvider).songs[at()];
    await drift().setNever(song, never: true);
    await settle();
    expect(queue()[at()], isNot(song.id));
    expect(ahead(), isNot(contains(song.id)));
    final prefs = await SharedPreferences.getInstance();
    Set<Object?> never() => {
      ...(jsonDecode(prefs.getString('drift.server.sam')!) as Map)['never']
          as List,
    };
    expect(never(), hasLength(1));
    await drift().setNever(song, never: false);
    expect(never(), isEmpty);
  });

  test('- less of an artist holds until the next morning', () async {
    container = make();
    await drift().press();
    await settle();
    await drift().lessOfArtist(_song('3-0'));
    await drift().setTune(const DriftTune(fresh: 0.9));
    await settle();
    now = DateTime(2026, 12, 25, 3);
    drift().refresh();
    expect(container.read(driftProvider).tune.fresh, 0.9);
    now = DateTime(2026, 12, 25, 7);
    drift().refresh();
    expect(container.read(driftProvider).tune, const DriftTune());
  });

  test('- the choices and reasons are there after a restart', () async {
    container = make();
    await drift().press();
    await drift().setTune(const DriftTune(fresh: 0.9));
    await settle();
    final why = container.read(driftProvider).why;
    await close();
    container = make();
    await settle();
    expect(container.read(driftProvider).tune.fresh, 0.9);
    expect(container.read(driftProvider).why.keys, why.keys);
  });

  test('- Calm plays calm songs, and is Drift again once retuned', () async {
    container = make(
      sound: SoundData.parse(
        soundFile(
          {
            for (final song in _library) song.id: [100, song.id.hashCode % 99],
          },
          energy: {
            for (final (i, song) in _library.indexed)
              song.id: i.isEven ? 0.1 + i / 1000 : 0.9 + i / 1000,
          },
        ),
      ),
    );
    await drift().start(DriftStart.calm);
    await settle();
    final sound = container.read(soundProvider)!;
    final loudness = ahead().map((id) => sound.loudnessOf(id)!).toList();
    expect(
      loudness.reduce((a, b) => a + b) / loudness.length,
      lessThan(0.45),
    );
    expect(container.read(driftProvider).start, DriftStart.calm);
    await drift().setTune(const DriftTune());
    expect(container.read(driftProvider).start, DriftStart.everything);
  });
}
