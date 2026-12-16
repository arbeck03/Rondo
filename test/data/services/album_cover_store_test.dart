import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/data/services/album_cover_store.dart';
import 'package:path/path.dart' hide equals;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late AlbumCoverStore store;
  final requested = <Uri>[];
  const jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2];
  List<int>? response = jpeg;

  final artwork = Uri.parse('http://server/Items/album-1/Images/Primary');

  File coverOf(String albumId) =>
      File(join(root.path, albumId, DownloadPaths.coverFileName));

  setUp(() async {
    root = await Directory.systemTemp.createTemp('covers');
    DownloadPaths.root = root.path;
    requested.clear();
    response = jpeg;
    store = AlbumCoverStore(
      fetch: (uri) async {
        requested.add(uri);
        return response;
      },
    );
  });

  tearDown(() async {
    DownloadPaths.root = null;
    if (root.existsSync()) await root.delete(recursive: true);
  });

  group('AlbumCoverStore', () {
    test('- stores a cover for an album', () async {
      final file = await store.ensure('album-1', artwork);

      expect(file, isNotNull);
      expect(coverOf('album-1').existsSync(), isTrue);
      expect(coverOf('album-1').lengthSync(), jpeg.length);
      expect(requested, [artwork]);
    });

    test('- never saves a server error as a cover', () async {
      response = '{"subsonic-response":{"status":"failed"}}'.codeUnits;

      expect(await store.ensure('album-1', artwork), isNull);
      expect(coverOf('album-1').existsSync(), isFalse);

      response = jpeg;
      await store.ensure('album-1', artwork);
      response = '<error code="70"/>'.codeUnits;
      expect(await store.replace('album-1', artwork), isFalse);
      expect(coverOf('album-1').readAsBytesSync(), jpeg);
    });

    test('- deletes saved covers that are not pictures', () async {
      await store.ensure('album-1', artwork);
      final broken = coverOf('album-2')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('{"subsonic-response":{"status":"failed"}}');

      expect(await store.deleteBrokenCovers(), 1);
      expect(broken.existsSync(), isFalse);
      expect(coverOf('album-1').existsSync(), isTrue);
    });

    test('- knows pictures by their first bytes', () {
      expect(AlbumCoverStore.isPicture(jpeg), isTrue);
      expect(AlbumCoverStore.isPicture([0x89, 0x50, 0x4E, 0x47, 0x0D]), isTrue);
      expect(AlbumCoverStore.isPicture('GIF89a'.codeUnits), isTrue);
      expect(AlbumCoverStore.isPicture('RIFF....WEBPVP8 '.codeUnits), isTrue);
      expect(AlbumCoverStore.isPicture('{"error":1}'.codeUnits), isFalse);
      expect(AlbumCoverStore.isPicture(const []), isFalse);
    });

    test('- keeps a hostile album id inside the root', () async {
      final sibling = Directory(join(root.parent.path, 'escape'));
      final victim = File(join(sibling.path, DownloadPaths.coverFileName));
      addTearDown(() async {
        if (sibling.existsSync()) await sibling.delete(recursive: true);
      });

      for (final albumId in ['../escape', '../../escape', '..', '.']) {
        final file = await store.ensure(albumId, artwork);

        expect(file, isNotNull, reason: albumId);
        expect(isWithin(root.path, file!.path), isTrue, reason: albumId);
        expect(victim.existsSync(), isFalse, reason: albumId);
      }
      expect(root.listSync().whereType<File>(), isEmpty);
    });

    test('- refuses an empty album id', () async {
      expect(await store.ensure('', artwork), isNull);
      expect(requested, isEmpty);
    });

    test('- fetches a cover only once', () async {
      await store.ensure('album-1', artwork);
      await store.ensure('album-1', artwork);

      expect(requested, hasLength(1));
    });

    test('- does nothing without an image url', () async {
      expect(await store.ensure('album-1', null), isNull);
      expect(requested, isEmpty);
    });

    test('- leaves nothing behind when the fetch comes back empty', () async {
      response = null;

      expect(await store.ensure('album-1', artwork), isNull);
      expect(coverOf('album-1').existsSync(), isFalse);
    });

    test('- sweeps covers nothing references', () async {
      await store.ensure('album-1', artwork);
      await store.ensure('album-2', artwork);

      await store.sweepUnreferenced({'album-1'});

      expect(coverOf('album-1').existsSync(), isTrue);
      expect(coverOf('album-2').existsSync(), isFalse);
    });

    test('- never sweeps a downloaded album', () async {
      await store.ensure('album-3', artwork);
      File(join(root.path, 'album-3', 'song.flac')).writeAsBytesSync([1]);

      await store.sweepUnreferenced(const {});

      expect(coverOf('album-3').existsSync(), isTrue);
    });
  });
}
