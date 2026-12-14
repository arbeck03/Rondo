import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playback_report.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' hide equals;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../core/octo/fake_octo.dart';

class _RecordingTarget implements PlaybackTarget {
  final _controller = StreamController<TargetPlaybackState>.broadcast();
  var tracks = <TargetTrack>[];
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
    this.tracks = tracks;
    _state = TargetPlaybackState(
      status: autoPlay ? PlaybackStatus.playing : PlaybackStatus.paused,
      position: initialPosition,
      currentIndex: initialIndex,
    );
    _controller.add(_state);
  }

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
    when(() => client.searchSongs(any())).thenAnswer((call) async {
      final query = call.positionalArguments.single as SearchQuery;
      return LibraryPage(
        items: [
          if (query.term.startsWith('Signal Path'))
            _owned.copyWith(
              artists: const [ArtistRef(id: 'ar', name: 'Harbor Static')],
            ),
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
        mediaServerClientProvider.overrideWith((_) => client),
        isOfflineProvider.overrideWithValue(false),
        currentUserProvider.overrideWith(
          (_) => const User(userId: 'listener', token: 'tokenvalue:saltvalue'),
        ),
        currentServerIdProvider.overrideWith((_) => 'server'),
        currentServerTypeProvider.overrideWith((_) => ServerType.subsonic),
        secureStorageProvider.overrideWithValue(const FlutterSecureStorage()),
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
    expect(await controls.toggleFavourite(external), isFalse);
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
