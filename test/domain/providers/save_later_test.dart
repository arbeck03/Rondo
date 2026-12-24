import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/save_later_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Client extends Mock implements MediaServerClient {}

class _Database extends Mock implements DownloadDatabase {}

class _Manager extends Mock implements DownloadManager {}

class _Network extends NetworkTypeNotifier {
  _Network(NetworkType type) : super(hasCellular: false) {
    state = type;
  }

  void use(NetworkType type) => state = type;
}

const _album = LibraryItem(id: 'al', name: 'Night Ferry', kind: ItemKind.album);
const _song = LibraryItem(id: 's', name: 'Landfall', kind: ItemKind.song);
final _offline = StateProvider<bool>((_) => true);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Client client;
  late _Database database;
  late _Manager manager;
  late _Network network;
  late NetworkType type;
  late bool saves;
  final saved = <String>{};

  setUpAll(() => registerFallbackValue(_album));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
    database = _Database();
    manager = _Manager();
    type = NetworkType.wifi;
    saves = true;
    saved.clear();
    when(
      () => client.getItem(any(), kind: ItemKind.album),
    ).thenAnswer((_) async => _album);
    when(
      () => client.getSongs(any()),
    ).thenAnswer((_) async => const LibraryPage(items: [_song]));
    when(() => manager.downloadAlbum(any(), any())).thenAnswer((call) async {
      final album = call.positionalArguments.first as LibraryItem;
      if (saves) saved.add(album.id);
    });
    when(() => database.isAlbumDownloaded(any())).thenAnswer(
      (call) async => saved.contains(call.positionalArguments.first),
    );
  });

  ProviderContainer create() {
    final container = ProviderContainer(
      overrides: [
        currentServerIdProvider.overrideWith((_) => 'home'),
        isOfflineProvider.overrideWith((ref) => ref.watch(_offline)),
        mediaServerClientProvider.overrideWith((_) => client),
        downloadDatabaseProvider.overrideWithValue(database),
        downloadManagerProvider.overrideWith((_) => manager),
        networkTypeProvider.overrideWith((_) => network = _Network(type)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(saveLaterProvider, (_, _) {});
    return container;
  }

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('an album waits for the connection and is then saved', () async {
    final container = create();
    await container.read(saveLaterProvider.notifier).add(_album);
    await settle();
    expect(saved, isEmpty);
    container.read(_offline.notifier).state = false;
    await settle();
    expect(saved, {'al'});
    expect(container.read(saveLaterProvider), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SaveLater.keyOf('home')), isNull);
  });

  test('the list is kept over a restart, per server', () async {
    final first = create();
    await first.read(saveLaterProvider.notifier).add(_album);
    final prefs = await SharedPreferences.getInstance();
    expect(
      jsonDecode(prefs.getString(SaveLater.keyOf('home'))!),
      {'al': 'Night Ferry'},
    );
    first.dispose();
    final second = create();
    await second.read(saveLaterProvider.notifier).ready;
    expect(second.read(saveLaterProvider), {'al': 'Night Ferry'});
  });

  test('mobile data waits for Wi-Fi', () async {
    type = NetworkType.cellular;
    final container = create();
    await container.read(saveLaterProvider.notifier).add(_album);
    container.read(_offline.notifier).state = false;
    await settle();
    expect(saved, isEmpty);
    network.use(NetworkType.wifi);
    await settle();
    expect(saved, {'al'});
  });

  test('a download that broke off keeps waiting', () async {
    saves = false;
    final container = create();
    await container.read(saveLaterProvider.notifier).add(_album);
    container.read(_offline.notifier).state = false;
    await settle();
    expect(container.read(saveLaterProvider), {'al': 'Night Ferry'});
    container.read(_offline.notifier).state = true;
    await settle();
    saves = true;
    container.read(_offline.notifier).state = false;
    await settle();
    expect(container.read(saveLaterProvider), isEmpty);
  });
}
