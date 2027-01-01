import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file/file.dart' as fs;
import 'package:file/local.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/data/services/server_cover_image.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:mocktail/mocktail.dart';

class _Cache extends Mock implements BaseCacheManager {}

class _Client extends Mock implements MediaServerClient {}

/// The start of Navidrome's placeholder: RIFF/WEBP, a VP8X chunk with the
/// alpha flag and a 1024×1024 canvas.
Uint8List placeholderHeader({int side = 1024, bool alpha = true}) {
  final bytes = Uint8List(40);
  bytes.setAll(0, ascii.encode('RIFF'));
  bytes.setAll(8, ascii.encode('WEBP'));
  bytes.setAll(12, ascii.encode('VP8X'));
  bytes[20] = alpha ? 0x10 : 0;
  final edge = side - 1;
  for (final at in [24, 27]) {
    bytes[at] = edge & 0xFF;
    bytes[at + 1] = edge >> 8 & 0xFF;
    bytes[at + 2] = edge >> 16 & 0xFF;
  }
  return bytes;
}

// A 1×1 PNG.
final png = base64.decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late Directory dir;
  late _Cache cache;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    dir = Directory.systemTemp.createTempSync('covers');
    cache = _Cache();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void serve(String url, List<int> bytes) {
    final path = '${dir.path}/${url.hashCode}';
    File(path).writeAsBytesSync(bytes);
    final file = const LocalFileSystem().file(path);
    when(
      () => cache.getSingleFile(url, key: any(named: 'key')),
    ).thenAnswer((_) async => file);
  }

  /// Resolves [image]; completes with true once it has a frame, or throws
  /// what loading it threw.
  Future<bool> load(ImageProvider image) {
    final completer = Completer<bool>();
    image
        .resolve(ImageConfiguration.empty)
        .addListener(
          ImageStreamListener(
            (_, _) {
              if (!completer.isCompleted) completer.complete(true);
            },
            onError: (error, _) {
              if (!completer.isCompleted) completer.completeError(error);
            },
          ),
        );
    return completer.future;
  }

  group('isServerPlaceholderCover', () {
    test('- knows Navidrome\'s logo by its canvas', () {
      expect(isServerPlaceholderCover(placeholderHeader()), isTrue);
    });

    test('- knows Navidrome\'s artist star (546 bytes, 300 px)', () {
      final star = File(
        'test/fixtures/navidrome/artist_placeholder.webp',
      ).readAsBytesSync();
      expect(isServerPlaceholderCover(star), isTrue);
      // A real lossy WebP photo is far bigger than a kilobyte.
      expect(
        isServerPlaceholderCover(
          Uint8List(4096)..setAll(0, star.sublist(0, 30)),
        ),
        isFalse,
      );
      // A tiny thumbnail can be small and real.
      final thumb = Uint8List.fromList(star);
      thumb[26] = 48;
      thumb[27] = 0;
      thumb[28] = 48;
      thumb[29] = 0;
      expect(isServerPlaceholderCover(thumb), isFalse);
    });

    test('- leaves real covers alone', () {
      expect(isServerPlaceholderCover(png), isFalse);
      expect(isServerPlaceholderCover(placeholderHeader(side: 300)), isFalse);
      expect(
        isServerPlaceholderCover(placeholderHeader(alpha: false)),
        isFalse,
      );
    });
  });

  group('ServerCoverImage', () {
    const url = 'http://server/rest/getCoverArt?id=al-1&size=300';
    const deezer = 'https://cdn.deezer/cover.jpg';

    testWidgets('- fails on the logo when nothing replaces it', (tester) async {
      serve(url, placeholderHeader());
      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        replacement: () async => null,
      );
      await tester.runAsync(() async {
        await expectLater(load(image), throwsA(isA<NoCoverException>()));
      });
    });

    testWidgets('- shows the replacement in place of the logo', (
      tester,
    ) async {
      serve(url, placeholderHeader());
      serve(deezer, png);
      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        replacement: () async => Uri.parse(deezer),
      );
      await tester.runAsync(() async {
        expect(await load(image), isTrue);
      });
      verify(() => cache.getSingleFile(deezer, key: any(named: 'key')));
    });

    testWidgets('- keeps an own cover without looking anything up', (
      tester,
    ) async {
      serve(url, png);
      var asked = 0;
      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        replacement: () async {
          asked++;
          return null;
        },
        shared: () => false,
      );
      await tester.runAsync(() async {
        expect(await load(image), isTrue);
      });
      expect(asked, 0);
    });

    testWidgets('- fails on the logo when the lookup never answers', (
      tester,
    ) async {
      serve(url, placeholderHeader());
      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        replacement: () => Completer<Uri?>().future,
        lookupTimeout: const Duration(milliseconds: 100),
      );
      await tester.runAsync(() async {
        await expectLater(load(image), throwsA(isA<NoCoverException>()));
      });
    });

    testWidgets('- fails when the replacement cover never arrives', (
      tester,
    ) async {
      serve(url, placeholderHeader());
      when(
        () => cache.getSingleFile(deezer, key: any(named: 'key')),
      ).thenAnswer((_) => Completer<fs.File>().future);
      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        replacement: () async => Uri.parse(deezer),
        fetchTimeout: const Duration(milliseconds: 100),
      );
      await tester.runAsync(() async {
        await expectLater(load(image), throwsA(isA<NoCoverException>()));
      });
    });

    testWidgets('- fails when the server cover never arrives', (tester) async {
      when(
        () => cache.getSingleFile(any(), key: any(named: 'key')),
      ).thenAnswer((_) => Completer<fs.File>().future);
      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        replacement: () async => Uri.parse(deezer),
        fetchTimeout: const Duration(milliseconds: 100),
      );
      await tester.runAsync(() async {
        await expectLater(load(image), throwsA(isA<NoCoverException>()));
      });
    });

    testWidgets('- replaces a picture other albums show too', (tester) async {
      serve(url, png);
      var asked = 0;
      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        replacement: () async {
          asked++;
          return null;
        },
        shared: () => true,
      );
      await tester.runAsync(() async {
        await expectLater(load(image), throwsA(isA<NoCoverException>()));
      });
      expect(asked, 1);
    });

    testWidgets('- evicts a timed-out cover so a later load can succeed', (
      tester,
    ) async {
      var attempt = 0;
      final path = '${dir.path}/retry_ok';
      File(path).writeAsBytesSync(png);
      final file = const LocalFileSystem().file(path);
      when(() => cache.getSingleFile(url, key: any(named: 'key'))).thenAnswer((
        _,
      ) {
        attempt++;
        if (attempt == 1) return Completer<fs.File>().future;
        return Future.value(file);
      });

      final image = ServerCoverImage(
        url,
        cacheKey: url,
        cacheManager: cache,
        fetchTimeout: const Duration(milliseconds: 50),
      );
      await tester.runAsync(() async {
        await expectLater(load(image), throwsA(isA<NoCoverException>()));
        // Allow the scheduled eviction microtask to clear ImageCache.
        await Future<void>.delayed(Duration.zero);
        expect(await load(image), isTrue);
      });
      expect(attempt, 2);
    });
  });

  group('ImageService shared pictures', () {
    LibraryItem album(String id, String picture) => LibraryItem(
      id: id,
      name: 'Album $id',
      kind: ItemKind.album,
      images: ImageRefs(primary: 'al-${id}_$picture'),
    );

    test('- a picture two albums show counts as no cover', () {
      final client = _Client();
      registerFallbackValue(album('x', 'y'));
      registerFallbackValue(ImageKind.primary);
      when(
        () => client.imageUri(
          any(),
          kind: any(named: 'kind'),
          size: any(named: 'size'),
        ),
      ).thenReturn(Uri.parse('http://server/cover'));
      final service = ImageService(client: () => client);
      final first = service.itemImageOrNull(album('a', 'artist'));
      final own = service.itemImageOrNull(album('c', 'own'));
      service.itemImageOrNull(album('b', 'artist'));
      expect((first! as ServerCoverImage).shared!(), isTrue);
      expect((own! as ServerCoverImage).shared!(), isFalse);
    });
  });
}
