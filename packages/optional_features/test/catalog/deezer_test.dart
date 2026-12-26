import 'dart:convert';
import 'dart:io';

import 'package:optional_features/catalog.dart';
import 'package:test/test.dart';

Map<String, Object?> fixture(String name) =>
    jsonDecode(File('test/fixtures/deezer/$name.json').readAsStringSync())
        as Map<String, Object?>;

class FakeDeezer {
  FakeDeezer(this.routes);

  final Map<String, Object> routes;
  final calls = <String>[];

  Future<Map<String, Object?>> call(
    String path,
    Map<String, String> query,
  ) async {
    final index = query['index'];
    final key = index == null || index == '0' ? path : '$path@$index';
    calls.add(key);
    final route = routes[key] ?? routes[path];
    if (route == null) return fixture('error');
    if (route is Map<String, Object?>) return route;
    if (route is List<Map<String, Object?>>) return route.removeAt(0);
    return fixture(route as String);
  }
}

class MemoryCache implements CatalogCacheStore {
  final entries = <String, CatalogCacheEntry>{};

  @override
  Future<CatalogCacheEntry?> read(String source, String key) async =>
      entries['$source/$key'];

  @override
  Future<void> write(
    String source,
    String key,
    String json, {
    required DateTime expires,
  }) async {
    entries['$source/$key'] = CatalogCacheEntry(
      json: json,
      fetchedAt: DateTime.now(),
      expires: expires,
    );
  }
}

DeezerCatalogSource sourceWith(
  FakeDeezer fake, {
  CatalogCacheStore? cache,
  DateTime Function()? clock,
}) => DeezerCatalogSource(
  api: DeezerApi(fetch: fake.call, wait: (_) async {}),
  cache: cache,
  clock: clock,
);

void main() {
  group('mapping', () {
    test('artist search reads id, name, picture, fans and link', () async {
      final fake = FakeDeezer({'search/artist': 'search_artist'});
      final artists = await sourceWith(fake).searchArtists('radiohead');

      final first = artists.first;
      expect(first.source, 'deezer');
      expect(first.id, '399');
      expect(first.name, 'Radiohead');
      expect(first.fans, greaterThan(1000000));
      expect(first.pictureUrl, contains('dzcdn'));
      expect(first.url.toString(), contains('deezer.com'));
    });

    test('album search reads the artist name and release type', () async {
      final fake = FakeDeezer({'search/album': 'search_album'});
      final albums = await sourceWith(fake).searchAlbums('ok computer');

      expect(albums.first.title, 'OK Computer');
      expect(albums.first.artistName, 'Radiohead');
      expect(albums.first.releaseType, CatalogReleaseType.album);
      expect(albums.first.coverUrl, isNotNull);
    });

    test('an empty query sends nothing', () async {
      final fake = FakeDeezer({});
      expect(await sourceWith(fake).searchArtists('  '), isEmpty);
      expect(await sourceWith(fake).searchAlbums(''), isEmpty);
      expect(fake.calls, isEmpty);
    });

    test('album detail has the barcode and numbered tracks', () async {
      final fake = FakeDeezer({
        'album/14879699': 'album',
        'album/14879699/tracks': 'album_tracks',
      });
      final detail = await sourceWith(fake).album('14879699');

      expect(detail!.album.upc, '634904078164');
      expect(detail.album.releaseDate, DateTime(1997, 6, 17));
      expect(detail.album.additionalData['tracks'], 12);
      expect(detail.tracks, hasLength(12));
      final first = detail.tracks.first;
      expect(first.trackNumber, 1);
      expect(first.discNumber, 1);
      expect(first.isrc, 'GBAYE9701274');
      expect(first.hasPreview, isTrue);
      expect(first.duration, greaterThan(Duration.zero));
    });

    test('an unknown album is null', () async {
      final fake = FakeDeezer({});
      expect(await sourceWith(fake).album('1'), isNull);
    });

    test('artist albums follow next links to the end', () async {
      final fake = FakeDeezer({
        'artist/399': 'artist',
        'artist/399/albums': {
          ...fixture('albums_page1'),
          'total': 4,
        },
        'artist/399/albums@2': {
          ...fixture('albums_page2'),
          'total': 4,
          'next': null,
        },
      });
      final albums = await sourceWith(fake).albums('399');

      expect(albums, hasLength(4));
      expect(albums.every((album) => album.artistName == 'Radiohead'), isTrue);
      expect(fake.calls, contains('artist/399/albums@2'));
    });

    test('related artists are limited', () async {
      final fake = FakeDeezer({'artist/399/related': 'related'});
      final related = await sourceWith(fake).relatedArtists('399', limit: 2);
      expect(related, hasLength(2));
      expect(related.first.name, isNotEmpty);
    });

    test('preview comes fresh from the track', () async {
      final fake = FakeDeezer({'track/1': 'track'});
      final source = sourceWith(fake, cache: MemoryCache());
      final first = await source.previewUrl('1');
      await source.previewUrl('1');

      expect(first.toString(), startsWith('https://'));
      expect(fake.calls.where((call) => call == 'track/1'), hasLength(2));
    });

    test('record types map to release types', () {
      expect(DeezerCatalogSource.releaseTypeOf('ep'), CatalogReleaseType.ep);
      expect(
        DeezerCatalogSource.releaseTypeOf('single'),
        CatalogReleaseType.single,
      );
      expect(
        DeezerCatalogSource.releaseTypeOf('compile'),
        CatalogReleaseType.compilation,
      );
      expect(
        DeezerCatalogSource.releaseTypeOf(null),
        CatalogReleaseType.album,
      );
    });
  });

  group('cache', () {
    test('a second search is served from the cache until it expires', () async {
      var now = DateTime(2026, 12, 6);
      final fake = FakeDeezer({'search/artist': 'search_artist'});
      final source = sourceWith(fake, cache: MemoryCache(), clock: () => now);

      await source.searchArtists('Radiohead');
      final cached = await source.searchArtists('radiohead');
      expect(cached.first.name, 'Radiohead');
      expect(fake.calls, hasLength(1));

      now = now.add(const Duration(days: 2));
      await source.searchArtists('radiohead');
      expect(fake.calls, hasLength(2));
    });

    test('a broken cache entry is reloaded', () async {
      final cache = MemoryCache();
      await cache.write(
        'deezer',
        'artist:399',
        '{"nonsense": true}',
        expires: DateTime(2100),
      );
      final fake = FakeDeezer({'artist/399': 'artist'});
      final artist = await sourceWith(fake, cache: cache).artist('399');
      expect(artist?.name, 'Radiohead');
    });
  });

  group('findArtist', () {
    CatalogArtist artist(String id, String name, int fans) =>
        CatalogArtist(source: 'deezer', id: id, name: name, fans: fans);

    Map<String, Object?> searchOf(List<CatalogArtist> artists) => {
      'data': [
        for (final a in artists)
          {'id': int.parse(a.id), 'name': a.name, 'nb_fan': a.fans},
      ],
    };

    Map<String, Object?> albumsOf(List<String> titles) => {
      'data': [
        for (final (i, title) in titles.indexed)
          {'id': i + 1, 'title': title, 'record_type': 'album'},
      ],
      'total': titles.length,
    };

    test('no exact name match returns null', () async {
      final fake = FakeDeezer({
        'search/artist': searchOf([artist('1', 'Radiohead Tribute', 10)]),
      });
      expect(await sourceWith(fake).findArtist('Radiohead'), isNull);
    });

    test('a single exact match wins, ignoring case and punctuation', () async {
      final fake = FakeDeezer({
        'search/artist': searchOf([
          artist('1', 'AC/DC', 10),
          artist('2', 'AC/DC Tribute', 99),
        ]),
      });
      expect((await sourceWith(fake).findArtist('ac dc'))?.id, '1');
    });

    test('shared names are settled by album titles', () async {
      final fake = FakeDeezer({
        'search/artist': searchOf([
          artist('1', 'Low', 900),
          artist('2', 'Low', 50),
        ]),
        'artist/1': {'id': 1, 'name': 'Low'},
        'artist/2': {'id': 2, 'name': 'Low'},
        'artist/1/albums': albumsOf(['Bass Music']),
        'artist/2/albums': albumsOf([
          'Things We Lost in the Fire',
          'Double Negative',
        ]),
      });
      final found = await sourceWith(
        fake,
      ).findArtist('Low', albumTitles: ['Double Negative']);
      expect(found?.id, '2');
    });

    test('without album titles the most followed wins', () async {
      final fake = FakeDeezer({
        'search/artist': searchOf([
          artist('1', 'Low', 50),
          artist('2', 'Low', 900),
        ]),
      });
      expect((await sourceWith(fake).findArtist('Low'))?.id, '2');
    });
  });

  group('api', () {
    test('a quota reply is retried once after a pause', () async {
      final waits = <Duration>[];
      final fake = FakeDeezer({
        'artist/399': [
          {
            'error': {'code': 4, 'message': 'Quota limit exceeded'},
          },
          fixture('artist'),
        ],
      });
      final api = DeezerApi(fetch: fake.call, wait: (d) async => waits.add(d));
      final json = await api.get('artist/399');

      expect(json['name'], 'Radiohead');
      expect(waits, [const Duration(seconds: 5)]);
    });

    test('other errors throw a CatalogException', () async {
      final fake = FakeDeezer({
        'x': {
          'error': {'code': 100, 'message': 'boom'},
        },
      });
      final api = DeezerApi(fetch: fake.call, wait: (_) async {});
      await expectLater(api.get('x'), throwsA(isA<CatalogException>()));
    });

    test('transport failures become DeezerApiException', () async {
      final api = DeezerApi(
        fetch: (_, _) async => throw const SocketException('offline'),
      );
      await expectLater(api.get('x'), throwsA(isA<DeezerApiException>()));
    });

    test('the limiter waits once the window is full', () async {
      var now = DateTime(2026);
      final waits = <Duration>[];
      final api = DeezerApi(
        fetch: (_, _) async => const {'ok': true},
        maxRequests: 2,
        clock: () => now,
        wait: (d) async {
          waits.add(d);
          now = now.add(d);
        },
      );
      await api.get('a');
      now = now.add(const Duration(seconds: 1));
      await api.get('b');
      await api.get('c');

      expect(waits, [const Duration(seconds: 4)]);
    });
  });

  group('top tracks kept', () {
    Map<String, Object?> page(String title) => {
      'data': [
        {
          'id': 1,
          'title': title,
          'duration': 200,
          'artist': {'name': 'Daft Punk'},
          'album': {'id': 10, 'title': 'Album 10'},
        },
      ],
    };

    test('are there after a day, then read anew', () async {
      final cache = MemoryCache();
      var now = DateTime.now();
      final fake = FakeDeezer({
        'artist/27/top': [page('Old'), page('New')],
      });
      final source = sourceWith(fake, cache: cache, clock: () => now);
      expect(await source.savedTopTracks('27'), isNull);
      await source.topTracks('27');
      expect((await source.savedTopTracks('27'))!.fresh, isTrue);

      now = now.add(const Duration(days: 3));
      final saved = (await source.savedTopTracks('27'))!;
      expect(saved.fresh, isFalse);
      expect(saved.tracks.single.track.title, 'Old');
      expect((await source.topTracks('27')).single.track.title, 'New');
      expect(fake.calls, hasLength(2));

      now = now.add(const Duration(days: 91));
      expect(await source.savedTopTracks('27'), isNull);
    });

    test('an empty answer does not replace them', () async {
      final cache = MemoryCache();
      var now = DateTime.now();
      final source = sourceWith(
        FakeDeezer({
          'artist/27/top': [
            page('Old'),
            {'data': <Object>[]},
          ],
        }),
        cache: cache,
        clock: () => now,
      );
      await source.topTracks('27');
      now = now.add(const Duration(days: 2));
      expect(await source.topTracks('27'), isEmpty);
      expect((await source.savedTopTracks('27'))!.tracks, hasLength(1));
    });
  });

  group('artistKnownBy', () {
    FakeDeezer deezer(List<String> names, {String album = 'Hurry Up'}) =>
        FakeDeezer({
          'search/artist': {
            'data': [
              for (final (index, name) in names.indexed)
                {'id': index + 1, 'name': name, 'nb_fan': 10},
            ],
          },
          'artist/1': {'id': 1, 'name': names.first},
          'artist/1/albums': {
            'data': [
              {'id': 5, 'title': album, 'record_type': 'album'},
            ],
          },
        });

    test('needs the one name and a release in common', () async {
      final found = await sourceWith(
        deezer(['M83', 'M83 Tribute']),
      ).artistKnownBy('M83', albumTitles: ['hurry up']);
      expect(found?.id, '1');
    });

    test('is not sure between two of the same name', () async {
      final found = await sourceWith(
        deezer(['Nirvana', 'NIRVANA']),
      ).artistKnownBy('Nirvana', albumTitles: ['Hurry Up']);
      expect(found, isNull);
    });

    test('is not sure without a release in common', () async {
      final found = await sourceWith(
        deezer(['M83']),
      ).artistKnownBy('M83', albumTitles: ['Something else']);
      expect(found, isNull);
    });

    test('does not go by titles anyone may use', () async {
      for (final title in ['Greatest Hits', 'Live', 'M83', 'The Best Of 2']) {
        final found = await sourceWith(
          deezer(['M83'], album: title),
        ).artistKnownBy('M83', albumTitles: [title]);
        expect(found, isNull, reason: title);
      }
    });
  });

  group('top tracks', () {
    Map<String, Object?> track(int id, String title, int album) => {
      'id': id,
      'title': title,
      'duration': 200,
      'preview': 'https://cdnt-preview.dzcdn.net/$id.mp3',
      'artist': {'id': 27, 'name': 'Daft Punk'},
      'album': {
        'id': album,
        'title': 'Album $album',
        'cover_xl': 'https://cdn-images.dzcdn.net/$album.jpg',
      },
    };

    test('reads each track with its album, most played first', () async {
      final fake = FakeDeezer({
        'artist/27/top': {
          'data': [
            track(1, 'One More Time', 10),
            track(2, 'Get Lucky', 20),
            {'id': 3, 'title': 'No album'},
          ],
        },
      });
      final top = await sourceWith(fake).topTracks('27');

      expect(top.map((t) => t.track.title), ['One More Time', 'Get Lucky']);
      expect(top.first.track.duration, const Duration(seconds: 200));
      expect(top.first.track.hasPreview, isTrue);
      expect(top.first.album.id, '10');
      expect(top.first.album.title, 'Album 10');
      expect(top.first.album.artistName, 'Daft Punk');
      expect(top.first.album.coverUrl, contains('10.jpg'));
    });

    test('is cached', () async {
      final fake = FakeDeezer({
        'artist/27/top': {
          'data': [track(1, 'One More Time', 10)],
        },
      });
      final source = sourceWith(fake, cache: MemoryCache());
      await source.topTracks('27');
      final again = await source.topTracks('27');

      expect(again.single.track.title, 'One More Time');
      expect(fake.calls, ['artist/27/top']);
    });
  });
}
