import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:mocktail/mocktail.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

void main() {
  late MockHttpClientAdapter adapter;
  late ListenBrainzClient client;

  setUpAll(() {
    registerFallbackValue(RequestOptions());
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    client = ListenBrainzClient()..dio.httpClientAdapter = adapter;
  });

  void respond(
    int status,
    Object body, {
    Map<String, List<String>> headers = const {},
  }) {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer(
      (_) async => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          ...headers,
        },
      ),
    );
  }

  RequestOptions sentRequest() =>
      verify(() => adapter.fetch(captureAny(), any(), any())).captured.single
          as RequestOptions;

  test('validateToken returns the user name for a valid token', () async {
    respond(200, {'code': 200, 'valid': true, 'user_name': 'alex'});

    final name = await client.validateToken('secret');

    expect(name, 'alex');
    final request = sentRequest();
    expect(request.method, 'GET');
    expect(
      request.uri.toString(),
      'https://api.listenbrainz.org/1/validate-token',
    );
    expect(request.headers['Authorization'], 'Token secret');
  });

  test('validateToken uses a custom API URL', () async {
    respond(200, {'code': 200, 'valid': true, 'user_name': 'alex'});

    await client.validateToken('secret', apiUrl: 'http://lb.local:8100');

    expect(
      sentRequest().uri.toString(),
      'http://lb.local:8100/1/validate-token',
    );
  });

  test('validateToken flags a server that is not ListenBrainz', () async {
    final notListenBrainz = throwsA(isA<NotListenBrainzServerException>());

    respond(404, {'detail': 'Not Found'});
    await expectLater(client.validateToken('secret'), notListenBrainz);

    respond(200, {'status': 'ok'});
    await expectLater(client.validateToken('secret'), notListenBrainz);

    when(() => adapter.fetch(any(), any(), any())).thenAnswer(
      (_) async => ResponseBody.fromString(
        '<html></html>',
        200,
        headers: {
          Headers.contentTypeHeader: ['text/html'],
        },
      ),
    );
    await expectLater(client.validateToken('secret'), notListenBrainz);
  });

  test('normalizeApiUrl defaults, adds a scheme and trims the version', () {
    expect(
      ListenBrainzClient.normalizeApiUrl('  '),
      ListenBrainzClient.defaultApiUrl,
    );
    expect(
      ListenBrainzClient.normalizeApiUrl('lb.example.com/'),
      'https://lb.example.com',
    );
    expect(
      ListenBrainzClient.normalizeApiUrl('http://lb.local:8100/1/'),
      'http://lb.local:8100',
    );
    expect(ListenBrainzClient.normalizeApiUrl('ftp://lb.local'), isNull);
    expect(ListenBrainzClient.normalizeApiUrl('https://'), isNull);
  });

  test('validateToken rejects a token the server marks invalid', () async {
    respond(200, {'code': 200, 'valid': false, 'message': 'Invalid token.'});

    await expectLater(
      client.validateToken('bad'),
      throwsA(
        isA<ScrobbleException>().having(
          (e) => e.isUnauthorized,
          'isUnauthorized',
          isTrue,
        ),
      ),
    );
  });

  test('submitListens posts the listen type and payload as JSON', () async {
    respond(200, {'status': 'ok'});
    final listen = {
      'listened_at': 1,
      'track_metadata': {'artist_name': 'A', 'track_name': 'B'},
    };

    await client.submitListens(
      token: 'secret',
      listenType: ListenType.single,
      payload: [listen],
    );

    final request = sentRequest();
    expect(request.method, 'POST');
    expect(
      request.uri.toString(),
      'https://api.listenbrainz.org/1/submit-listens',
    );
    expect(request.headers['Authorization'], 'Token secret');
    expect(request.data, {
      'listen_type': 'single',
      'payload': [listen],
    });
  });

  test('maps rate limiting to a retry delay', () async {
    respond(
      429,
      {'code': 429, 'error': 'Too many requests'},
      headers: {
        'X-RateLimit-Reset-In': ['7'],
      },
    );

    await expectLater(
      client.submitListens(
        token: 't',
        listenType: ListenType.import,
        payload: const [],
      ),
      throwsA(
        isA<ScrobbleException>()
            .having((e) => e.isRateLimited, 'isRateLimited', isTrue)
            .having(
              (e) => e.retryAfter,
              'retryAfter',
              const Duration(seconds: 7),
            )
            .having((e) => e.message, 'message', 'Too many requests'),
      ),
    );
  });

  test('topRecordingsForArtist reads the public popularity endpoint', () async {
    respond(200, [
      {
        'recording_mbid': 'mb-roads',
        'recording_name': 'Roads',
        'total_listen_count': 100,
      },
      {
        'recording_mbid': 'mb-glory',
        'recording_name': 'Glory Box',
        'total_listen_count': 90,
      },
    ]);

    final recordings = await client.topRecordingsForArtist('artist-mbid');

    expect(recordings.map((r) => r.mbid), ['mb-roads', 'mb-glory']);
    final request = sentRequest();
    expect(request.method, 'GET');
    expect(
      request.uri.toString(),
      'https://api.listenbrainz.org/1/popularity/top-recordings-for-artist/artist-mbid',
    );
    expect(request.headers.containsKey('Authorization'), isFalse);
  });

  test(
    'topRecordingsForArtist returns nothing for an unexpected body',
    () async {
      respond(200, {'error': 'nope'});

      expect(await client.topRecordingsForArtist('artist-mbid'), isEmpty);
    },
  );

  test('maps HTTP statuses onto scrobble failures', () {
    expect(ScrobbleException.fromStatus(401, 'nope').isUnauthorized, isTrue);
    expect(ScrobbleException.fromStatus(400, 'bad').isRejected, isTrue);
    expect(ScrobbleException.fromStatus(429, 'slow').isRateLimited, isTrue);
    final server = ScrobbleException.fromStatus(503, 'down');
    expect(server.isRejected, isFalse);
    expect(server.failure, ScrobbleFailure.unavailable);
    expect(
      ScrobbleException.fromStatus(null, 'offline').failure,
      ScrobbleFailure.unavailable,
    );
  });

  group('recommendation sources', () {
    test('similarArtists reads names, ids and scores', () async {
      respond(200, [
        {'name': 'Air', 'artist_mbid': 'air-id', 'score': 4772},
        {'name': 'broken'},
      ]);
      final similar = await client.similarArtists('royksopp-id');
      expect(similar.single.name, 'Air');
      expect(similar.single.mbid, 'air-id');
      expect(similar.single.score, 4772);
      expect(
        sentRequest().uri.toString(),
        startsWith(
          'https://labs.api.listenbrainz.org/similar-artists/json'
          '?artist_mbids=royksopp-id&algorithm=',
        ),
      );
    });

    test('playlistsCreatedFor reads titles and playlist ids', () async {
      respond(200, {
        'playlists': [
          {
            'playlist': {
              'title': 'Daily Jams for alex, 2026-12-08 Tue',
              'identifier': 'https://listenbrainz.org/playlist/p-1',
            },
          },
        ],
      });
      final playlists = await client.playlistsCreatedFor('alex');
      expect(playlists.single.title, startsWith('Daily Jams'));
      expect(playlists.single.mbid, 'p-1');
    });

    test('playlistTracks reads artist, title and recording id', () async {
      respond(200, {
        'playlist': {
          'track': [
            {
              'creator': 'Apparat',
              'title': 'DAWAN',
              'identifier': ['https://musicbrainz.org/recording/rec-1'],
            },
          ],
        },
      });
      final tracks = await client.playlistTracks('p-1');
      expect(tracks.single.artist, 'Apparat');
      expect(tracks.single.title, 'DAWAN');
      expect(tracks.single.recordingMbid, 'rec-1');
    });
  });

  group('userListens', () {
    test('pages with max_ts and returns the listens', () async {
      respond(200, {
        'payload': {
          'count': 1,
          'listens': [
            {
              'listened_at': 1700000000,
              'track_metadata': {'artist_name': 'Morphine'},
            },
          ],
        },
      });

      final listens = await client.userListens('a user', maxTs: 1700000100);

      expect(listens.single['listened_at'], 1700000000);
      expect(
        sentRequest().uri.toString(),
        'https://api.listenbrainz.org/1/user/a%20user/listens'
        '?count=1000&max_ts=1700000100',
      );
    });
  });

  group('userStats', () {
    test('returns the payload and sends range and count', () async {
      respond(200, {
        'payload': {
          'artists': [
            {'artist_name': 'Morphine', 'listen_count': 19},
          ],
          'total_artist_count': 71,
        },
      });

      final payload = await client.userStats(
        'a user',
        'artists',
        range: 'this_month',
        count: 25,
      );

      expect(payload?['total_artist_count'], 71);
      final request = sentRequest();
      expect(
        request.uri.toString(),
        'https://api.listenbrainz.org/1/stats/user/a%20user/artists'
        '?range=this_month&count=25',
      );
      expect(request.headers['Authorization'], isNull);
    });

    test('returns null while stats are not calculated (204)', () async {
      when(() => adapter.fetch(any(), any(), any())).thenAnswer(
        (_) async => ResponseBody.fromString('', 204),
      );

      final payload = await client.userStats(
        'alex',
        'listening-activity',
        range: 'this_week',
        token: 'secret',
      );

      expect(payload, isNull);
      final request = sentRequest();
      expect(request.uri.queryParameters, {'range': 'this_week'});
      expect(request.headers['Authorization'], 'Token secret');
    });

    test('throws on a server error', () async {
      respond(500, {'error': 'boom'});

      await expectLater(
        client.userStats('alex', 'artists', range: 'all_time'),
        throwsA(isA<ScrobbleException>()),
      );
    });
  });
}
