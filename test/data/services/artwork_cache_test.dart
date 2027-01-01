import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';

class _Response implements FileServiceResponse {
  const _Response({this.statusCode = 200, this.fileExtension = '.png'});

  @override
  final int statusCode;

  @override
  final String fileExtension;

  @override
  Stream<List<int>> get content => const Stream.empty();

  @override
  int? get contentLength => null;

  @override
  String? get eTag => null;

  @override
  DateTime get validTill => DateTime(2100);
}

void main() {
  const home = 'http://jellyfin.home';
  const relay = 'https://cloud.jellybox.app/r/key';
  const cover = '/Items/a1/Images/Primary?fillWidth=420&tag=t';

  const onRelay = ArtworkRoute(addresses: [home, relay], active: relay);

  test('- files a cover under the same key at home and over the tunnel', () {
    expect(onRelay.keyFor('$home$cover'), cover);
    expect(onRelay.keyFor('$relay$cover'), cover);
  });

  test('- fetches a cover built for home through the active address', () {
    expect(onRelay.fetchUrl('$home$cover'), '$relay$cover');
    expect(onRelay.fetchUrl('$relay$cover'), '$relay$cover');
  });

  test('- refuses to file an error document as artwork', () {
    expect(ArtworkCache.isArtwork(const _Response()), isTrue);
    expect(ArtworkCache.isArtwork(const _Response(fileExtension: '')), isTrue);
    expect(
      ArtworkCache.isArtwork(const _Response(fileExtension: '.bin')),
      isTrue,
    );
    expect(
      ArtworkCache.isArtwork(const _Response(fileExtension: '.json')),
      isFalse,
    );
    expect(
      ArtworkCache.isArtwork(const _Response(fileExtension: '.html')),
      isFalse,
    );
    expect(
      ArtworkCache.isArtwork(
        const _Response(statusCode: 404, fileExtension: '.json'),
      ),
      isTrue,
    );
  });

  test('- leaves addresses of other hosts alone', () {
    const elsewhere = 'http://jellyfin.homelab/Items/a1/Images/Primary';

    expect(onRelay.keyFor(elsewhere), elsewhere);
    expect(onRelay.fetchUrl(elsewhere), elsewhere);
  });

  group('sizedExternalUrl', () {
    const dz =
        'https://e-cdns-images.dzcdn.net/images/cover/abc123/1000x1000-000000-80-0-0.jpg';
    const caa = 'https://coverartarchive.org/release-group/rg-1/front-500';

    test('- picks 250x250 and 500x500 buckets on Deezer CDN', () {
      expect(
        ArtworkCache.sizedExternalUrl(dz, 250),
        'https://e-cdns-images.dzcdn.net/images/cover/abc123/250x250-000000-80-0-0.jpg',
      );
      expect(
        ArtworkCache.sizedExternalUrl(dz, 500),
        'https://e-cdns-images.dzcdn.net/images/cover/abc123/500x500-000000-80-0-0.jpg',
      );
      expect(ArtworkCache.sizedExternalUrl(dz, 900), dz);
    });

    test('- picks front-250 for small Cover Art Archive thumbnails', () {
      expect(
        ArtworkCache.sizedExternalUrl(caa, 250),
        'https://coverartarchive.org/release-group/rg-1/front-250',
      );
      expect(ArtworkCache.sizedExternalUrl(caa, 500), caa);
    });

    test('- leaves other hosts unchanged', () {
      const other = 'https://example.com/images/1000x1000-cover.jpg';
      expect(ArtworkCache.sizedExternalUrl(other, 250), other);
    });
  });

  group('RoutedArtworkFileService', () {
    test('- retries once on HTTP 503 and returns the image', () async {
      var hits = 0;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        hits++;
        if (hits == 1) {
          request.response.statusCode = HttpStatus.serviceUnavailable;
          await request.response.close();
          return;
        }
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType('image', 'png')
          ..add(const [0x89, 0x50, 0x4E, 0x47]);
        await request.response.close();
      });

      final service = RoutedArtworkFileService(
        retryDelay: const Duration(milliseconds: 10),
      );
      final response = await service.get(
        'http://127.0.0.1:${server.port}/cover.png',
      );
      expect(hits, 2);
      expect(response.statusCode, HttpStatus.ok);
      expect(response.fileExtension, '.png');
      final bytes = await response.content.expand((chunk) => chunk).toList();
      expect(bytes, [0x89, 0x50, 0x4E, 0x47]);
    });

    test('- rejects a 200 JSON error body as non-artwork', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write('{"error":"not found"}');
        await request.response.close();
      });

      final service = RoutedArtworkFileService(
        retryDelay: const Duration(milliseconds: 10),
      );
      await expectLater(
        service.get('http://127.0.0.1:${server.port}/cover'),
        throwsA(
          isA<HttpExceptionWithStatus>().having(
            (e) => e.statusCode,
            'statusCode',
            HttpStatus.unsupportedMediaType,
          ),
        ),
      );
    });
  });
}
