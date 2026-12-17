import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:optional_features/lidarr.dart';
import 'package:test/test.dart';

String fixture(String name) =>
    File('test/fixtures/lidarr/$name.json').readAsStringSync();

class FakeReply {
  const FakeReply(this.body, [this.status = 200]);

  final String body;
  final int status;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.routes);

  /// Keyed by "METHOD path", path relative to /api/v1/ without the query.
  final Map<String, FakeReply> routes;
  final requests = <RequestOptions>[];
  final bodies = <Object?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    bodies.add(options.data);
    final path = options.uri.path.replaceFirst(RegExp('^.*/api/v1/'), '');
    final reply = routes['${options.method} $path'];
    if (reply == null) return ResponseBody.fromString('[]', 404);
    return ResponseBody.fromString(
      reply.body,
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(LidarrClient, _Adapter) clientWith(Map<String, FakeReply> routes) {
  final adapter = _Adapter(routes);
  final dio = Dio()..httpClientAdapter = adapter;
  return (
    LidarrClient(
      baseUrl: 'lidarr.example/',
      apiKey: 'secret-key',
      dio: dio,
      userAgent: 'Rondo test',
    ),
    adapter,
  );
}

const _defaults = LidarrAddDefaults(
  rootFolderPath: '/music',
  qualityProfileId: 2,
  metadataProfileId: 1,
);

void main() {
  test('the client is available', () {
    expect(LidarrClient(baseUrl: '', apiKey: '').available, isTrue);
  });

  group('normalizeBaseUrl', () {
    test('adds https and drops trailing slashes and the API path', () {
      expect(
        LidarrClient.normalizeBaseUrl(' lidarr.example/ '),
        'https://lidarr.example',
      );
      expect(
        LidarrClient.normalizeBaseUrl('http://10.0.0.2:8686/api/v1/'),
        'http://10.0.0.2:8686',
      );
      expect(
        LidarrClient.normalizeBaseUrl('https://host/lidarr/'),
        'https://host/lidarr',
      );
      expect(LidarrClient.normalizeBaseUrl('  '), '');
    });
  });

  group('requests', () {
    test('send the key and user agent to the v1 API', () async {
      final (client, adapter) = clientWith({
        'GET system/status': FakeReply(fixture('status')),
      });

      final system = await client.status();

      expect(system.version, '3.1.6.5079');
      final request = adapter.requests.single;
      expect(
        request.uri.toString(),
        'https://lidarr.example/api/v1/system/status',
      );
      expect(request.headers['X-Api-Key'], 'secret-key');
      expect(request.headers['User-Agent'], 'Rondo test');
    });

    test('settings lists parse', () async {
      final (client, _) = clientWith({
        'GET rootfolder': FakeReply(fixture('rootfolder')),
        'GET qualityprofile': FakeReply(fixture('qualityprofile')),
        'GET metadataprofile': FakeReply(fixture('metadataprofile')),
      });

      final roots = await client.rootFolders();
      expect(roots.single.path, '/music');
      expect(roots.single.freeSpace, greaterThan(0));
      expect(
        (await client.qualityProfiles()).map((p) => p.name),
        ['Any', 'Lossless', 'Standard'],
      );
      expect(
        (await client.metadataProfiles()).map((p) => p.name),
        containsAll(['Standard', 'None']),
      );
    });

    test('a server that is not Lidarr is refused', () async {
      final (client, _) = clientWith({
        'GET system/status': const FakeReply(
          '{"appName": "Sonarr", "version": "4.0"}',
        ),
      });
      await expectLater(
        client.status(),
        throwsA(
          isA<LidarrException>().having(
            (e) => e.message,
            'message',
            contains('Sonarr'),
          ),
        ),
      );
    });

    test('no address fails before any request', () async {
      final adapter = _Adapter({});
      final client = LidarrClient(
        baseUrl: '',
        apiKey: 'k',
        dio: Dio()..httpClientAdapter = adapter,
      );
      await expectLater(client.status(), throwsA(isA<LidarrException>()));
      expect(adapter.requests, isEmpty);
    });
  });

  group('lookups', () {
    test('artist search and an existing artist by MBID', () async {
      final (client, adapter) = clientWith({
        'GET artist/lookup': FakeReply(fixture('artist_search')),
      });

      final found = await client.searchArtists('daft punk');
      expect(found.first.name, 'Daft Punk');
      expect(found.first.isAdded, isFalse);
      expect(adapter.requests.single.uri.queryParameters['term'], 'daft punk');
      expect(await client.searchArtists('  '), isEmpty);
      expect(adapter.requests, hasLength(1));
    });

    test('lookupArtist uses the lidarr: prefix and keeps the id', () async {
      final existing =
          (jsonDecode(fixture('artist_lookup_existing')) as List).single
              as Map<String, dynamic>;
      final mbid = existing['foreignArtistId'] as String;
      final (client, adapter) = clientWith({
        'GET artist/lookup': FakeReply(fixture('artist_lookup_existing')),
      });

      final artist = await client.lookupArtist(mbid);

      expect(artist?.isAdded, isTrue);
      expect(
        adapter.requests.single.uri.queryParameters['term'],
        'lidarr:$mbid',
      );
    });

    test('lookupAlbum finds a release group that is not added', () async {
      final (client, adapter) = clientWith({
        'GET album/lookup': FakeReply(fixture('album_lookup')),
      });

      final album = await client.lookupAlbum(
        'aa997ea0-2936-40bd-884d-3af8a0e064dc',
      );

      expect(album?.title, 'Random Access Memories');
      expect(album?.isAdded, isFalse);
      expect(album?.artist?.name, 'Daft Punk');
      expect(
        adapter.requests.single.uri.queryParameters['term'],
        'lidarr:aa997ea0-2936-40bd-884d-3af8a0e064dc',
      );
    });

    test('album by release group reads statistics', () async {
      final (client, adapter) = clientWith({
        'GET album': FakeReply(fixture('album_by_rg')),
      });

      final album = await client.albumByReleaseGroup(
        '8fd32554-02a7-3788-a761-7012e0e75e55',
      );

      expect(album?.isAdded, isTrue);
      expect(album?.trackCount, greaterThan(0));
      expect(
        adapter.requests.single.uri.queryParameters['foreignAlbumId'],
        '8fd32554-02a7-3788-a761-7012e0e75e55',
      );
    });

    test('artistByMbid filters on the server', () async {
      final (client, adapter) = clientWith({
        'GET artist': FakeReply(fixture('artist_by_mbid')),
      });

      final artist = await client.artistByMbid('mbid-1');

      expect(artist?.name, 'Metallica');
      expect(adapter.requests.single.uri.queryParameters['mbId'], 'mbid-1');
    });
  });

  group('adding', () {
    test('an artist is posted with the placement and monitor option', () async {
      final artist = LidarrArtist.fromJson(
        ((jsonDecode(fixture('artist_search')) as List).first as Map)
            .cast<String, dynamic>(),
      );
      final (client, adapter) = clientWith({
        'POST artist': const FakeReply(
          '{"id": 40, "artistName": "Daft Punk"}',
          201,
        ),
      });

      final added = await client.addArtist(
        artist,
        defaults: _defaults,
        monitor: LidarrClient.monitorFuture,
      );

      expect(added.id, 40);
      final body = adapter.bodies.single! as Map<String, dynamic>;
      expect(body['foreignArtistId'], artist.foreignArtistId);
      expect(body['rootFolderPath'], '/music');
      expect(body['qualityProfileId'], 2);
      expect(body['metadataProfileId'], 1);
      expect(body['monitored'], isTrue);
      expect(body['addOptions'], {
        'monitor': 'future',
        'searchForMissingAlbums': true,
      });
      expect(body.containsKey('id'), isFalse);
    });

    test('monitoring nothing never searches', () async {
      final artist = LidarrArtist.fromJson(
        ((jsonDecode(fixture('artist_search')) as List).first as Map)
            .cast<String, dynamic>(),
      );
      final (client, adapter) = clientWith({
        'POST artist': const FakeReply('{"id": 40}', 201),
      });

      await client.addArtist(
        artist,
        defaults: _defaults,
        monitor: LidarrClient.monitorNone,
      );

      final body = adapter.bodies.single! as Map<String, dynamic>;
      expect(body['monitorNewItems'], 'none');
      expect(
        (body['addOptions'] as Map)['searchForMissingAlbums'],
        isFalse,
      );
    });

    test('an album of a new artist adds the artist with nothing else '
        'monitored', () async {
      final album = LidarrAlbum.fromJson(
        ((jsonDecode(fixture('album_lookup')) as List).single as Map)
            .cast<String, dynamic>(),
      );
      final (client, adapter) = clientWith({
        'POST album': const FakeReply(
          '{"id": 9, "title": "Random Access Memories", '
          '"foreignAlbumId": "aa997ea0-2936-40bd-884d-3af8a0e064dc"}',
          201,
        ),
      });

      final added = await client.addAlbum(
        album,
        defaults: _defaults,
        monitorArtist: false,
      );

      expect(added.id, 9);
      final body = adapter.bodies.single! as Map<String, dynamic>;
      expect(body['monitored'], isTrue);
      expect(body['addOptions'], {'searchForNewAlbum': true});
      final artist = body['artist'] as Map<String, dynamic>;
      expect(artist['rootFolderPath'], '/music');
      expect(artist['qualityProfileId'], 2);
      expect(artist['monitored'], isFalse);
      expect(artist['addOptions'], {
        'monitor': 'none',
        'searchForMissingAlbums': false,
      });
    });

    test('an album of an artist already in Lidarr keeps that artist '
        'unchanged', () async {
      final album = LidarrAlbum.fromJson({
        'foreignAlbumId': 'rg-1',
        'title': 'New One',
        'artist': {
          'id': 1,
          'foreignArtistId': 'ar-1',
          'artistName': 'Metallica',
          'qualityProfileId': 3,
          'rootFolderPath': '/music/Metallica',
        },
      });
      final (client, adapter) = clientWith({
        'POST album': const FakeReply('{"id": 10}', 201),
      });

      await client.addAlbum(album, defaults: _defaults, search: false);

      final body = adapter.bodies.single! as Map<String, dynamic>;
      final artist = body['artist'] as Map<String, dynamic>;
      expect(artist['id'], 1);
      expect(artist['qualityProfileId'], 3);
      expect(artist.containsKey('addOptions'), isFalse);
      expect(body['addOptions'], {'searchForNewAlbum': false});
    });

    test('monitor and search commands', () async {
      final (client, adapter) = clientWith({
        'PUT album/monitor': const FakeReply('[]', 202),
        'POST command': const FakeReply('{"id": 1}', 201),
      });

      await client.monitorAlbum(5);
      await client.searchAlbum(5);
      await client.searchArtist(2);

      expect(adapter.bodies, [
        {
          'albumIds': [5],
          'monitored': true,
        },
        {
          'name': 'AlbumSearch',
          'albumIds': [5],
        },
        {'name': 'ArtistSearch', 'artistId': 2},
      ]);
    });
  });

  group('files', () {
    test('tracks of an album carry their file', () async {
      final (client, adapter) = clientWith({
        'GET track': const FakeReply('''[
          {"id": 31, "albumId": 4, "title": "Hit the Lights",
           "trackNumber": "1", "absoluteTrackNumber": 1, "mediumNumber": 1,
           "foreignRecordingId": "rec-1", "trackFileId": 4128,
           "hasFile": true},
          {"id": 32, "albumId": 4, "title": "B-side", "trackNumber": "A2",
           "mediumNumber": 2, "trackFileId": 0, "hasFile": false}
        ]'''),
      });

      final tracks = await client.tracks(albumId: 4);

      expect(adapter.requests.single.uri.queryParameters, {'albumId': '4'});
      expect(tracks.first.trackFileId, 4128);
      expect(tracks.first.hasTrackFile, isTrue);
      expect(tracks.first.trackNumber, 1);
      expect(tracks.first.foreignRecordingId, 'rec-1');
      expect(tracks.last.trackNumber, 0);
      expect(tracks.last.mediumNumber, 2);
      expect(tracks.last.hasTrackFile, isFalse);
    });

    test('deleting a file, monitoring and rescanning', () async {
      final (client, adapter) = clientWith({
        'DELETE trackfile/4128': const FakeReply('{}'),
        'PUT album/monitor': const FakeReply('[]', 202),
        'POST command': const FakeReply('{"id": 1}', 201),
      });

      await client.deleteTrackFile(4128);
      await client.setAlbumsMonitored([4, 5], monitored: false);
      await client.rescanFolders(['/music']);

      expect(adapter.requests.map((r) => '${r.method} ${r.uri.path}'), [
        'DELETE /api/v1/trackfile/4128',
        'PUT /api/v1/album/monitor',
        'POST /api/v1/command',
      ]);
      expect(adapter.bodies.skip(1), [
        {
          'albumIds': [4, 5],
          'monitored': false,
        },
        {
          'name': 'RescanFolders',
          'folders': ['/music'],
          'filter': 'Known',
          'addNewArtists': false,
        },
      ]);
    });

    test('unmapped files are listed with their path', () async {
      final (client, adapter) = clientWith({
        'GET trackfile': const FakeReply('''[
          {"id": 1013, "artistId": 0, "albumId": 0,
           "path": "/music/A/B (2012)/A - B - 19 - C.flac"}
        ]'''),
      });

      final files = await client.unmappedTrackFiles();

      expect(adapter.requests.single.uri.queryParameters, {
        'unmapped': 'true',
      });
      expect(files.single.id, 1013);
      expect(files.single.path, '/music/A/B (2012)/A - B - 19 - C.flac');
    });

    test('a file Lidarr does not have fails', () async {
      final (client, _) = clientWith({});
      await expectLater(
        client.deleteTrackFile(9),
        throwsA(
          isA<LidarrException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });
  });

  group('queue', () {
    test('reads progress and filters by artist', () async {
      final (client, adapter) = clientWith({
        'GET queue': FakeReply(fixture('queue')),
      });

      final queue = await client.queue(artistIds: [1, 2]);

      expect(queue.single.albumId, 5);
      expect(queue.single.progress, 0.75);
      expect(adapter.requests.single.uri.queryParameters['artistIds'], '1,2');
    });
  });

  group('failures', () {
    test('a wrong key is unauthorized', () async {
      final (client, _) = clientWith({
        'GET system/status': const FakeReply('', 401),
      });
      await expectLater(
        client.status(),
        throwsA(
          isA<LidarrException>().having(
            (e) => e.isUnauthorized,
            'isUnauthorized',
            isTrue,
          ),
        ),
      );
    });

    test("Lidarr's validation messages are shown", () async {
      final (client, _) = clientWith({
        'POST artist': FakeReply(fixture('validation_400'), 400),
      });
      await expectLater(
        client.addArtist(
          const LidarrArtist(foreignArtistId: 'x', name: 'x'),
          defaults: _defaults,
        ),
        throwsA(
          isA<LidarrException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.message,
                'message',
                contains('Quality Profile Id'),
              ),
        ),
      );
    });

    test('an unreachable server says so', () async {
      final dio = Dio()
        ..httpClientAdapter = _ThrowingAdapter(
          const SocketException('no route'),
        );
      final client = LidarrClient(
        baseUrl: 'https://nowhere.example',
        apiKey: 'k',
        dio: dio,
      );
      await expectLater(
        client.status(),
        throwsA(
          isA<LidarrException>()
              .having((e) => e.statusCode, 'statusCode', isNull)
              .having((e) => e.message, 'message', contains("Can't reach")),
        ),
      );
    });
  });

  test('models read the fields the app shows', () {
    final album = LidarrAlbum.fromJson({
      'id': 5,
      'artistId': 2,
      'foreignAlbumId': 'rg-1',
      'title': 'Kid A',
      'monitored': true,
      'statistics': {
        'totalTrackCount': 10,
        'trackFileCount': 10,
        'percentOfTracks': 100,
      },
      'artist': {'id': 2, 'foreignArtistId': 'ar-1', 'artistName': 'Radiohead'},
    });

    expect(album.isAdded, isTrue);
    expect(album.isDownloaded, isTrue);
    expect(album.artist?.isAdded, isTrue);
    expect(
      LidarrAlbum.fromJson({'foreignAlbumId': 'x', 'title': 't'}).isAdded,
      isFalse,
    );
  });

  test('fixtures hold no API key', () {
    for (final file in Directory('test/fixtures/lidarr').listSync()) {
      final text = File(file.path).readAsStringSync();
      expect(
        RegExp(r'\b[0-9a-f]{32}\b').hasMatch(text),
        isFalse,
        reason: file.path,
      );
    }
  });
}

class _ThrowingAdapter implements HttpClientAdapter {
  _ThrowingAdapter(this.error);

  final Object error;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Future.error(error);

  @override
  void close({bool force = false}) {}
}
