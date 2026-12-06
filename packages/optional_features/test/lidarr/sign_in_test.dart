import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:optional_features/lidarr.dart';
import 'package:test/test.dart';

typedef Handler = ResponseBody Function(RequestOptions options);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final Handler handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody reply(
  int status, {
  String body = '',
  Map<String, List<String>> headers = const {},
}) => ResponseBody.fromString(body, status, headers: headers);

const _initialize = '{"apiRoot": "/api/v1", "apiKey": "abc123"}';

(LidarrSignIn, _Adapter) signInWith(Handler handler) {
  final adapter = _Adapter(handler);
  return (LidarrSignIn(dio: Dio()..httpClientAdapter = adapter), adapter);
}

void main() {
  test('forms login: signs in, reads the key with the cookie', () async {
    final (signIn, adapter) = signInWith((options) {
      final path = options.uri.path;
      if (path == '/login') {
        final data = options.data as Map;
        if (data['password'] != 'right') {
          return reply(
            302,
            headers: {
              'location': ['/login?loginFailed=true'],
            },
          );
        }
        return reply(
          302,
          headers: {
            'location': ['/'],
            'set-cookie': ['LidarrAuth=session; path=/; httponly'],
          },
        );
      }
      if (options.headers['Cookie'] == 'LidarrAuth=session') {
        return reply(200, body: _initialize);
      }
      return reply(
        302,
        headers: {
          'location': ['/login'],
        },
      );
    });

    final key = await signIn.apiKey(
      url: 'lidarr.example',
      username: 'admin',
      password: 'right',
    );

    expect(key, 'abc123');
    expect(
      adapter.requests.first.uri.toString(),
      'https://lidarr.example/initialize.json',
    );
    expect(adapter.requests[1].uri.path, '/login');

    await expectLater(
      signIn.apiKey(url: 'lidarr.example', username: 'admin', password: 'no'),
      throwsA(
        isA<LidarrException>().having(
          (e) => e.isUnauthorized,
          'isUnauthorized',
          isTrue,
        ),
      ),
    );
  });

  test('no authentication: the key is read straight away', () async {
    final (signIn, adapter) = signInWith((_) => reply(200, body: _initialize));

    expect(
      await signIn.apiKey(url: 'http://nas:8686', username: '', password: ''),
      'abc123',
    );
    expect(adapter.requests, hasLength(1));
  });

  test('basic authentication sends the login as a header', () async {
    final (signIn, _) = signInWith((options) {
      final auth = options.headers['Authorization'];
      if (auth == 'Basic YWRtaW46cmlnaHQ=') {
        return reply(200, body: _initialize);
      }
      return reply(
        401,
        headers: {
          'www-authenticate': ['Basic realm="Lidarr"'],
        },
      );
    });

    expect(
      await signIn.apiKey(url: 'nas', username: 'admin', password: 'right'),
      'abc123',
    );
    await expectLater(
      signIn.apiKey(url: 'nas', username: 'admin', password: 'wrong'),
      throwsA(isA<LidarrException>()),
    );
  });

  test('an empty address fails without a request', () async {
    final (signIn, adapter) = signInWith((_) => reply(500));
    await expectLater(
      signIn.apiKey(url: ' ', username: 'a', password: 'b'),
      throwsA(isA<LidarrException>()),
    );
    expect(adapter.requests, isEmpty);
  });
}
