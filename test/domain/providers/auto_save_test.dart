import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/resume_point_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _Client extends Mock implements MediaServerClient {}

class _Points extends Mock implements ResumePointDatabase {}

class _PlaybackNotifier extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  _PlaybackNotifier() : super(PlaybackState.initial());
}

class _Network extends NetworkTypeNotifier {
  _Network(NetworkType type) : super(hasCellular: false) {
    state = type;
  }

  void use(NetworkType type) => state = type;
}

/// Saves into the real database, without a server.
class _Manager extends Mock implements DownloadManager {
  _Manager(this.database, this.folder);

  final DownloadDatabase database;
  final Directory folder;
  final asked = <String>[];
  bool works = true;

  File file(String id) =>
      File('${folder.path}/$id.flac')..writeAsBytesSync(List.filled(10, 1));

  @override
  Future<void> downloadAlbum(LibraryItem album, List<LibraryItem> songs) async {
    asked.add(album.id);
    if (!works) return;
    for (final song in songs) {
      if (!await database.isSongDownloaded(song.id)) {
        await database.insertDownloadedSong(song, file: file(song.id));
      }
    }
    await database.insertDownloadedAlbum(
      album,
      files: [for (final song in songs) file(song.id)],
    );
  }

  @override
  Future<void> downloadSong(LibraryItem song) async {
    asked.add(song.id);
    await database.insertDownloadedSong(song, file: file(song.id));
  }

  @override
  Future<void> releaseAlbum(String albumId, Iterable<String> songIds) =>
      database.releaseAlbum(albumId, songIds);

  @override
  Future<void> cancelCollection(String id) async {}
}

LibraryItem _album(String id) =>
    LibraryItem(id: id, name: 'Album $id', kind: ItemKind.album);

LibraryItem _song(String album, int number) => LibraryItem(
  id: '$album-$number',
  name: 'Song $number',
  kind: ItemKind.song,
  indexNumber: number,
  albumId: album,
);

PackPlan _plan(List<String> ids, {int bytes = 100}) => PackPlan([
  for (final id in ids)
    (
      album: _album(id),
      length: const Duration(hours: 1),
      bytes: bytes,
      songs: 2,
    ),
], enough: true);

final _connection = StateProvider<ServerConnection>(
  (_) => ServerConnection.direct,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory folder;
  late DownloadDatabase database;
  late _Manager manager;
  late _Client client;
  late _Points points;
  late _Network network;
  late NetworkType type;
  late DateTime now;
  late int? free;
  late List<LibraryItem> middle;
  late List<LibraryItem> likedAlbums;
  late List<LibraryItem> likedSongs;

  setUpAll(() => registerFallbackValue(const LibraryQuery()));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    folder = await Directory.systemTemp.createTemp('auto_save');
    await databaseFactory.setDatabasesPath(folder.path);
    DownloadPaths.root = folder.path;
    database = DownloadDatabase(serverId: 'home');
    manager = _Manager(database, folder);
    client = _Client();
    points = _Points();
    type = NetworkType.wifi;
    now = DateTime(2026, 12, 24, 9);
    free = null;
    middle = [];
    likedAlbums = [];
    likedSongs = [];
    when(() => client.getItem(any(), kind: ItemKind.album)).thenAnswer(
      (call) async => _album(call.positionalArguments.first as String),
    );
    when(() => client.getSongs(any())).thenAnswer((call) async {
      final id = call.positionalArguments.first as String;
      return LibraryPage(items: [_song(id, 1), _song(id, 2)]);
    });
    when(
      () => client.getAlbums(any()),
    ).thenAnswer((_) async => LibraryPage(items: likedAlbums));
    when(
      () => client.getAllSongs(any()),
    ).thenAnswer((_) async => LibraryPage(items: likedSongs));
    when(() => client.capabilities).thenReturn(const MediaServerCapabilities());
    when(() => points.recent()).thenAnswer(
      (_) async => [
        for (final item in middle)
          (
            item: item,
            songIndex: 1,
            songCount: 2,
            songId: '${item.id}-2',
            songName: 'Song 2',
            position: const Duration(minutes: 1),
            updatedAt: now,
          ),
      ],
    );
  });

  tearDown(() async {
    DownloadPaths.root = null;
    await (await database.database).close();
    await folder.delete(recursive: true);
  });

  late ProviderContainer current;

  ProviderContainer create() {
    final container = ProviderContainer(
      overrides: [
        currentServerIdProvider.overrideWith((_) => 'home'),
        currentUserProvider.overrideWith(
          (_) => const User(userId: 'u', token: ''),
        ),
        serverConnectionProvider.overrideWith(
          (ref) => ref.watch(_connection),
        ),
        isOfflineProvider.overrideWith(
          (ref) => ref.watch(_connection) == ServerConnection.offline,
        ),
        manualOfflineProvider.overrideWith((_) => false),
        mediaServerClientProvider.overrideWith((_) => client),
        downloadDatabaseProvider.overrideWithValue(database),
        downloadManagerProvider.overrideWith((_) => manager),
        resumePointDatabaseProvider.overrideWithValue(points),
        playbackProvider.overrideWith((_) => _PlaybackNotifier()),
        clockProvider.overrideWithValue(() => now),
        phoneRoomReaderProvider.overrideWithValue(
          () async => free == null ? null : (free: free!, total: 1 << 40),
        ),
        networkTypeProvider.overrideWith((_) => network = _Network(type)),
      ],
    );
    addTearDown(container.dispose);
    current = container;
    container.listen(autoSaverProvider, (_, _) {});
    return container;
  }

  /// Until the saver has nothing to do any more.
  Future<void> settle() async {
    var quiet = 0;
    while (quiet < 10) {
      await Future<void>.delayed(const Duration(milliseconds: 15));
      quiet = current.read(autoSaverProvider.notifier).isRunning
          ? 0
          : quiet + 1;
    }
  }

  Future<Set<String>> albums() => database.albumIds();
  Future<bool> has(String id) => database.isSongDownloaded(id);

  test('a pack is saved and removed again, and nothing else', () async {
    // By hand: an album, and one song of an album the pack brings.
    await manager.downloadAlbum(_album('mine'), [_song('mine', 1)]);
    await manager.downloadSong(_song('a', 1));
    final container = create();
    final saver = container.read(autoSaverProvider.notifier);
    await saver.pack(
      _plan(['a', 'b']),
      kind: TripKind.flight,
      removeWhenHome: true,
    );
    expect(await albums(), {'mine', 'a', 'b'});
    expect(container.read(autoSaverProvider).working, isFalse);

    await saver.unpack();
    expect(await albums(), {'mine'});
    expect(await has('mine-1'), isTrue);
    expect(await has('a-1'), isTrue, reason: 'saved by hand before');
    expect(await has('a-2'), isFalse);
    expect(await has('b-1'), isFalse);
    expect(container.read(autoSaverProvider).trip, isNull);
  });

  test('songs a saved playlist needs stay when the pack goes', () async {
    final container = create();
    final saver = container.read(autoSaverProvider.notifier);
    await saver.pack(_plan(['a']), kind: TripKind.train, removeWhenHome: true);
    await database.insertDownloadedPlaylist(
      const LibraryItem(id: 'p', name: 'P', kind: ItemKind.playlist),
      songs: [_song('a', 2)],
      files: [manager.file('a-2')],
    );
    await saver.unpack();
    expect(await has('a-1'), isFalse);
    expect(await has('a-2'), isTrue);
  });

  test('goes on after a restart', () async {
    manager.works = false;
    final first = create();
    await first
        .read(autoSaverProvider.notifier)
        .pack(_plan(['a', 'b']), kind: TripKind.flight, removeWhenHome: true);
    expect(await albums(), isEmpty);
    first.dispose();

    manager.works = true;
    final second = create();
    await second.read(autoSaverProvider.notifier).ready;
    await settle();
    expect(await albums(), {'a', 'b'});
    expect(second.read(autoSaverProvider).trip?.kind, TripKind.flight);
    await second.read(autoSaverProvider.notifier).unpack();
    expect(await albums(), isEmpty);
  });

  test('waits for Wi-Fi unless mobile data is allowed', () async {
    type = NetworkType.cellular;
    final container = create();
    await container
        .read(autoSaverProvider.notifier)
        .pack(_plan(['a']), kind: TripKind.train, removeWhenHome: false);
    expect(manager.asked, isEmpty);
    expect(container.read(autoSaverProvider).halt, SaveHalt.noWifi);
    network.use(NetworkType.wifi);
    await settle();
    expect(await albums(), {'a'});
    expect(container.read(autoSaverProvider).halt, isNull);
  });

  test('pausing holds, going on saves', () async {
    type = NetworkType.cellular;
    final container = create();
    final saver = container.read(autoSaverProvider.notifier);
    await saver.pack(_plan(['a']), kind: TripKind.train, removeWhenHome: false);
    await saver.pause();
    network.use(NetworkType.wifi);
    await settle();
    expect(await albums(), isEmpty);
    expect(container.read(autoSaverProvider).halt, SaveHalt.paused);
    await saver.goOn();
    expect(await albums(), {'a'});
  });

  test('stops and says so when the phone is full', () async {
    free = AutoSaver.spare + 50;
    final container = create();
    await container
        .read(autoSaverProvider.notifier)
        .pack(_plan(['a']), kind: TripKind.train, removeWhenHome: false);
    await settle();
    expect(manager.asked, isEmpty);
    expect(container.read(autoSaverProvider).halt, SaveHalt.noRoom);
  });

  group('home again', () {
    Future<ProviderContainer> packed({bool remove = true}) async {
      final container = create();
      await container
          .read(autoSaverProvider.notifier)
          .pack(_plan(['a']), kind: TripKind.flight, removeWhenHome: remove);
      return container;
    }

    Future<void> trip(
      ProviderContainer container,
      Duration away, {
      ServerConnection back = ServerConnection.direct,
    }) async {
      container.read(_connection.notifier).state = ServerConnection.offline;
      network.use(NetworkType.cellular);
      await settle();
      now = now.add(away);
      network.use(NetworkType.wifi);
      container.read(_connection.notifier).state = back;
      await settle();
    }

    test('after the flight the bag is emptied', () async {
      final container = await packed();
      await trip(container, const Duration(hours: 12));
      expect(await albums(), isEmpty);
      expect(container.read(homeAgainProvider), 1);
    });

    test('an hour out is no flight', () async {
      final container = await packed();
      await trip(container, const Duration(hours: 1));
      expect(await albums(), {'a'});
      // And the next time counts anew.
      await trip(container, const Duration(hours: 9));
      expect(await albums(), isEmpty);
    });

    test('a hotel with Wi-Fi is not home', () async {
      final container = await packed();
      await trip(
        container,
        const Duration(hours: 30),
        back: ServerConnection.remote,
      );
      expect(await albums(), {'a'});
    });

    test('stays when that is wanted', () async {
      final container = await packed(remove: false);
      await trip(container, const Duration(days: 9));
      expect(await albums(), {'a'});
    });
  });

  group('albums in the middle', () {
    Future<ProviderContainer> on() async {
      final container = create();
      container.read(appSettingsProvider);
      await settle();
      container
          .read(appSettingsProvider.notifier)
          .setEnabled(AppSetting.saveMiddle, value: true);
      await settle();
      return container;
    }

    test('come by themselves and go when they are finished', () async {
      middle = [_album('a')];
      final container = await on();
      expect(await albums(), {'a'});
      middle = [];
      await container.read(autoSaverProvider.notifier).run();
      expect(await albums(), isEmpty);
    });

    test('one saved by hand is never touched', () async {
      await manager.downloadAlbum(_album('a'), [_song('a', 1)]);
      middle = [_album('a')];
      final container = await on();
      expect(container.read(autoSaverProvider).albums, isEmpty);
      middle = [];
      await container.read(autoSaverProvider.notifier).run();
      expect(await albums(), {'a'});
    });

    test('one kept for good stays', () async {
      middle = [_album('a')];
      final container = await on();
      final saver = container.read(autoSaverProvider.notifier);
      await saver.keep('a');
      middle = [];
      await saver.run();
      expect(await albums(), {'a'});
    });

    test('one deleted by hand does not come back', () async {
      middle = [_album('a')];
      final container = await on();
      container.read(deletedAlbumProvider.notifier).state = (id: 'a', count: 1);
      await settle();
      await database.releaseAlbum('a', ['a-1', 'a-2']);
      await container.read(autoSaverProvider.notifier).run();
      expect(await albums(), isEmpty);
    });

    test('in the bag too, it stays until both are over', () async {
      middle = [_album('a')];
      final container = await on();
      final saver = container.read(autoSaverProvider.notifier);
      await saver.pack(
        _plan(['a']),
        kind: TripKind.train,
        removeWhenHome: true,
      );
      await saver.unpack();
      expect(await albums(), {'a'});
      middle = [];
      await saver.run();
      expect(await albums(), isEmpty);
    });
  });

  test('only new favourites are saved, and they stay', () async {
    likedAlbums = [_album('old')];
    final container = create();
    container.read(appSettingsProvider);
    await settle();
    container
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.saveFavourites, value: true);
    await settle();
    expect(await albums(), isEmpty);

    likedAlbums = [_album('old'), _album('new')];
    likedSongs = [_song('x', 1)];
    await container.read(autoSaverProvider.notifier).run();
    expect(await albums(), {'new'});
    expect(await has('x-1'), isTrue);

    likedAlbums = [];
    likedSongs = [];
    await container.read(autoSaverProvider.notifier).run();
    expect(await albums(), {'new'});
    expect(await has('x-1'), isTrue);
  });
}
