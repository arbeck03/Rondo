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
      gap: Duration.zero,
      retryWait: Duration.zero,
    );
  });

  tearDown(() => octo.close());

  Future<Map<String, String>> resolve([
    List<TrackQuery>? of,
    int pressed = 0,
  ]) {
    final all = of ?? tracks;
    return resolver.resolveAlbum(
      album: 'Wireframe',
      albumArtist: 'Harbor Static',
      tracks: all,
      pressed: all[pressed].key,
      fill: {
        for (final (index, track) in all.indexed)
          if (index != pressed) track.key,
      },
    );
  }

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

  test('deleting a downloaded copy needs plugin v2, asked once', () async {
    expect(await client.canDeleteLocalSongs(), isFalse);

    octo.extensions = [
      {
        'name': 'octoFiesta',
        'versions': [1, 2],
      },
    ];
    final fresh = OctoClient(
      baseUrl: octo.base,
      credentials: client.credentials,
    );
    expect(await fresh.canDeleteLocalSongs(), isTrue);
    expect(await fresh.canDeleteLocalSongs(), isTrue);
    await fresh.deleteLocalSong('ext-1 song');

    expect(octo.count('getOpenSubsonicExtensions'), 2);
    expect(octo.queries.last.queryParameters['id'], 'ext-1 song');
    expect(octo.calls.last, 'deleteLocalSong');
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

  final tenTracks = [
    for (var i = 1; i <= 10; i++)
      TrackQuery(
        title: 'Song $i',
        artist: 'Harbor Static',
        album: 'Wireframe',
        trackNumber: i,
      ),
  ];

  /// Puts an album on the server holding all of [tenTracks] but [missing].
  void serveAlbum({Set<int> missing = const {}, String prefix = 'so'}) {
    octo.albumSearches['Harbor Static Wireframe'] = [
      {
        'id': 'al-1',
        'name': 'Wireframe',
        'artist': 'Harbor Static',
        'songCount': 10,
      },
    ];
    octo.albums['al-1'] = {
      'id': 'al-1',
      'name': 'Wireframe',
      'artist': 'Harbor Static',
      'song': [
        for (var i = 1; i <= 10; i++)
          if (!missing.contains(i)) octoSong('$prefix-$i', 'Song $i', track: i),
      ],
    };
  }

  List<String> searched() => [
    for (final uri in octo.queries)
      if (uri.path.endsWith('search3')) uri.queryParameters['query']!,
  ];

  test('ten tracks cost one search and one listing, then nothing', () async {
    serveAlbum();

    expect(await resolve(tenTracks), hasLength(10));
    expect(octo.calls, ['search3', 'getAlbum']);

    octo.calls.clear();
    expect(await resolve(tenTracks, 4), hasLength(10));
    expect(octo.calls, isEmpty);
  });

  test('one unmatched track costs one search, for it alone', () async {
    serveAlbum(missing: {7});
    octo.songSearches['Harbor Static Song 7'] = [
      octoSong('so-77', 'Song 7'),
    ];

    final ids = await resolve(tenTracks);

    expect(ids[tenTracks[6].key], 'so-77');
    expect(octo.calls, ['search3', 'getAlbum', 'search3']);
    expect(searched().last, 'Harbor Static Song 7');
  });

  test('searches never exceed two plus the unmatched tracks', () async {
    serveAlbum(missing: {1, 5, 9});
    // Answers that are not empty, and never the track.
    for (final title in [1, 5, 9]) {
      octo.songSearches['Harbor Static Song $title'] = [
        octoSong('other', 'Another'),
      ];
    }

    await resolve(tenTracks);

    // The album, both wordings for the pressed track, one for each other.
    expect(octo.count('search3'), 5);
    expect(octo.count('getAlbum'), 1);

    octo.calls.clear();
    await resolve(tenTracks);
    expect(octo.calls, isEmpty, reason: 'the misses are remembered');
  });

  test('a failed album lookup searches the pressed track only', () async {
    octo.albumSearches['Harbor Static Wireframe'] = [
      {'id': 'al-9', 'name': 'Elsewhere', 'artist': 'Someone', 'songCount': 1},
    ];

    await resolve(tenTracks, 2);

    expect(searched().first, 'Harbor Static Wireframe');
    expect(searched().skip(1).toSet(), {
      'Harbor Static Song 3',
      'Wireframe Song 3',
    });
  });

  test('presses at the same time share one album lookup', () async {
    serveAlbum();

    final both = await Future.wait([
      resolve(tenTracks, 1),
      resolve(tenTracks, 8),
    ]);

    expect(both.map((ids) => ids.length), [10, 10]);
    expect(octo.calls, ['search3', 'getAlbum']);
  });

  test('a stale ID costs one fresh album lookup', () async {
    serveAlbum();
    await resolve(tenTracks);
    serveAlbum(prefix: 'new');
    octo.calls.clear();

    expect(await resolver.refresh(tenTracks.first, failed: 'so-1'), 'new-1');
    expect(octo.calls, ['search3', 'getAlbum']);

    // Another queue entry with the old ID finds the new one cached.
    octo.calls.clear();
    expect(await resolver.refresh(tenTracks[1], failed: 'so-2'), 'new-2');
    expect(octo.calls, isEmpty);
  });

  test('a 429 or a 502 is retried once, with the same words', () async {
    serveAlbum();
    for (final status in [429, 502]) {
      octo.searchStatuses.add(status);
      final fresh = OctoResolver(
        client: client,
        cache: OctoIdCache(scope: 's|$status'),
        gap: Duration.zero,
        retryWait: Duration.zero,
      );
      octo.calls.clear();
      octo.queries.clear();

      await fresh.prepare(
        album: 'Wireframe',
        albumArtist: 'Harbor Static',
        tracks: tenTracks,
      );

      expect(octo.calls, ['search3', 'search3', 'getAlbum']);
      expect(searched().toSet(), {'Harbor Static Wireframe'});
    }
  });

  test('a server that stays busy is left alone', () async {
    octo.searchStatuses.addAll([429, 429, 429, 429, 429, 429]);

    await expectLater(resolve(tenTracks), throwsA(isA<OctoException>()));

    // The album and the pressed track, each asked twice at most.
    expect(octo.count('search3'), 4);
  });

  test('an empty answer is retried once and never remembered', () async {
    serveAlbum();
    // The album twice, the pressed track twice and its other wording once.
    octo.emptyAnswers = 5;
    expect(await resolve(tenTracks), isEmpty);
    expect(octo.count('search3'), 5);

    expect(await resolve(tenTracks), hasLength(10));
  });

  test('two recordings that cannot be told apart are not guessed', () async {
    const track = TrackQuery(title: 'Song', artist: 'Harbor Static');
    octo.songSearches['Harbor Static Song'] = [
      octoSong('short', 'Song', duration: 100),
      octoSong('long', 'Song', duration: 400),
    ];

    expect(await resolve([track]), isEmpty);
  });

  group('an album whose ID is known', () {
    const known = 'ext-deezer-album-7';

    void serveKnown({String name = 'Wireframe'}) => octo.albums[known] = {
      'id': known,
      'name': name,
      'artist': 'Harbor Static',
      'song': [
        for (var i = 1; i <= 10; i++) octoSong('dz-$i', 'Song $i', track: i),
      ],
    };

    Future<Map<String, String>> ask() => resolver.resolveAlbum(
      album: 'Wireframe',
      albumArtist: 'Harbor Static',
      tracks: tenTracks,
      pressed: tenTracks[2].key,
      octoId: OctoResolver.deezerAlbumId('7'),
    );

    test('is listed without a search', () async {
      serveKnown();
      expect((await ask())[tenTracks[2].key], 'dz-3');
      expect(octo.calls, ['getAlbum']);
    });

    test('is searched for when Octo does not know the ID', () async {
      serveAlbum();
      expect((await ask())[tenTracks[2].key], 'so-3');
      expect(octo.calls, ['getAlbum', 'search3', 'getAlbum']);
    });

    test('is searched for when the ID is of something else', () async {
      serveAlbum();
      serveKnown(name: 'Elsewhere');
      expect((await ask())[tenTracks[2].key], 'so-3');
    });

    test('costs a tap nothing more while it is prepared', () async {
      serveKnown();
      final (_, ids) = await (
        resolver.prepare(
          album: 'Wireframe',
          albumArtist: 'Harbor Static',
          tracks: tenTracks,
          octoId: known,
          search: false,
        ),
        ask(),
      ).wait;
      expect(ids[tenTracks[2].key], 'dz-3');
      expect(octo.calls, ['getAlbum']);
    });

    test('is not searched for ahead of a tap', () async {
      serveAlbum();
      await resolver.prepare(
        album: 'Wireframe',
        albumArtist: 'Harbor Static',
        tracks: tenTracks,
        octoId: known,
        search: false,
      );
      expect(octo.calls, ['getAlbum']);
      expect((await ask())[tenTracks[2].key], 'so-3');
    });
  });
}
