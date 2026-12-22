import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';

void main() {
  final client = OctoClient(
    baseUrl: 'https://octo.example',
    credentials: const SubsonicCredentials.plain(
      username: 'listener',
      password: 'secret',
    ),
  );

  test('a stream is the file as it is without a bit rate cap', () {
    final query = client.streamUri('ext-1').queryParameters;
    expect(query['id'], 'ext-1');
    expect(query.containsKey('maxBitRate'), isFalse);
    expect(query.containsKey('format'), isFalse);
  });

  test('a bit rate cap asks for MP3 at most that rate', () {
    final query = client.streamUri('ext-1', maxBitRate: 192).queryParameters;
    expect(query['format'], 'mp3');
    expect(query['maxBitRate'], '192');
  });
}
