import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_import_watcher.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:optional_features/lidarr.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _MemoryStorage extends Mock implements FlutterSecureStorage {
  final values = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values.remove(key);
}

class _FakeLidarr extends LidarrClient {
  _FakeLidarr({this.reject = false})
    : super(baseUrl: 'https://lidarr.example', apiKey: 'k');

  final bool reject;
  final byId = <int, LidarrAlbum?>{};
  final asked = <int>[];

  @override
  Future<LidarrSystem> status() async {
    if (reject) {
      throw const LidarrException(
        'Lidarr refused the API key',
        statusCode: 401,
      );
    }
    return const LidarrSystem(version: '3.1.6', appName: 'Lidarr');
  }

  @override
  Future<LidarrAlbum?> album(int id) async {
    asked.add(id);
    return byId[id];
  }
}

/// Answers lookups by MusicBrainz id and records every request.
class _LookupLidarr extends LidarrClient {
  _LookupLidarr({this.library = const []})
    : super(baseUrl: 'https://lidarr.example', apiKey: 'k');

  final List<LidarrArtist> library;
  final calls = <String>[];

  @override
  Future<LidarrAlbum?> lookupAlbum(String releaseGroupId) async {
    calls.add('lookupAlbum $releaseGroupId');
    return LidarrAlbum(foreignAlbumId: releaseGroupId, title: 'Nevermind');
  }

  @override
  Future<LidarrArtist?> lookupArtist(String mbid) async {
    calls.add('lookupArtist $mbid');
    return LidarrArtist(foreignArtistId: mbid, name: 'Nirvana');
  }

  @override
  Future<List<LidarrArtist>> searchArtists(String term) async {
    calls.add('searchArtists $term');
    return const [];
  }

  @override
  Future<LidarrAlbum?> albumByReleaseGroup(String releaseGroupId) async {
    calls.add('albumByReleaseGroup $releaseGroupId');
    return null;
  }

  @override
  Future<List<LidarrArtist>> artists() async => library;
}

/// Answers for an artist added whole and keeps what was sent.
class _WholeArtist extends _FakeLidarr {
  final byArtist = <int, List<LidarrAlbum>>{};
  final waiting = <LidarrQueueItem>[];
  var queueFails = false;
  Map<String, Object?>? added;

  @override
  Future<List<LidarrAlbum>> albums({
    int? artistId,
    String? foreignAlbumId,
  }) async => byArtist[artistId] ?? const [];

  @override
  Future<List<LidarrQueueItem>> queue({
    List<int> artistIds = const [],
  }) async {
    if (queueFails) throw const LidarrException('no answer');
    return waiting;
  }

  @override
  Future<LidarrArtist> addArtist(
    LidarrArtist artist, {
    required LidarrAddDefaults defaults,
    bool search = true,
    String monitor = LidarrClient.monitorAll,
    bool? watch,
  }) async {
    added = {'monitor': monitor, 'watch': watch};
    return LidarrArtist(foreignArtistId: 'a', name: artist.name, id: 7);
  }
}

class _FakeSignIn extends LidarrSignIn {
  final logins = <(String, String, String)>[];

  @override
  Future<String> apiKey({
    required String url,
    required String username,
    required String password,
  }) async {
    logins.add((url, username, password));
    if (password != 'right') {
      throw const LidarrException(
        'Lidarr refused this username or password',
        statusCode: 401,
      );
    }
    return 'key-from-login';
  }
}

LidarrAlbum _album(int id, {required bool downloaded}) => LidarrAlbum(
  id: id,
  foreignAlbumId: 'rg-$id',
  title: 'Album $id',
  trackCount: 10,
  trackFileCount: downloaded ? 10 : 0,
  percentOfTracks: downloaded ? 100 : 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MemoryStorage storage;
  late _FakeSignIn signIn;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = _MemoryStorage();
    signIn = _FakeSignIn();
  });

  ProviderContainer build({String? user = 'alice', bool reject = false}) {
    final container = createProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        lidarrAccountProvider.overrideWith(
          (ref) => LidarrAccountNotifier(
            ref,
            userId: ref.watch(
              currentUserProvider.select((user) => user?.userId),
            ),
            signIn: signIn,
            clientFor: (url, key) => _FakeLidarr(reject: reject),
          ),
        ),
      ],
    );
    if (user != null) {
      container.read(currentUserProvider.notifier).state = User(
        userId: user,
        token: 't',
      );
    }
    return container;
  }

  Future<LidarrAccount> settled(ProviderContainer container) async {
    container.read(lidarrAccountProvider);
    await container.read(sharedPreferencesProvider.future);
    await pumpEventQueue();
    return container.read(lidarrAccountProvider);
  }

  group('account', () {
    test('nothing stored means disconnected', () async {
      expect(
        (await settled(build())).status,
        LidarrStatus.disconnected,
      );
    });

    test('connect stores address and key under the user', () async {
      final container = build();
      await settled(container);

      final ok = await container
          .read(lidarrAccountProvider.notifier)
          .connect('lidarr.example/', ' key ');

      expect(ok, isTrue);
      final account = container.read(lidarrAccountProvider);
      expect(account.isConnected, isTrue);
      expect(account.url, 'https://lidarr.example');
      expect(account.version, '3.1.6');
      expect(
        storage.values[LidarrAccountNotifier.storageKey('alice')],
        '{"url":"https://lidarr.example","apiKey":"key"}',
      );
    });

    test('each user has their own Lidarr', () async {
      storage.values[LidarrAccountNotifier.storageKey('alice')] =
          '{"url":"https://a.example","apiKey":"ka"}';
      final container = build();
      expect((await settled(container)).url, 'https://a.example');

      container.read(currentUserProvider.notifier).state = const User(
        userId: 'bob',
        token: 't',
      );
      expect((await settled(container)).status, LidarrStatus.disconnected);

      container.read(currentUserProvider.notifier).state = const User(
        userId: 'alice',
        token: 't',
      );
      expect((await settled(container)).isConnected, isTrue);
    });

    test('without a signed-in user nothing connects', () async {
      final container = build(user: null);
      await settled(container);

      final ok = await container
          .read(lidarrAccountProvider.notifier)
          .connect('lidarr.example', 'key');

      expect(ok, isFalse);
      expect(storage.values, isEmpty);
    });

    test('a device-wide key from before moves to the user', () async {
      SharedPreferences.setMockInitialValues({
        'app_settings': jsonEncode({
          AppSetting.lidarrUrl.key: 'https://old.example',
        }),
      });
      storage.values[LidarrAccountNotifier.legacyApiKeyKey] = 'old-key';
      final container = build();

      final account = await settled(container);

      expect(account.isConnected, isTrue);
      expect(account.url, 'https://old.example');
      expect(storage.values.containsKey('lidarr_api_key'), isFalse);
      expect(
        storage.values[LidarrAccountNotifier.storageKey('alice')],
        contains('old-key'),
      );
      expect(
        container
            .read(appSettingsProvider.notifier)
            .valueOf(AppSetting.lidarrUrl),
        isEmpty,
      );
    });

    test('a refused key is reported and not stored', () async {
      final container = build(reject: true);
      await settled(container);

      final ok = await container
          .read(lidarrAccountProvider.notifier)
          .connect('lidarr.example', 'bad');

      expect(ok, isFalse);
      expect(container.read(lidarrAccountProvider).error, contains('refused'));
      expect(storage.values, isEmpty);
    });

    test('sign in reads the key and keeps only the key', () async {
      final container = build();
      await settled(container);

      final ok = await container
          .read(lidarrAccountProvider.notifier)
          .connectWithLogin('lidarr.example', ' admin ', 'right');

      expect(ok, isTrue);
      expect(signIn.logins.single, (
        'https://lidarr.example',
        'admin',
        'right',
      ));
      expect(container.read(lidarrAccountProvider).apiKey, 'key-from-login');
      expect(storage.values.values.join(), isNot(contains('right')));
    });

    test('a wrong password is reported', () async {
      final container = build();
      await settled(container);

      final ok = await container
          .read(lidarrAccountProvider.notifier)
          .connectWithLogin('lidarr.example', 'admin', 'wrong');

      expect(ok, isFalse);
      expect(
        container.read(lidarrAccountProvider).error,
        'Lidarr refused this username or password',
      );
    });

    test('disconnect forgets only this user', () async {
      storage.values[LidarrAccountNotifier.storageKey('alice')] =
          '{"url":"https://a.example","apiKey":"ka"}';
      storage.values[LidarrAccountNotifier.storageKey('bob')] =
          '{"url":"https://b.example","apiKey":"kb"}';
      final container = build();
      await settled(container);

      await container.read(lidarrAccountProvider.notifier).disconnect();

      expect(storage.values.keys, [LidarrAccountNotifier.storageKey('bob')]);
    });
  });

  group('Add to Lidarr visibility', () {
    test('without a Lidarr the buttons lead to connecting one', () async {
      final container = build();
      await settled(container);

      expect(container.read(lidarrAddVisibleProvider), isTrue);
    });

    test('connected: the buttons', () async {
      final container = build();
      await settled(container);
      await container
          .read(lidarrAccountProvider.notifier)
          .connect('lidarr.example', 'key');

      expect(container.read(lidarrAddVisibleProvider), isTrue);
    });

    test('hiding the buttons', () async {
      final container = build();
      await settled(container);
      container
          .read(appSettingsProvider.notifier)
          .setEnabled(AppSetting.lidarrHideAddButton, value: true);

      expect(container.read(lidarrAddVisibleProvider), isFalse);
    });
  });

  group('import watcher', () {
    late _FakeLidarr lidarr;
    late int scans;

    (ProviderContainer, LidarrImportWatcher) watcher({bool connected = true}) {
      lidarr = _FakeLidarr();
      scans = 0;
      final container = createProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
          lidarrClientProvider.overrideWithValue(connected ? lidarr : null),
          lidarrImportWatcherProvider.overrideWith((ref) {
            final watcher = LidarrImportWatcher(
              ref,
              interval: const Duration(hours: 1),
              settleDelay: const Duration(hours: 1),
              scanLibrary: () async => scans++,
            );
            ref.onDispose(watcher.dispose);
            return watcher;
          }),
        ],
      );
      return (container, container.read(lidarrImportWatcherProvider));
    }

    test('keeps waiting while the album is still downloading', () async {
      final (_, watch) = watcher();
      lidarr.byId[5] = _album(5, downloaded: false);

      watch.watch(5);
      await watch.poll();

      expect(watch.pending, {5});
      expect(scans, 0);
    });

    test('an imported album starts one scan and stops the watch', () async {
      final (_, watch) = watcher();
      lidarr.byId[5] = _album(5, downloaded: true);
      lidarr.byId[6] = _album(6, downloaded: true);

      watch
        ..watch(5)
        ..watch(6);
      await watch.poll();

      expect(watch.pending, isEmpty);
      expect(scans, 1);

      await watch.poll();
      expect(lidarr.asked, [5, 6]);
    });

    test('an album deleted in Lidarr is dropped', () async {
      final (_, watch) = watcher();

      watch.watch(9);
      await watch.poll();

      expect(watch.pending, isEmpty);
    });

    test('disconnecting Lidarr drops everything', () async {
      final (_, watch) = watcher(connected: false);

      watch.watch(5);
      await watch.poll();

      expect(watch.pending, isEmpty);
      expect(scans, 0);
    });
  });

  group('on the way', () {
    late _WholeArtist lidarr;
    const album = CatalogAlbum(
      source: 'deezer',
      id: '1',
      title: 'Wireframe',
      artistName: 'Harbor Static',
      releaseType: CatalogReleaseType.album,
    );

    ProviderContainer container() => createProviderContainer(
      overrides: [
        lidarrClientProvider.overrideWithValue(lidarr),
        catalogSourcesProvider.overrideWithValue(const []),
        lidarrImportWatcherProvider.overrideWith((ref) {
          final watcher = LidarrImportWatcher(
            ref,
            interval: const Duration(hours: 1),
            settleDelay: const Duration(hours: 1),
            scanLibrary: () async {},
          );
          ref.onDispose(watcher.dispose);
          return watcher;
        }),
      ],
    );

    Future<ProviderContainer> ready() async {
      final it = container();
      await it.read(sharedPreferencesProvider.future);
      return it;
    }

    setUp(() => lidarr = _WholeArtist());

    test('an album goes from asked to the library, and is kept', () async {
      final first = await ready();
      first.read(onTheWayProvider.notifier).remember(album);
      expect(first.read(isRememberedProvider(album.key)), isTrue);

      first.read(lidarrAdderProvider).follow(5, album);
      // Asked for, so no longer only remembered.
      expect(first.read(onTheWayProvider).remembered, isEmpty);
      final watcher = first.read(lidarrImportWatcherProvider);
      lidarr.byId[5] = _album(5, downloaded: false);

      WayStage stage() => first.read(onTheWayProvider).requests.single.stage;
      await watcher.poll();
      expect(stage(), WayStage.asked);

      lidarr.waiting.add(
        LidarrQueueItem.fromJson(const {
          'id': 1,
          'albumId': 5,
          'size': 100,
          'sizeleft': 36,
          'timeleft': '00:04:12',
        }),
      );
      await watcher.poll();
      expect(stage(), WayStage.downloading);
      final queued = first.read(onTheWayProgressProvider)[5]!;
      expect(queued.progress, closeTo(0.64, 0.001));
      expect(queued.timeLeft, const Duration(minutes: 4, seconds: 12));

      // No answer about the queue says nothing about the album.
      lidarr.queueFails = true;
      await watcher.poll();
      expect(stage(), WayStage.downloading);

      // The app starts again: the list is still there and goes on.
      final second = await ready();
      expect(second.read(onTheWayProvider).waiting, hasLength(1));
      lidarr.byId[5] = _album(5, downloaded: true);
      second.read(onTheWayResumeProvider);
      await pumpEventQueue();
      final arrived = second.read(onTheWayProvider).requests.single;
      expect(arrived.stage, WayStage.arrived);
      expect(arrived.arrivedAt, isNotNull);
      expect(arrived.catalog?.title, 'Wireframe');
      expect(second.read(lidarrImportWatcherProvider).pending, isEmpty);
    });

    test('an artist asked for whole becomes their albums', () async {
      final it = await ready();
      await it
          .read(lidarrAdderProvider)
          .addArtist(
            const LidarrArtist(foreignArtistId: 'a', name: 'Harbor Static'),
            defaults: const LidarrAddDefaults(
              rootFolderPath: '/music',
              qualityProfileId: 1,
              metadataProfileId: 1,
            ),
            search: true,
            everything: true,
            watch: false,
          );
      expect(lidarr.added, {'monitor': 'all', 'watch': false});

      // Lidarr hasn't listed them yet.
      final watcher = it.read(lidarrImportWatcherProvider);
      await watcher.poll();
      expect(it.read(onTheWayProvider).artists, hasLength(1));

      lidarr.byArtist[7] = [
        for (final (id, year) in [(1, 2018), (2, 2025)])
          LidarrAlbum(
            id: id,
            foreignAlbumId: '$id',
            title: 'Album $id',
            monitored: true,
            releaseDate: DateTime(year),
          ),
      ];
      lidarr.byId.addAll({
        for (final album in lidarr.byArtist[7]!) album.id: album,
      });
      await watcher.poll();
      final list = it.read(onTheWayProvider);
      expect(list.artists, isEmpty);
      expect(
        [for (final album in list.requests) album.title],
        ['Album 2', 'Album 1'],
      );
      expect(watcher.pending, {1, 2});
    });

    test('each user has their own list, and arrivals leave it', () async {
      final it = await ready();
      it.read(onTheWayProvider.notifier).remember(album);
      final prefs = await it.read(sharedPreferencesProvider.future);
      final key = prefs.getKeys().firstWhere(
        (key) => key.startsWith('on_the_way.'),
      );
      await prefs.setString(
        key,
        jsonEncode(
          OnTheWay(
            requests: [
              for (final days in [2, 9])
                WantedAlbum(
                  title: '$days days',
                  since: DateTime(2026),
                  lidarrId: days,
                  stage: WayStage.arrived,
                  arrivedAt: DateTime.now().subtract(Duration(days: days)),
                ),
            ],
          ).toJson(),
        ),
      );
      final again = await ready();
      expect(
        again.read(onTheWayProvider).requests.single.title,
        '2 days',
      );
    });
  });

  group('MusicBrainz ids', () {
    const usNirvana = '5b11f4ce-a62d-471e-81fc-a69a8278c7da';
    const ukNirvana = '9282c8b4-ca0b-4c6b-b7e3-4f7762dfc4d6';
    const nevermind = '1b022e01-4da6-387b-8658-8678046e4cef';

    ProviderContainer withLidarr(_LookupLidarr lidarr) =>
        createProviderContainer(
          overrides: [lidarrClientProvider.overrideWithValue(lidarr)],
        );

    test('a MusicBrainz album is looked up by its release group', () async {
      final lidarr = _LookupLidarr();
      final plan = await withLidarr(lidarr)
          .read(lidarrAdderProvider)
          .plan(
            const LidarrAlbumTarget(
              CatalogAlbum(
                source: 'musicbrainz',
                id: nevermind,
                title: 'Nevermind',
                releaseType: CatalogReleaseType.album,
                upc: '602527874609',
              ),
            ),
          );

      expect(plan.exact, isTrue);
      expect(lidarr.calls, ['lookupAlbum $nevermind']);
    });

    test('a MusicBrainz artist is looked up by id, not by name', () async {
      final lidarr = _LookupLidarr();
      final plan = await withLidarr(lidarr)
          .read(lidarrAdderProvider)
          .plan(
            const LidarrArtistTarget(
              CatalogArtist(
                source: 'musicbrainz',
                id: ukNirvana,
                name: 'Nirvana',
              ),
            ),
          );

      expect(plan.exact, isTrue);
      expect(plan.artists.single.foreignArtistId, ukNirvana);
      expect(lidarr.calls, ['lookupArtist $ukNirvana']);
    });

    test('one Nirvana in Lidarr does not mark the other as added', () async {
      final container = withLidarr(
        _LookupLidarr(
          library: const [
            LidarrArtist(foreignArtistId: usNirvana, name: 'Nirvana', id: 1),
          ],
        ),
      );

      final us = await container.read(
        lidarrArtistStatusProvider((
          name: 'Nirvana',
          musicBrainzId: usNirvana,
        )).future,
      );
      final uk = await container.read(
        lidarrArtistStatusProvider((
          name: 'Nirvana',
          musicBrainzId: ukNirvana,
        )).future,
      );

      expect(us?.state, LidarrEntityState.added);
      expect(uk?.state, LidarrEntityState.notAdded);
    });

    test('album status asks Lidarr for the release group directly', () async {
      final lidarr = _LookupLidarr();
      final status = await withLidarr(lidarr).read(
        lidarrAlbumStatusProvider((
          releaseGroupId: nevermind,
          upc: null,
          artistName: 'Nirvana',
        )).future,
      );

      expect(status?.state, LidarrEntityState.notAdded);
      expect(lidarr.calls, ['albumByReleaseGroup $nevermind']);
    });
  });
}
