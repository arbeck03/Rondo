import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/octo_resolver.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_octo.dart';

void main() {
  late FakeOcto octo;
  late OctoClient client;
  late OctoResolver resolver;

  const tracks = [
    TrackQuery(
      title: 'Signal Path',
      artist: 'Harbor Static',
      album: 'Wireframe',
    ),
    TrackQuery(
      title: 'Ground Loop',
      artist: 'Harbor Static',
      album: 'Wireframe',
    ),
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    octo = await FakeOcto.start();
    client = OctoClient(
      baseUrl: octo.base,
      credentials: SubsonicCredentials.fromPassword(
        username: 'listener',
        password: 'hunter2',
      ),
    );
    resolver = OctoResolver(
      client: client,
      cache: OctoIdCache(scope: 's|u'),
    );
  });

  tearDown(() => octo.close());

  Future<Map<String, String>> resolve() => resolver.resolveAlbum(
    album: 'Wireframe',
    albumArtist: 'Harbor Static',
    tracks: tracks,
  );

  test('the address must be https and never doubles /rest', () {
    expect(
      OctoClient.normalizeUrl(' https://media.example.com/ '),
      'https://media.example.com',
    );
    expect(
      OctoClient.normalizeUrl('https://media.example.com/music/rest/'),
      'https://media.example.com/music',
    );
    expect(OctoClient.normalizeUrl('http://media.example.com'), isNull);
    expect(OctoClient.normalizeUrl('https://me:pw@media.example.com'), isNull);
    expect(OctoClient.normalizeUrl('media.example.com'), isNull);
  });

  test('requests carry token and salt, never the password', () async {
    await client.validate();

    expect(octo.calls, ['ping', 'getOpenSubsonicExtensions']);
    final sent = octo.queries.first.queryParameters;
    expect(sent.keys, containsAll(['u', 't', 's', 'v', 'c', 'f']));
    expect(sent['v'], '1.16.1');
    expect(sent['f'], 'json');
    expect(octo.queries.join(), isNot(contains('hunter2')));
  });

  test('an endpoint without the plugin fails the check', () async {
    octo.extensions = [
      {
        'name': 'songLyrics',
        'versions': [1],
      },
    ];

    await expectLater(client.validate(), throwsA(isA<OctoException>()));
  });

  test('errors carry no URL or credential', () async {
    await octo.close();

    final error = await client.validate().then<Object?>(
      (_) => null,
      onError: (Object error) => error,
    );

    expect('$error', 'OctoException(unavailable)');
  });

  test('the album is looked up once and matched track by track', () async {
    octo.albumSearches['Harbor Static Wireframe'] = [
      {'id': 'al-1', 'name': 'Wireframe', 'artist': 'Harbor Static'},
    ];
    octo.albums['al-1'] = {
      'id': 'al-1',
      'name': 'Wireframe',
      'artist': 'Harbor Static',
      'song': [
        octoSong('so-1', 'Signal Path'),
        octoSong('so-2', 'Ground Loop'),
      ],
    };

    expect((await resolve()).values, ['so-1', 'so-2']);
    expect(octo.calls, ['search3', 'getAlbum']);

    octo.calls.clear();
    expect((await resolve()).values, ['so-1', 'so-2']);
    expect(octo.calls, isEmpty, reason: 'the IDs are cached');
  });

  test('a track missing from the album is searched for by name', () async {
    octo.songSearches['Harbor Static Signal Path'] = [
      octoSong('so-9', 'Signal Path'),
    ];

    final ids = await resolve();

    expect(ids, {tracks.first.key: 'so-9'});
  });

  test('a stale ID is dropped and looked up again', () async {
    octo.songSearches['Harbor Static Signal Path'] = [
      octoSong('old', 'Signal Path'),
    ];
    await resolve();
    octo.songSearches['Harbor Static Signal Path'] = [
      octoSong('new', 'Signal Path'),
    ];

    expect(await resolver.refresh(tracks.first), 'new');
    expect(await resolver.cached(tracks.first), 'new');
  });
}
