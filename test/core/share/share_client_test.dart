import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/share/share_client.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';

class _Fake implements HttpClientAdapter {
  _Fake(this.status, this.body);

  final int status;
  final String body;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const credentials = SubsonicCredentials(
    username: 'alex',
    token: 'tok',
    salt: 'salt',
  );

  ShareClient client(_Fake fake) => ShareClient(
    baseUrl: 'https://share.example.com/',
    credentials: credentials,
    dio: Dio()..httpClientAdapter = fake,
  );

  test('only plain https addresses are accepted', () {
    expect(
      ShareClient.normalizeUrl(' https://share.example.com/ '),
      'https://share.example.com',
    );
    expect(ShareClient.normalizeUrl('http://share.example.com'), isNull);
    expect(ShareClient.normalizeUrl('https://a@share.example.com'), isNull);
    expect(ShareClient.normalizeUrl('https://share.example.com?x=1'), isNull);
  });

  test('creates a link and sends the song and the source', () async {
    final fake = _Fake(201, '{"id":"abc","url":"https://share.example.com/s/abc"}');
    final link = await client(
      fake,
    ).create(albumId: 'al1', songId: 's2', sharedBy: 'Alex');
    expect(link, Uri.parse('https://share.example.com/s/abc'));
    final data = fake.last!.data as Map;
    expect(data['source'], 'navidrome');
    expect(data['albumId'], 'al1');
    expect(data['songId'], 's2');
    expect((data['credentials'] as Map)['t'], 'tok');
    expect(data.containsKey('title'), isFalse);
  });

  test('sends octo as the source for songs from Octo', () async {
    final fake = _Fake(201, '{"url":"https://share.example.com/s/x"}');
    await client(fake).create(songId: 'o1', octo: true);
    expect((fake.last!.data as Map)['source'], 'octo');
  });

  test('a refused login and a missing service are told apart', () async {
    await expectLater(
      client(_Fake(401, '{}')).create(albumId: 'a'),
      throwsA(
        isA<ShareException>().having((e) => e.error, 'error', ShareError.auth),
      ),
    );
    await expectLater(
      client(_Fake(502, '{}')).create(albumId: 'a'),
      throwsA(
        isA<ShareException>().having(
          (e) => e.error,
          'error',
          ShareError.unavailable,
        ),
      ),
    );
  });
}
