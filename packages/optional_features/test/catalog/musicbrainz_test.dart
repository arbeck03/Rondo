import 'dart:convert';
import 'dart:io';

import 'package:optional_features/catalog.dart';
import 'package:test/test.dart';

import 'deezer_test.dart' show FakeDeezer, MemoryCache, fixture;

const usNirvana = '5b11f4ce-a62d-471e-81fc-a69a8278c7da';
const ukNirvana = '9282c8b4-ca0b-4c6b-b7e3-4f7762dfc4d6';
const nevermind = '1b022e01-4da6-387b-8658-8678046e4cef';
// The earliest single-disc digital release in the trimmed releases fixture;
// it is answered with the full release fixture.
const nevermindRelease = '08283094-dd62-4bd7-8884-0d072d19c8e6';

Map<String, Object?> mb(String name) =>
    jsonDecode(File('test/fixtures/musicbrainz/$name.json').readAsStringSync())
        as Map<String, Object?>;

MusicBrainzReply ok(Map<String, Object?> body) =>
    (status: 200, body: body, retryAfter: null);

const MusicBrainzReply notFound = (
  status: 404,
  body: {'error': 'Not Found'},
  retryAfter: null,
);

/// Answers MusicBrainz requests from [routes], keyed by path, or by
/// `path?name=value` for the first query value that has a route.
class FakeMusicBrainz {
  FakeMusicBrainz(this.routes);

  final Map<String, Object> routes;
  final calls = <String>[];
  final queries = <Map<String, String>>[];

  Future<MusicBrainzReply> call(String path, Map<String, String> query) async {
    calls.add(path);
    queries.add(query);
    for (final MapEntry(:key, :value) in query.entries) {
      final route = routes['$path?$key=$value'];
      if (route != null) return _reply(route);
    }
    final route = routes[path];
    return route == null ? notFound : _reply(route);
  }

  MusicBrainzReply _reply(Object route) => switch (route) {
    final MusicBrainzReply reply => reply,
    final List<MusicBrainzReply> replies => replies.removeAt(0),
    final Map<String, Object?> body => ok(body),
    _ => ok(mb(route as String)),
  };
}

MusicBrainzCatalogSource sourceWith(
  FakeMusicBrainz fake, {
  FakeDeezer? deezer,
  CatalogCacheStore? cache,
}) => MusicBrainzCatalogSource(
  api: MusicBrainzApi(fetch: fake.call, wait: (_) async {}),
  deezer: DeezerCatalogSource(
    api: DeezerApi(fetch: (deezer ?? FakeDeezer({})).call, wait: (_) async {}),
    cache: cache,
  ),
  cache: cache,
);

void main() {
  test('catalogSources puts MusicBrainz first and keeps Deezer', () {
    final sources = catalogSources();
    expect(sources.map((source) => source.id), ['musicbrainz', 'deezer']);
    expect(sources.first.brand.name, 'MusicBrainz');
  });

  group('artists', () {
    test('search keeps same-name artists apart by description', () async {
      final fake = FakeMusicBrainz({'artist': 'search_artist'});
      final artists = await sourceWith(fake).searchArtists('Nirvana');

      final named = artists.where((artist) => artist.name == 'Nirvana');
      expect(named.length, greaterThan(3));
      expect(named.first.id, usNirvana);
      expect(
        named.first.additionalData['disambiguation'],
        contains('US grunge'),
      );
      expect(named.first.pictureUrl, isNull);
    });

    test('search text is escaped for Lucene', () async {
      final fake = FakeMusicBrainz({
        'artist': {'artists': <Object>[]},
      });
      await sourceWith(fake).searchArtists('AC/DC');
      expect(fake.queries.single['query'], r'AC\/DC');
    });

    test('falls back to Deezer fuzzy search when MusicBrainz finds no artist', () async {
      final fake = FakeMusicBrainz({
        'artist': {'artists': <Object>[]},
      });
      final deezer = FakeDeezer({'search/artist': 'search_artist'});
      final artists = await sourceWith(
        fake,
        deezer: deezer,
      ).searchArtists('radihed');
      expect(artists, isNotEmpty);
      expect(artists.first.source, 'musicbrainz');
      expect(artists.first.id, startsWith('deezer:'));
    });

    test('a MusicBrainz id from the server is used without a search', () async {
      final fake = FakeMusicBrainz({'artist/$usNirvana': 'artist'});
      final found = await sourceWith(
        fake,
      ).findArtist('Nirvana', musicBrainzId: usNirvana);

      expect(found?.id, usNirvana);
      expect(fake.calls, ['artist/$usNirvana']);
    });

    test('album titles pick between artists who share a name', () async {
      final fake = FakeMusicBrainz({
        'artist': 'search_artist',
        'release-group?artist=$usNirvana': 'release_groups',
        'release-group': {'release-groups': <Object>[]},
      });
      final found = await sourceWith(
        fake,
      ).findArtist('Nirvana', albumTitles: ['Bleach', 'In Utero']);

      expect(found?.id, usNirvana);
    });

    test('a name nobody has is no match', () async {
      final fake = FakeMusicBrainz({'artist': 'search_artist'});
      expect(await sourceWith(fake).findArtist('Nirvana Tribute'), isNull);
    });

    test('artist detail takes photo and fans from its Deezer link', () async {
      final fake = FakeMusicBrainz({'artist/$usNirvana': 'artist'});
      final deezer = FakeDeezer({'artist/415': 'artist'});
      final artist = await sourceWith(fake, deezer: deezer).artist(usNirvana);

      expect(artist?.name, 'Nirvana');
      expect(artist?.pictureUrl, contains('dzcdn'));
      expect(artist?.fans, greaterThan(0));
      expect(artist?.additionalData['deezerId'], '415');
      expect(
        artist?.url.toString(),
        'https://musicbrainz.org/artist/$usNirvana',
      );
    });

    test('related artists come from Deezer and resolve when opened', () async {
      final fake = FakeMusicBrainz({
        'artist/$usNirvana': 'artist',
        'url?resource=https://www.deezer.com/artist/664': {
          'relations': [
            {
              'artist': {'id': ukNirvana, 'name': 'Pearl Jam'},
            },
          ],
        },
        'release-group?artist=$ukNirvana': 'release_groups',
      });
      final deezer = FakeDeezer({
        'artist/415': 'artist',
        'artist/415/related': 'related',
        'artist/664': 'artist',
      });
      final source = sourceWith(fake, deezer: deezer, cache: MemoryCache());

      final related = await source.relatedArtists(usNirvana, limit: 2);
      expect(related, hasLength(2));
      expect(related.first.source, 'musicbrainz');
      expect(related.first.id, 'deezer:664');

      expect(await source.albums('deezer:664'), isNotEmpty);
      expect(fake.queries.last['artist'], ukNirvana);
    });

    test('an artist without a Deezer link has no related artists', () async {
      final fake = FakeMusicBrainz({
        'artist/$usNirvana': {'id': usNirvana, 'name': 'Nirvana'},
      });
      expect(await sourceWith(fake).relatedArtists(usNirvana), isEmpty);
    });
  });

  group('albums', () {
    test('the discography maps types, dates and covers', () async {
      final fake = FakeMusicBrainz({'release-group': 'release_groups'});
      final albums = await sourceWith(fake).albums(usNirvana);
      CatalogAlbum named(String title) =>
          albums.firstWhere((album) => album.title == title);

      expect(albums, hasLength(47));
      expect(named('Nevermind').releaseType, CatalogReleaseType.album);
      expect(named('Nevermind').releaseDate, DateTime(1991, 9, 24));
      expect(named('Nevermind').artistName, 'Nirvana');
      expect(named('Nevermind').coverUrl, contains('coverartarchive.org'));
      expect(named('Blew').releaseType, CatalogReleaseType.ep);
      expect(named('Incesticide').releaseType, CatalogReleaseType.compilation);
      expect(named('Live at Reading').releaseType, CatalogReleaseType.live);
      expect(fake.queries.single['release-group-status'], 'website-default');
    });

    test('album detail lists the tracks of one release', () async {
      final fake = FakeMusicBrainz({
        'release-group/$nevermind': 'release_group',
        'release': 'releases',
        'release/$nevermindRelease': 'release',
      });
      final detail = await sourceWith(fake).album(nevermind);

      expect(detail!.album.id, nevermind);
      expect(detail.album.upc, '602527874609');
      expect(detail.album.additionalData['label'], isNotNull);
      expect(detail.tracks, hasLength(13));
      final first = detail.tracks.first;
      expect(first.title, 'Smells Like Teen Spirit');
      expect(first.trackNumber, 1);
      expect(first.discNumber, 1);
      expect(first.isrc, 'USGF19942501');
      expect(first.duration, greaterThan(const Duration(minutes: 4)));
      expect(first.hasPreview, isFalse);
    });

    test('the album of one release keeps that release\'s tracks', () async {
      final group = mb('release_group')..remove('artist-credit');
      final fake = FakeMusicBrainz({
        'release/$nevermindRelease': {
          ...mb('release'),
          'release-group': group,
        },
      });
      final detail = await sourceWith(
        fake,
      ).albumOfRelease(nevermindRelease);

      expect(fake.calls, ['release/$nevermindRelease']);
      expect(fake.queries.single['inc'], contains('release-groups'));
      expect(detail!.album.id, nevermind);
      expect(detail.album.artistName, 'Nirvana');
      expect(detail.album.additionalData['releaseId'], mb('release')['id']);
      expect(detail.tracks, hasLength(13));
      expect(detail.tracks.first.title, 'Smells Like Teen Spirit');
    });

    test('an unknown release has no album', () async {
      expect(
        await sourceWith(FakeMusicBrainz({})).albumOfRelease(nevermindRelease),
        isNull,
      );
    });

    test('previews come from Deezer through another barcode', () async {
      final fake = FakeMusicBrainz({
        'release-group/$nevermind': 'release_group',
        'release': 'releases',
        'release/$nevermindRelease': 'release',
      });
      final release = mb('release');
      final tracks = [
        for (final track
            in ((release['media']! as List).first as Map)['tracks'] as List)
          {
            'id': 900 + ((track as Map)['position'] as int),
            'title': track['title'],
            'duration': 200,
            'track_position': track['position'],
            'disk_number': 1,
            'isrc': ((track['recording'] as Map)['isrcs'] as List).first,
            'preview': 'https://cdnt-preview.dzcdn.net/x.mp3',
          },
      ];
      final deezer = FakeDeezer({
        'album/upc:00602547866967': {'id': 77},
        'album/77': {...fixture('album'), 'id': 77},
        'album/77/tracks': {'data': tracks, 'total': tracks.length},
        'track/901': 'track',
      });
      final source = sourceWith(fake, deezer: deezer);
      final detail = await source.album(nevermind);

      expect(deezer.calls.first, 'album/upc:602527874609');
      expect(detail!.tracks.every((track) => track.hasPreview), isTrue);
      expect(detail.tracks.first.id, 'deezer:901');
      expect(detail.tracks.first.additionalData['recordingId'], isNotEmpty);
      expect((await source.previewUrl('deezer:901'))?.scheme, 'https');
      expect(await source.previewUrl(detail.tracks.first.isrc!), isNull);
    });

    test('album search is Deezer, for its ranking', () async {
      final deezer = FakeDeezer({'search/album': 'search_album'});
      final albums = await sourceWith(
        FakeMusicBrainz({}),
        deezer: deezer,
      ).searchAlbums('ok computer');
      expect(albums.first.source, 'deezer');
    });

    test('an unknown album is null', () async {
      expect(await sourceWith(FakeMusicBrainz({})).album(nevermind), isNull);
    });

    test(
      'the typical release is official, fewest discs, digital, earliest',
      () {
        Map<String, Object?> release(
          String id, {
          String status = 'Official',
          String date = '2000',
          List<String> formats = const ['CD'],
        }) => {
          'id': id,
          'status': status,
          'date': date,
          'media': [
            for (final format in formats) {'format': format},
          ],
        };
        final picked = MusicBrainzCatalogSource.pickRelease([
          release('bootleg', status: 'Bootleg', date: '1990'),
          release('box', formats: ['CD', 'CD'], date: '1991'),
          release('cd', date: '1991'),
          release('digital', formats: ['Digital Media'], date: '2011'),
        ]);
        expect(picked?['id'], 'digital');
        expect(MusicBrainzCatalogSource.pickRelease(const []), isNull);
      },
    );
  });

  group('helpers', () {
    test('release types', () {
      CatalogReleaseType type(
        String? primary, [
        List<String> more = const [],
      ]) => MusicBrainzCatalogSource.releaseTypeOf(primary, more);
      expect(type('Album'), CatalogReleaseType.album);
      expect(type('Album', ['Soundtrack']), CatalogReleaseType.album);
      expect(type('Single'), CatalogReleaseType.single);
      expect(type('Album', ['Compilation', 'Live']), CatalogReleaseType.live);
      expect(type('Album', ['Remix']), CatalogReleaseType.other);
      expect(type('Broadcast'), CatalogReleaseType.other);
    });

    test('partial dates', () {
      expect(MusicBrainzCatalogSource.parseDate('1991'), DateTime(1991));
      expect(MusicBrainzCatalogSource.parseDate('1991-09'), DateTime(1991, 9));
      expect(MusicBrainzCatalogSource.parseDate(''), isNull);
    });

    test('previews match by ISRC, then position, then title', () {
      CatalogTrack track(
        String id,
        String title, {
        int? number,
        String? isrc,
        bool preview = false,
      }) => CatalogTrack(
        source: 'x',
        id: id,
        title: title,
        duration: Duration.zero,
        trackNumber: number,
        discNumber: 1,
        isrc: isrc,
        hasPreview: preview,
      );
      final matched = MusicBrainzCatalogSource.matchPreviews(
        [
          track('a', 'One', number: 1, isrc: 'X1'),
          track('b', 'Two (Remastered)', number: 2),
          track('c', 'Three', number: 3),
        ],
        [
          track('7', 'Something else', number: 9, isrc: 'x1', preview: true),
          track('8', 'Two', number: 2, preview: true),
          track('9', 'Three', number: 7),
        ],
      );
      expect(matched.map((track) => track.id), ['deezer:7', 'deezer:8', 'c']);
    });

    test('isMusicBrainzId', () {
      expect(MusicBrainzCatalogSource.isMusicBrainzId(usNirvana), isTrue);
      expect(MusicBrainzCatalogSource.isMusicBrainzId('415'), isFalse);
    });
  });

  group('api', () {
    test('a busy reply is retried after the pause it asks for', () async {
      final waits = <Duration>[];
      final fake = FakeMusicBrainz({
        'artist/$usNirvana': [
          (status: 503, body: null, retryAfter: const Duration(seconds: 2)),
          ok({'id': usNirvana, 'name': 'Nirvana'}),
        ],
      });
      final api = MusicBrainzApi(
        fetch: fake.call,
        wait: (d) async => waits.add(d),
      );
      final json = await api.get('artist/$usNirvana');

      expect(json['name'], 'Nirvana');
      expect(waits, contains(const Duration(seconds: 2)));
    });

    test('requests are spaced a second apart', () async {
      var now = DateTime(2026);
      final waits = <Duration>[];
      final api = MusicBrainzApi(
        fetch: FakeMusicBrainz({'x': <String, Object?>{}}).call,
        clock: () => now,
        wait: (d) async {
          waits.add(d);
          now = now.add(d);
        },
      );
      await api.get('x');
      await api.get('x');
      expect(waits, [const Duration(milliseconds: 1100)]);
    });

    test('not found is null for find and an error for get', () async {
      final api = MusicBrainzApi(
        fetch: FakeMusicBrainz({}).call,
        wait: (_) async {},
      );
      expect(await api.find('artist/x'), isNull);
      expect(
        () => api.get('artist/x'),
        throwsA(isA<MusicBrainzApiException>()),
      );
    });
  });
}
