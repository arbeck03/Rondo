import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/api/subsonic/subsonic_api.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_envelope_interceptor.dart';
import 'package:jplayer/src/presentation/utils/save_failure.dart';

import 'subsonic_test_support.dart';

/// Saving a playlist sends its songs in the body; not every address the
/// server is reached by lets that through.
void main() {
  late HttpServer server;
  late SubsonicClient client;
  late List<String> saved;

  /// Answers a save instead of the server itself.
  late bool Function(HttpRequest request) before;

  void answer(HttpRequest request, Map<String, Object?> body) =>
      request.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(body));

  setUp(() async {
    saved = [];
    before = (_) => false;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decodeStream(request);
      final method = request.uri.pathSegments.last;
      if (method == 'getOpenSubsonicExtensions') {
        answer(
          request,
          subsonicOk({
            'openSubsonicExtensions': [
              {
                'name': 'formPost',
                'versions': [1],
              },
            ],
          }),
        );
      } else if (!before(request)) {
        final query = request.method == 'POST'
            ? Uri(query: body).queryParametersAll
            : request.uri.queryParametersAll;
        saved = query['songId'] ?? const [];
        answer(request, subsonicOk({}));
      }
      await request.response.close();
    });
    final dio = Dio();
    SubsonicEnvelopeInterceptor.install(dio);
    client = SubsonicClient(
      dio: dio,
      baseUrl: 'http://127.0.0.1:${server.port}',
      userId: 'me',
      token: 'tok:salt',
      deviceId: 'test',
    );
  });

  tearDown(() => server.close(force: true));

  Future<void> save() =>
      client.replacePlaylistItems(playlistId: 'p', itemIds: ['a', 'b', 'c']);

  for (final status in [301, 302, 307, 308]) {
    test('a $status to the same host is followed with the songs', () async {
      before = (request) {
        if (request.uri.pathSegments.first == 'music') return false;
        request.response
          ..statusCode = status
          ..headers.set('location', '/music${request.uri.path}');
        return true;
      };
      await save();
      expect(saved, ['a', 'b', 'c']);
    });
  }

  test('a proxy that refuses a body gets the songs in the address', () async {
    before = (request) {
      if (request.method == 'GET') return false;
      request.response.statusCode = 405;
      return true;
    };
    await save();
    expect(saved, ['a', 'b', 'c']);
  });

  test('a redirect without end stops', () async {
    var asked = 0;
    before = (request) {
      asked++;
      request.response
        ..statusCode = 308
        ..headers.set('location', '/again$asked${request.uri.path}');
      return true;
    };
    await expectLater(save(), throwsA(isA<DioException>()));
    expect(asked, lessThan(20));
  });

  test('the login is not posted to another host', () async {
    final asked = <String>[];
    before = (request) {
      asked.add('${request.method} ${request.headers.host}');
      request.response
        ..statusCode = 308
        ..headers.set(
          'location',
          'http://localhost:${server.port}${request.uri.path}',
        );
      return true;
    };
    final api = SubsonicApi(Dio(), baseUrl: 'http://127.0.0.1:${server.port}');
    await expectLater(
      api.replacePlaylist('p', ['a']),
      throwsA(isA<DioException>()),
    );
    expect(asked, ['POST 127.0.0.1']);
  });

  test('the server’s own refusal is final, and its reason shown', () async {
    var asked = 0;
    before = (request) {
      asked++;
      answer(request, subsonicFailed(0, 'database is locked'));
      return true;
    };
    final s = await S.load(const Locale('en'));
    await expectLater(
      save(),
      throwsA(
        predicate<Object>(
          (error) => saveFailureText(s, error).contains('database is locked'),
        ),
      ),
    );
    expect(asked, 1);
  });
}
