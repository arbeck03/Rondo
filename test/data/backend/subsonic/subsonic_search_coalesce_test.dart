import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';

import 'subsonic_test_support.dart';

void main() {
  late SubsonicFakeServer server;
  late SubsonicClient client;

  setUpAll(registerSubsonicFallbacks);

  setUp(() {
    server = SubsonicFakeServer();
    client = SubsonicClient(
      dio: server.dio,
      baseUrl: 'http://music.local:4533',
      userId: 'joe',
      token: 'tok:salt',
      deviceId: 'device-1',
    );
  });

  test('coalesces concurrent songs, albums, and artists search3 calls into one', () async {
    server.ok('search3', {
      'searchResult3': {
        'song': [childJson('s1')],
        'album': [albumJson('al1')],
        'artist': [
          {'id': 'ar1', 'name': 'Radiohead'},
        ],
      },
    });

    const query = SearchQuery(term: 'radiohead', libraryId: '1');
    final results = await Future.wait([
      client.searchSongs(query),
      client.searchAlbums(query),
      client.searchArtists(query),
    ]);

    expect(results[0].items.map((i) => i.id), ['s1']);
    expect(results[1].items.map((i) => i.id), ['al1']);
    expect(results[2].items.map((i) => i.id), ['ar1']);

    final calls = server.calls('search3');
    expect(calls, hasLength(1));
    final params = calls.single.queryParameters;
    expect(params['query'], 'radiohead');
    expect(params['songCount'], '${query.limit}');
    expect(params['albumCount'], '${query.limit}');
    expect(params['artistCount'], '${query.limit}');
    expect(params['musicFolderId'], '1');
  });

  test('sends only requested counts when a single category is searched', () async {
    server.ok('search3', {
      'searchResult3': {
        'artist': [
          {'id': 'ar1', 'name': 'Radiohead'},
        ],
      },
    });

    const query = SearchQuery(term: 'radiohead');
    final page = await client.searchArtists(query);

    expect(page.items.map((i) => i.id), ['ar1']);
    final params = server.calls('search3').single.queryParameters;
    expect(params['artistCount'], '${query.limit}');
    expect(params['albumCount'], '0');
    expect(params['songCount'], '0');
  });
}
