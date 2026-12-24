import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/check_up_provider.dart';
import 'package:jplayer/src/domain/providers/chosen_covers_provider.dart';
import 'package:jplayer/src/domain/providers/clock_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:mocktail/mocktail.dart';

class _Client extends Mock implements MediaServerClient {}

final _picture = [0xFF, 0xD8, 0xFF, 0xE0, ...List.filled(200, 7)];

HistoryAlbum _album(String id) => HistoryAlbum(
  item: LibraryItem(
    id: id,
    name: id,
    kind: ItemKind.album,
    images: ImageRefs(primary: id),
  ),
  songs: const [],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late _Client client;
  late DateTime now;
  final asked = <String>[];
  var answers = <String, List<int>?>{};

  setUpAll(() => registerFallbackValue(_album('x').item));

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('cover_scan');
    client = _Client();
    now = DateTime(2026, 12, 24);
    asked.clear();
    answers = {'a': _picture, 'b': null, 'c': _picture};
    when(() => client.imageUri(any(), size: any(named: 'size'))).thenAnswer(
      (call) => Uri.parse(
        'http://s/${(call.positionalArguments.first as LibraryItem).id}',
      ),
    );
  });
  tearDown(() => folder.delete(recursive: true));

  ProviderContainer create(List<String> ids) {
    final container = ProviderContainer(
      overrides: [
        currentServerIdProvider.overrideWith((_) => 'home'),
        mediaServerClientProvider.overrideWith((_) => client),
        isOfflineProvider.overrideWith((_) => false),
        clockProvider.overrideWithValue(() => now),
        recommendationsDirectoryProvider.overrideWith((_) async => folder),
        chosenCoversDirectoryProvider.overrideWithValue(
          () async => Directory('${folder.path}/covers'),
        ),
        libraryAlbumsProvider.overrideWith(
          (_) async => {for (final id in ids) id: _album(id)},
        ),
        coverScanProvider.overrideWith(
          (ref) => CoverScanner(
            ref,
            serverId: 'home',
            pause: Duration.zero,
            fetch: (uri) async {
              final id = uri.pathSegments.last;
              asked.add(id);
              if (!answers.containsKey(id)) throw const SocketException('gone');
              return answers[id];
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('finds albums without a cover, and asks only once', () async {
    final first = create(['a', 'b', 'c']);
    await first.read(coverScanProvider.notifier).run();
    expect(first.read(coverScanProvider).looked, {
      'a': true,
      'b': false,
      'c': true,
    });
    expect(asked, ['a', 'b', 'c']);
    first.dispose();
    asked.clear();
    answers['d'] = _picture;
    final second = create(['a', 'b', 'c', 'd']);
    await second.read(coverScanProvider.notifier).run();
    expect(asked, ['d']);
  });

  test('a missing cover is looked for again the next day', () async {
    final first = create(['a', 'b']);
    await first.read(coverScanProvider.notifier).run();
    first.dispose();
    asked.clear();
    now = now.add(const Duration(days: 2));
    final second = create(['a', 'b']);
    await second.read(coverScanProvider.notifier).run();
    expect(asked, ['b']);
  });

  test('no answer is not a missing cover', () async {
    final container = create(['a', 'silent']);
    await container.read(coverScanProvider.notifier).run();
    expect(container.read(coverScanProvider).looked, {'a': true});
  });

  test(
    'a chosen cover shows for the album and its songs, and is kept',
    () async {
      final first = create(['b']);
      final covers = first.read(chosenCoversProvider.notifier);
      await covers.ready;
      expect(await covers.set('b', [1, 2, 3]), isFalse, reason: 'no picture');
      expect(await covers.set('b', _picture), isTrue);
      final file = first.read(chosenCoversProvider)['b']!;
      expect(file.readAsBytesSync(), _picture);
      first.dispose();

      final second = create(['b']);
      await second.read(chosenCoversProvider.notifier).ready;
      final images = second.read(imageServiceProvider);
      expect(images.itemUri(_album('b').item), file.uri);
      expect(
        images.itemUri(
          const LibraryItem(
            id: 's',
            name: 's',
            kind: ItemKind.song,
            albumId: 'b',
          ),
        ),
        file.uri,
      );
    },
  );
}
