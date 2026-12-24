import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _Client extends Mock implements MediaServerClient {}

class _Playback extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  _Playback() : super(PlaybackState.initial());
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
  Future<void> releaseAlbum(String albumId, Iterable<String> songIds) =>
      database.releaseAlbum(albumId, songIds);
}

LibraryItem _album(String id) =>
    LibraryItem(id: id, name: 'Album $id', kind: ItemKind.album);

LibraryItem _song(String album, int number) => LibraryItem(
  id: '$album-$number',
  name: 'Song $number',
  kind: ItemKind.song,
  albumId: album,
);

PackPlan _plan(List<String> ids) => PackPlan([
  for (final id in ids)
    (
      album: _album(id),
      length: const Duration(hours: 1),
      bytes: 100,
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
  late DateTime now;
  late int? free;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    folder = await Directory.systemTemp.createTemp('trip');
    await databaseFactory.setDatabasesPath(folder.path);
    DownloadPaths.root = folder.path;
    database = DownloadDatabase(serverId: 'home');
    manager = _Manager(database, folder);
    client = _Client();
    now = DateTime(2026, 12, 24, 8);
    free = 1 << 40;
    when(() => client.getSongs(any())).thenAnswer((call) async {
      final id = call.positionalArguments.first as String;
      return LibraryPage(
        items: [_song(id, 1), _song(id, 2)],
        totalRecordCount: 2,
      );
    });
  });

  tearDown(() async {
    await (await database.database).close();
    DownloadPaths.root = null;
    await folder.delete(recursive: true);
  });

  ProviderContainer open() {
    final container = ProviderContainer(
      overrides: [
        currentServerIdProvider.overrideWith((_) => 'home'),
        currentUserProvider.overrideWith(
          (_) => const User(userId: 'u', token: 't'),
        ),
        serverConnectionProvider.overrideWith((ref) => ref.watch(_connection)),
        isOfflineProvider.overrideWith(
          (ref) => ref.watch(_connection) == ServerConnection.offline,
        ),
        manualOfflineProvider.overrideWith((_) => false),
        downloadDatabaseProvider.overrideWithValue(database),
        downloadManagerProvider.overrideWithValue(manager),
        mediaServerClientProvider.overrideWithValue(client),
        playbackProvider.overrideWith((_) => _Playback()),
        clockProvider.overrideWithValue(() => now),
        diskSpaceReaderProvider.overrideWithValue(() async => free),
      ],
    )..listen(tripProvider, (_, _) {});
    addTearDown(container.dispose);
    return container;
  }

  /// Until the packer has had nothing to do for a moment.
  Future<void> settle(ProviderContainer container) async {
    for (var idle = 0; idle < 10; idle++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      if (container.read(tripProvider.notifier).isRunning) idle = 0;
    }
  }

  Future<void> go(ProviderContainer container, ServerConnection to) async {
    container.read(_connection.notifier).state = to;
    // Listeners hear of it with the next read.
    container.read(serverConnectionProvider);
    await settle(container);
  }

  test('saves the bag, and after the trip only what it brought goes', () async {
    await database.insertDownloadedSong(
      _song('a', 1),
      file: manager.file('a-1'),
    );
    final container = open();
    await container
        .read(tripProvider.notifier)
        .pack(_plan(['a', 'b']), kind: TripKind.flight, removeWhenHome: true);
    expect(await database.albumIds(), {'a', 'b'});

    await go(container, ServerConnection.offline);
    expect(container.read(tripProvider)!.awaySince, now);

    // An hour in a tunnel is no flight.
    now = now.add(const Duration(hours: 1));
    await go(container, ServerConnection.direct);
    expect(await database.albumIds(), {'a', 'b'});
    expect(container.read(tripProvider)!.awaySince, isNull);

    await go(container, ServerConnection.offline);
    now = now.add(const Duration(hours: 12));
    await go(container, ServerConnection.direct);
    expect(container.read(tripProvider), isNull);
    expect(container.read(homeAgainProvider), 2);
    expect(await database.albumIds(), isEmpty);
    expect(await database.isSongDownloaded('a-1'), isTrue);
    expect(await database.isSongDownloaded('a-2'), isFalse);
  });

  test('without the wish the music stays after the trip', () async {
    final container = open();
    await container
        .read(tripProvider.notifier)
        .pack(_plan(['a']), kind: TripKind.train, removeWhenHome: false);
    await go(container, ServerConnection.offline);
    now = now.add(const Duration(days: 2));
    await go(container, ServerConnection.direct);
    expect(await database.albumIds(), {'a'});

    await container.read(tripProvider.notifier).keep();
    expect(container.read(tripProvider), isNull);
    expect(await database.albumIds(), {'a'});
  });

  test('goes on with what is missing after a restart', () async {
    manager.works = false;
    final first = open();
    await first
        .read(tripProvider.notifier)
        .pack(_plan(['a', 'b']), kind: TripKind.train, removeWhenHome: true);
    expect(first.read(tripProvider)!.waiting, hasLength(2));
    first.dispose();

    manager.works = true;
    final second = open();
    await settle(second);
    expect(second.read(tripProvider)!.waiting, isEmpty);
    expect(await database.albumIds(), {'a', 'b'});
  });

  test('a bag that is emptied while the app closes goes on emptying', () async {
    final container = open();
    await container
        .read(tripProvider.notifier)
        .pack(_plan(['a', 'b']), kind: TripKind.train, removeWhenHome: true);
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('trip.home.u')!;
    container.dispose();
    await prefs.setString(
      'trip.home.u',
      stored.replaceFirst('"over":false', '"over":true'),
    );
    final next = open();
    await settle(next);
    expect(next.read(tripProvider), isNull);
    expect(await database.albumIds(), isEmpty);
  });

  test('an album that was deleted or saved by hand is not packed', () async {
    final container = open();
    final packer = container.read(tripProvider.notifier);
    await manager.downloadAlbum(_album('b'), [_song('b', 1)]);
    await packer.pack(
      _plan(['a', 'b', 'c']),
      kind: TripKind.train,
      removeWhenHome: true,
    );
    expect(container.read(tripProvider)!.albums.keys, ['a', 'c']);

    await database.releaseAlbum('a', ['a-1', 'a-2']);
    container.read(downloadsRevisionProvider.notifier).bump();
    container.read(downloadsRevisionProvider);
    await settle(container);
    expect(container.read(tripProvider)!.albums.keys, ['c']);
    await packer.unpack();
    expect(await database.albumIds(), {'b'});
  });

  test('a full disk saves nothing, and stopping forgets the rest', () async {
    free = 1000;
    final container = open();
    final packer = container.read(tripProvider.notifier);
    await packer.pack(
      _plan(['a']),
      kind: TripKind.train,
      removeWhenHome: true,
    );
    expect(manager.asked, isEmpty);
    await packer.stop();
    expect(container.read(tripProvider), isNull);
  });
}
