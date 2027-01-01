import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/domain/providers/external_library_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playback_report.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/playback_storage.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/play_request.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' hide equals;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/octo/fake_octo.dart';

class _RecordingTarget implements PlaybackTarget {
  final _controller = StreamController<TargetPlaybackState>.broadcast();
  var tracks = <TargetTrack>[];

  /// The size of each queue as it was loaded.
  final loads = <int>[];
  TargetPlaybackState _state = TargetPlaybackState.idle;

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

  @override
  Future<void> load(
    List<TargetTrack> tracks, {
    required int initialIndex,
    required Duration initialPosition,
    required bool autoPlay,
  }) async {
    this.tracks = [...tracks];
    loads.add(tracks.length);
    _state = TargetPlaybackState(
      status: autoPlay ? PlaybackStatus.playing : PlaybackStatus.paused,
      position: initialPosition,
      currentIndex: initialIndex,
    );
    _controller.add(_state);
  }

  @override
  Future<void> insertAll(
    int index,
    List<TargetTrack> tracks, {
    bool playNext = false,
  }) async {
    final current = _state.currentIndex;
    this.tracks.insertAll(index, tracks);
    if (current != null && index <= current) {
      _state = TargetPlaybackState(
        status: _state.status,
        position: _state.position,
        currentIndex: current + tracks.length,
      );
    }
  }

  @override
  Future<void> skipTo(int index, {bool autoPlay = false}) async {
    _state = TargetPlaybackState(
      status: _state.status,
      position: Duration.zero,
      currentIndex: index,
    );
    _controller.add(_state);
  }

  @override
  Future<void> seekToNext() async {
    final next = (_state.currentIndex ?? 0) + 1;
    if (next < tracks.length) await skipTo(next);
  }

  @override
  Future<void> seekToPrevious() => skipTo(
    ((_state.currentIndex ?? 0) - 1).clamp(0, tracks.length),
  );

  @override
  Future<void> stop() async {}

  @override
  Future<void> setVolume(double level) async {}

  @override
  Future<void> dispose() async => _controller.close();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockMediaServerClient extends Mock implements MediaServerClient {}

class _LocalFallbackRemote implements RemotePlayback {
  @override
  Future<bool> play(PlayRequest request) async {
    await Future<void>.delayed(Duration.zero);
    return false;
  }

  @override
  Future<bool> enqueue(List<LibraryItem> songs, {required bool playNext}) async =>
      false;

  @override
  Future<bool> replaceUpcoming(
    List<LibraryItem> songs,
    LibraryItem album, {
    String? sourceId,
  }) async => false;

  @override
  Future<bool> move(int from, int to) async => false;

  @override
  Future<bool> remove(int index) async => false;
}

const _album = CatalogAlbum(
  source: 'catalog',
  id: '7',
  title: 'Wireframe',
  artistName: 'Harbor Static',
  releaseType: CatalogReleaseType.album,
);

const _detail = CatalogAlbumDetail(
  album: _album,
  tracks: [
    CatalogTrack(
      source: 'catalog',
      id: '1',
      title: 'Signal Path',
      duration: Duration(minutes: 3),
    ),
    CatalogTrack(
      source: 'catalog',
      id: '2',
      title: 'Ground Loop',
      duration: Duration(minutes: 3),
    ),
  ],
);

const _owned = LibraryItem(
  id: 'navidrome-1',
  name: 'Signal Path',
  kind: ItemKind.song,
  albumName: 'Wireframe',
  albumArtist: 'Harbor Static',
  duration: Duration(minutes: 3),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late FakeOcto octo;
  late _RecordingTarget target;
  late _MockMediaServerClient client;
  late List<LibraryItem> library;
  var libraryDown = false;

  setUpAll(() async {
    final dbDir = await Directory.systemTemp.createTemp('octo_playback_db');
    await databaseFactory.setDatabasesPath(dbDir.path);
    registerFallbackValue(_owned);
    registerFallbackValue(const SearchQuery(term: ''));
    registerFallbackValue(StreamTargetProfile.download(isAndroid: false));
    registerFallbackValue(
      const PlaybackReport(itemId: 'fallback', playSessionId: 'fallback'),
    );
  });

  setUp(() async {
    // The test binding refuses HTTP; the endpoint here is on loopback.
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    deviceId = 'test-device';
    final dir = await getDatabasesPath();
    await databaseFactory.deleteDatabase(join(dir, 'downloads.db'));

    octo = await FakeOcto.start();
    octo.songSearches['Harbor Static Ground Loop'] = [
      octoSong('octo-2', 'Ground Loop'),
    ];
    target = _RecordingTarget();
    client = _MockMediaServerClient();
    libraryDown = false;
    library = [
      _owned.copyWith(
        artists: const [ArtistRef(id: 'ar', name: 'Harbor Static')],
      ),
    ];
    when(() => client.searchSongs(any())).thenAnswer((call) async {
      if (libraryDown) throw const SocketException('down');
      final term = (call.positionalArguments.single as SearchQuery).term;
      return LibraryPage(
        items: [
          for (final song in library)
            if (term.startsWith(song.name) || term == song.albumName) song,
        ],
      );
    });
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
  });

  tearDown(() => octo.close());

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        localPlaybackTargetProvider.overrideWithValue(target),
        playingElsewhereProvider.overrideWithValue(false),
        mediaServerClientProvider.overrideWith((_) => client),
        isOfflineProvider.overrideWithValue(false),
        currentUserProvider.overrideWith(
          (_) => const User(userId: 'listener', token: 'tokenvalue:saltvalue'),
        ),
        currentServerIdProvider.overrideWith((_) => 'server'),
        currentServerTypeProvider.overrideWith((_) => ServerType.subsonic),
        secureStorageProvider.overrideWithValue(const FlutterSecureStorage()),
        octoPacingProvider.overrideWithValue(
          (gap: Duration.zero, retryWait: Duration.zero),
        ),
        octoClientFactoryProvider.overrideWithValue(
          (url, credentials) =>
              OctoClient(baseUrl: octo.base, credentials: credentials),
        ),
        catalogAlbumProvider((
          source: 'catalog',
          id: '7',
        )).overrideWith((_) => _detail),
      ],
    );
    addTearDown(() async {
      await container.read(playbackProvider.notifier).clear();
      container.dispose();
    });
    return container;
  }

  /// The album as Octo lists it, holding the one track the library lacks.
  void serveAlbum() {
    const listing = {
      'id': 'al-1',
      'name': 'Wireframe',
      'artist': 'Harbor Static',
    };
    octo.albumSearches['Harbor Static Wireframe'] = [
      {...listing, 'songCount': 2},
    ];
    octo.albums['al-1'] = {
      ...listing,
      'song': [octoSong('octo-2', 'Ground Loop', track: 2)],
    };
  }

  Future<bool> enable(ProviderContainer container, {String? password}) async {
    final notifier = container.read(octoProvider.notifier);
    await notifier.ready;
    return notifier.save(
      enabled: true,
      url: 'https://media.example.com/',
      password: password,
    );
  }

  test('- unticked, nothing is asked of Octo', () async {
    final app = container();
    await app.read(octoProvider.notifier).ready;

    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);

    expect(app.read(octoProvider).status, OctoStatus.off);
    expect(octo.calls, isEmpty);
    expect(target.tracks, isEmpty);
    verifyNever(() => client.searchSongs(any()));
  });

  test('- an endpoint without the plugin is not enabled', () async {
    octo.extensions = [];
    final app = container();

    expect(await enable(app), isFalse);

    expect(app.read(octoProvider).status, OctoStatus.unavailable);
    expect(app.read(octoProvider).enabled, isTrue);
    expect(app.read(octoProvider).error, 'Octo endpoint unavailable');
    expect(app.read(octoProvider.notifier).session, isNull);
    verifyZeroInteractions(client);
  });

  test('- a refused login asks for the password', () async {
    octo.rejectLogin = true;
    final app = container();

    expect(await enable(app), isFalse);

    expect(app.read(octoProvider).status, OctoStatus.needsPassword);
    expect(octo.count('ping'), 1);
  });

  test('- only the token and salt are kept, in secure storage', () async {
    final app = container();

    expect(await enable(app, password: 'hunter2'), isTrue);

    final prefs = await SharedPreferences.getInstance();
    final plain = [for (final key in prefs.getKeys()) '${prefs.get(key)}'];
    final secure = await const FlutterSecureStorage().readAll();
    expect('$secure', isNot(contains('hunter2')));
    expect('$plain', isNot(contains('hunter2')));
    final token = octo.queries.first.queryParameters['t']!;
    expect('$secure', contains(token));
    expect('$plain', isNot(contains(token)));
    expect(prefs.getString('octo_url.server|listener'), isNotNull);
  });

  test('- owned tracks stay on the server, missing ones use Octo', () async {
    final app = container();
    await enable(app);

    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);
    await pumpEventQueue();

    final queue = app.read(playbackProvider);
    expect(queue.songs.map((s) => s.id), ['navidrome-1', 'octo-2']);
    expect(queue.songs.map((s) => s.octoExternal), [false, true]);
    expect(queue.currentMediaIndex, 1);
    expect(target.tracks.first.uri.host, 'server');
    expect(target.tracks.last.uri.host, '127.0.0.1');
    expect(target.tracks.last.extras[externalTrackExtra], isTrue);

    // No Octo ID reaches the media server.
    final sources = verify(
      () => client.resolveStreamSource(
        captureAny(),
        playSessionId: any(named: 'playSessionId'),
        target: any(named: 'target'),
      ),
    ).captured;
    expect(sources.map((s) => (s as LibraryItem).id), ['navidrome-1']);
    final external = queue.songs.last;
    final controls = app.read(barControlsProvider);
    expect(await controls.rate(external, 5), isFalse);
    verifyNever(() => client.reportPlaybackStarted(any()));
    verifyNever(
      () => client.setFavorite(any(), favorite: any(named: 'favorite')),
    );
    verifyNever(() => client.setRating(any(), any()));
  });

  test('- a saved external track plays again after a restart', () async {
    final first = container();
    await enable(first);
    await first
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);
    await pumpEventQueue();
    final checks = octo.count('ping');

    target = _RecordingTarget();
    final second = container();
    expect(await second.read(playbackProvider.notifier).tryRestore(), isTrue);
    await pumpEventQueue();

    final queue = second.read(playbackProvider);
    expect(queue.songs.map((s) => s.id), ['navidrome-1', 'octo-2']);
    expect(queue.songs.last.octoExternal, isTrue);
    expect(target.tracks.last.uri.host, '127.0.0.1');
    expect(octo.count('ping'), checks, reason: 'the check is remembered');
  });

  group('popular tracks', () {
    const artist = LibraryItem(
      id: 'ar',
      name: 'Harbor Static',
      kind: ItemKind.artist,
    );
    late List<PopularTrack> tracks;
    late Map<String, Completer<void>> lookups;

    setUp(() {
      library.clear();
      lookups = {};
      tracks = [
        for (final title in ['One', 'Two', 'Three', 'Four', 'Five'])
          PopularTrack(
            top: CatalogTopTrack(
              track: CatalogTrack(
                source: 'deezer',
                id: title,
                title: title,
                duration: const Duration(minutes: 3),
              ),
              album: CatalogAlbum(
                source: 'deezer',
                id: 'al-$title',
                title: 'Single $title',
                artistName: 'Harbor Static',
                releaseType: CatalogReleaseType.single,
              ),
            ),
          ),
      ];
      for (final track in tracks) {
        final title = track.top!.track.title;
        octo.songSearches['Harbor Static $title'] = [
          octoSong(title, title, album: 'Single $title'),
        ];
      }
      // Each lookup waits until the test lets it through.
      when(() => client.searchSongs(any())).thenAnswer((call) async {
        final term = (call.positionalArguments.single as SearchQuery).term;
        for (final MapEntry(:key, :value) in lookups.entries) {
          if (term.startsWith('$key ')) await value.future;
        }
        return const LibraryPage(items: []);
      });
    });

    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 200 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(done(), isTrue);
    }

    List<String> queue(ProviderContainer app) => [
      for (final song in app.read(playbackProvider).songs) song.id,
    ];
    String playing(ProviderContainer app) {
      final state = app.read(playbackProvider);
      return state.songs[state.currentMediaIndex!].id;
    }

    test('- queue the neighbours first and keep the order', () async {
      lookups['Five'] = Completer();
      final app = container();
      await enable(app);
      final done = app
          .read(popularPlaybackProvider.notifier)
          .play(artist, tracks, 2);

      await until(() => queue(app).length == 3);
      expect(queue(app), ['Two', 'Three', 'Four']);
      expect(playing(app), 'Three');

      lookups['Five']!.complete();
      await done;
      expect(queue(app), ['One', 'Two', 'Three', 'Four', 'Five']);
      expect(target.tracks.map((t) => t.itemId), queue(app));
      expect(playing(app), 'Three');
    });

    for (final (forward, title) in [(true, 'Four'), (false, 'Two')]) {
      test('- a skip to $title waits until it is found', () async {
        lookups[title] = Completer();
        final app = container();
        await enable(app);
        final playback = app.read(playbackProvider.notifier);
        final done = app
            .read(popularPlaybackProvider.notifier)
            .play(artist, tracks, 2);
        await until(() => target.loads.isNotEmpty);
        await pumpEventQueue();

        // What the notification and the home-screen widget ask first.
        expect(playback.skipOnceFilled(forward: forward), isTrue);
        expect(playing(app), 'Three');

        lookups[title]!.complete();
        await done;
        await pumpEventQueue();
        expect(playing(app), title);
        expect(queue(app), ['One', 'Two', 'Three', 'Four', 'Five']);
        expect(playback.skipOnceFilled(forward: forward), isFalse);
      });
    }

    test('- "previous" on the first track does not wait', () async {
      lookups['Two'] = Completer();
      final app = container();
      await enable(app);
      final done = app
          .read(popularPlaybackProvider.notifier)
          .play(artist, tracks, 0);
      await until(() => target.loads.isNotEmpty);
      await pumpEventQueue();

      final playback = app.read(playbackProvider.notifier);
      expect(playback.skipOnceFilled(forward: false), isFalse);
      lookups['Two']!.complete();
      await done;
      expect(playing(app), 'One');
    });

    test(
      '- the page looks their albums up ahead, so a tap asks nothing',
      () async {
        for (final track in tracks) {
          final title = track.top!.track.title;
          final listing = <String, Object>{
            'id': 'ext-deezer-album-al-$title',
            'name': 'Single $title',
            'artist': 'Harbor Static',
          };
          octo.albums['ext-deezer-album-al-$title'] = {
            ...listing,
            'song': [octoSong('alb-$title-1', title, album: 'Single $title')],
          };
        }
        final app = container();
        await enable(app);
        await app
            .read(popularPlaybackProvider.notifier)
            .prepare(tracks, () => false);
        expect(octo.count('search3'), 0);
        expect(octo.count('getAlbum'), 5);

        await app
            .read(popularPlaybackProvider.notifier)
            .play(artist, tracks, 0);
        expect(octo.count('search3'), 0);
        expect(octo.count('getAlbum'), 5);
        expect(queue(app), [for (final t in tracks) 'alb-${t.title}-1']);
      },
    );

    test('- before the library is read, its own songs are left out', () async {
      when(() => client.searchSongs(any())).thenAnswer((call) async {
        final term = (call.positionalArguments.single as SearchQuery).term;
        if (term.startsWith('Three')) throw const SocketException('down');
        return LibraryPage(
          items: [
            if (term.startsWith('One '))
              const LibraryItem(
                id: 'navidrome-one',
                name: 'One',
                kind: ItemKind.song,
                albumName: 'Single One',
                artists: [ArtistRef(id: 'ar', name: 'Harbor Static')],
                duration: Duration(minutes: 3),
              ),
          ],
        );
      });
      final app = container();
      await enable(app);
      await app
          .read(popularPlaybackProvider.notifier)
          .prepare(tracks, () => false, matched: false);
      expect(
        [
          for (final uri in octo.queries)
            if (uri.path.endsWith('getAlbum')) uri.queryParameters['id'],
        ],
        [
          for (final title in ['Two', 'Four', 'Five'])
            'ext-deezer-album-al-$title',
        ],
        reason: 'One is owned, Three could not be checked',
      );
    });

    test('- nothing is looked up ahead once the page is closed', () async {
      final app = container();
      await enable(app);
      await app
          .read(popularPlaybackProvider.notifier)
          .prepare(tracks, () => true);
      expect(octo.count('search3'), 0);
    });

    test('- turning shuffle off restores their order', () async {
      final app = container();
      await enable(app);
      final playback = app.read(playbackProvider.notifier)
        ..adoptShuffle(enabled: true);
      await app.read(popularPlaybackProvider.notifier).play(artist, tracks, 2);
      expect(queue(app).first, 'Three');
      expect(queue(app).toSet(), hasLength(5));

      final saved = await PlaybackStorage().load('server');
      expect(saved!.unshuffledOrder, ['One', 'Two', 'Three', 'Four', 'Five']);
      expect(playback.state.shuffleEnabled, isTrue);
    });

    test('- continues with popular tracks instead of Infinite Play', () async {
      when(
        () => client.getInstantMix(any(), limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => [
          for (var i = 1; i <= 5; i++)
            LibraryItem(
              id: 'ip-$i',
              name: 'Infinite $i',
              kind: ItemKind.song,
              duration: const Duration(minutes: 3),
            ),
        ],
      );
      final mixed = [
        PopularTrack(
          top: tracks.first.top,
          song: const LibraryItem(
            id: 'One',
            name: 'One',
            kind: ItemKind.song,
            albumName: 'Single One',
            duration: Duration(minutes: 3),
          ),
        ),
        ...tracks.skip(1),
      ];
      lookups['Two'] = Completer();

      final app = container()..listen(infinitePlayProvider, (_, _) {});
      await enable(app);
      final done = app
          .read(popularPlaybackProvider.notifier)
          .play(artist, mixed, 0);
      await until(() => target.loads.isNotEmpty);
      // Give InfinitePlayNotifier plenty of time to race if fill was not armed.
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      expect(queue(app), ['One']);
      expect(app.read(infinitePlayProvider), isEmpty);

      lookups['Two']!.complete();
      await done;
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      expect(queue(app), ['One', 'Two', 'Three', 'Four', 'Five']);
      expect(app.read(infinitePlayProvider), isEmpty);
      verifyNever(
        () => client.getInstantMix(any(), limit: any(named: 'limit')),
      );
    });

    test(
      '- fills popular tracks even when remote playback returns false asynchronously',
      () async {
        final mixed = [
          PopularTrack(
            top: tracks.first.top,
            song: const LibraryItem(
              id: 'One',
              name: 'One',
              kind: ItemKind.song,
              albumName: 'Single One',
              duration: Duration(minutes: 3),
            ),
          ),
          ...tracks.skip(1),
        ];
        final app = container()..listen(infinitePlayProvider, (_, _) {});
        await enable(app);
        app.read(playbackProvider.notifier).remote = _LocalFallbackRemote();

        await app
            .read(popularPlaybackProvider.notifier)
            .play(artist, mixed, 0);

        expect(queue(app), ['One', 'Two', 'Three', 'Four', 'Five']);
        expect(app.read(playbackProvider.notifier).isFillingQueue, isFalse);
      },
    );
  });

  test('- an unmatched track says it cannot be streamed', () async {
    octo.songSearches.clear();
    final app = container();
    await enable(app);

    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);

    expect(
      app.read(octoNoticeProvider)?.message,
      'This track is not available for streaming',
    );
    expect(target.tracks, isEmpty);
  });

  test('- the tapped track starts alone, the album follows', () async {
    final app = container();
    await enable(app);

    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);

    expect(target.loads, [1]);
    expect(app.read(playbackProvider).songs, hasLength(2));
    expect(app.read(playbackProvider).currentMediaIndex, 1);
    expect(target.tracks, hasLength(2));
  });

  test('- a library song Octo answers with plays from the server', () async {
    // Titled differently in the library, so only the ID gives it away.
    library.add(
      const LibraryItem(
        id: 'navidrome-2',
        name: 'Grounding',
        kind: ItemKind.song,
        albumName: 'Wireframe',
      ),
    );
    octo.songSearches['Harbor Static Ground Loop'] = [
      octoSong('navidrome-2', 'Ground Loop'),
    ];
    final app = container();
    await enable(app);

    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);

    final song = app.read(playbackProvider).songs.last;
    expect(song.id, 'navidrome-2');
    expect(song.octoExternal, isFalse);
    expect(target.tracks.last.uri.host, 'server');
  });

  test('- nothing is streamed when the library cannot be asked', () async {
    libraryDown = true;
    final app = container();
    await enable(app);

    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);

    expect(app.read(octoNoticeProvider)?.message, libraryCheckFailedMessage);
    expect(app.read(octoNoticeProvider)?.retry, isNotNull);
    expect(target.tracks, isEmpty);
  });

  test('- retry looks again for a track that was not found', () async {
    octo.songSearches.clear();
    final app = container();
    await enable(app);
    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);
    octo.songSearches['Harbor Static Ground Loop'] = [
      octoSong('octo-2', 'Ground Loop'),
    ];

    app.read(octoNoticeProvider)!.retry!();
    for (var i = 0; i < 100 && target.tracks.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(app.read(playbackProvider).songs.last.id, 'octo-2');
  });

  test('- a track can be queued next without playing it', () async {
    final app = container();
    await enable(app);
    final external = app.read(externalPlaybackProvider.notifier);
    await external.play(_detail, _detail.tracks.first);
    final before = app.read(playbackProvider).songs.length;

    await external.enqueue(_detail, _detail.tracks.last, playNext: true);

    final queue = app.read(playbackProvider);
    expect(queue.songs, hasLength(before + 1));
    expect(queue.songs[queue.currentMediaIndex! + 1].id, 'octo-2');
  });

  test('- the favourite of an external track is a star on Octo', () async {
    final app = container();
    await enable(app);
    await app
        .read(externalPlaybackProvider.notifier)
        .play(_detail, _detail.tracks.last);
    final controls = app.read(barControlsProvider);

    expect(
      await controls.toggleFavourite(app.read(playbackProvider).songs.last),
      isTrue,
    );

    expect(octo.count('star'), 1);
    expect(
      app.read(playbackProvider).songs.last.userData.isFavorite,
      isTrue,
    );
    verifyNever(
      () => client.setFavorite(any(), favorite: any(named: 'favorite')),
    );
  });

  test('- opening an album looks it up once and warms its streams', () async {
    library.clear();
    serveAlbum();
    octo.streams.add(FakeOcto.audio([1, 2, 3, 4]));
    final app = container();
    await enable(app);
    octo.calls.clear();

    final open = app.listen(
      preparedAlbumProvider((source: 'catalog', id: '7')),
      (_, _) {},
    );
    await app.read(
      preparedAlbumProvider((source: 'catalog', id: '7')).future,
    );
    open.close();

    // The warm runs in the background: give it a moment to reach Octo.
    for (var i = 0; i < 200 && octo.count('stream') == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    expect(octo.calls, ['search3', 'getAlbum', 'stream']);
    expect(octo.streamRanges, ['bytes=0-0']);
  });

  testWidgets('- an external track offers what a library track does', (
    tester,
  ) async {
    late List<ContextMenuEntry> entries;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [
            DefaultWidgetsLocalizations.delegate,
            DefaultMaterialLocalizations.delegate,
            S.delegate,
          ],
          home: Consumer(
            builder: (context, ref, _) {
              entries = [
                for (final action in contextMenuActions(
                  context,
                  ref,
                  const LibraryItem(
                    id: 'octo-2',
                    name: 'Ground Loop',
                    kind: ItemKind.song,
                    artists: [ArtistRef(id: '', name: 'Harbor Static')],
                    externalAlbum: {'source': 'catalog', 'id': '7'},
                    octoExternal: true,
                  ),
                  scope: ContextMenuScope.browse,
                  onLike: (_) async {},
                ))
                  action.entry,
              ];
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(entries, [
      ContextMenuEntry.addToLibrary,
      ContextMenuEntry.like,
      ContextMenuEntry.playNext,
      ContextMenuEntry.addToPlaylist,
      ContextMenuEntry.download,
      ContextMenuEntry.addToQueue,
      ContextMenuEntry.goToAlbum,
      ContextMenuEntry.goToArtist,
      ContextMenuEntry.aboutFile,
    ]);
  });

  test('- a downloaded external track plays from its file', () async {
    final root = await Directory.systemTemp.createTemp('octo_downloads');
    DownloadPaths.root = root.path;
    addTearDown(() {
      DownloadPaths.root = null;
      return root.delete(recursive: true);
    });
    octo.streams.add(FakeOcto.audio([1, 2, 3, 4]));
    final app = container();
    await enable(app);
    final external = app.read(externalPlaybackProvider.notifier);
    final song = (await external.itemFor(_detail, _detail.tracks.last))!;

    await app.read(downloadManagerProvider).downloadSong(song);

    final stored = await app
        .read(downloadDatabaseProvider)
        .getDownloadedSongs();
    expect(stored.map((s) => s.item.id), ['octo-2']);
    final path = await app
        .read(downloadDatabaseProvider)
        .getDownloadedSongPath('octo-2');
    expect(path, endsWith('.ogg'));
    expect(File(path!).readAsBytesSync(), [1, 2, 3, 4]);
    expect(octo.count('download'), 1);

    await app.read(playbackProvider.notifier).play(song, [song], song);
    expect(target.tracks.single.uri.scheme, 'file');
    verifyNever(
      () => client.resolveStreamSource(
        any(),
        playSessionId: any(named: 'playSessionId'),
        target: any(named: 'target'),
      ),
    );
  });

  test('- an album page knows what each track is downloaded as', () async {
    final app = container();
    await enable(app);
    await app
        .read(externalPlaybackProvider.notifier)
        .itemFor(_detail, _detail.tracks.last);
    const key = (source: 'catalog', id: '7');
    final open = app.listen(catalogTrackIdsProvider(key), (_, _) {});
    await app.read(ownedTracksProvider(key).future);

    final ids = await app.read(catalogTrackIdsProvider(key).future);
    open.close();

    expect(ids.values, ['navidrome-1', 'octo-2']);
  });

  test('- a track the library has costs Octo nothing', () async {
    final app = container();
    await enable(app);
    octo.calls.clear();

    final song = await app
        .read(externalPlaybackProvider.notifier)
        .itemFor(_detail, _detail.tracks.first);

    expect(song!.id, 'navidrome-1');
    expect(octo.calls, isEmpty);
  });

  test('- an album is copied to the library through Octo', () async {
    serveAlbum();
    final app = container();
    await enable(app);
    final external = app.read(externalPlaybackProvider.notifier);
    final songs = await external.albumItems(_detail);
    expect(songs.map((s) => s.id), ['navidrome-1', 'octo-2']);
    final library = app.read(externalLibraryProvider);

    expect(await library.addAlbum(_detail, songs), isTrue);
    expect(await library.addToPlaylist('list-1', songs.last), isTrue);

    final star = octo.queries.lastWhere((u) => u.path.endsWith('star'));
    expect(star.queryParameters['albumId'], 'al-1');
    final update = octo.queries.last.queryParameters;
    expect(update['playlistId'], 'list-1');
    expect(update['songIdToAdd'], 'octo-2');
  });

  test('- credentials are blanked in the device log', () {
    final line = DeviceLog.redactCredentials(
      'GET https://media.example.com/rest/stream?u=me&t=abc&s=def&id=x failed',
    );

    expect(line, isNot(contains('abc')));
    expect(line, isNot(contains('def')));
    expect(line, isNot(contains('u=me')));
    expect(line, contains('id=x'));
  });
}
