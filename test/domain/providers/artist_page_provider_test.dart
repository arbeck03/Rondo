import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';

CatalogTopTrack top(String id, String title, {int seconds = 200}) =>
    CatalogTopTrack(
      track: CatalogTrack(
        source: 'deezer',
        id: id,
        title: title,
        duration: Duration(seconds: seconds),
      ),
      album: CatalogAlbum(
        source: 'deezer',
        id: 'a$id',
        title: 'Album $id',
        releaseType: CatalogReleaseType.album,
      ),
    );

LibraryItem song(String id, String title, {int seconds = 200}) => LibraryItem(
  id: id,
  name: title,
  kind: ItemKind.song,
  duration: Duration(seconds: seconds),
);

void main() {
  group('ownedSongOf', () {
    test('matches the same title of about the same length', () {
      final found = ownedSongOf(top('1', 'Breakwater').track, [
        song('s1', 'Undertow'),
        song('s2', 'Breakwater', seconds: 205),
      ]);
      expect(found?.id, 's2');
    });

    test('ignores a song of very different length', () {
      final found = ownedSongOf(top('1', 'Breakwater').track, [
        song('s2', 'Breakwater', seconds: 400),
      ]);
      expect(found, isNull);
    });

    test('takes the one song with the same base title', () {
      final found = ownedSongOf(top('1', 'Get Lucky (Radio Edit)').track, [
        song('s1', 'Get Lucky'),
      ]);
      expect(found?.id, 's1');
    });

    test('does not guess between two versions', () {
      final found = ownedSongOf(top('1', 'Get Lucky (Radio Edit)').track, [
        song('s1', 'Get Lucky (Live)'),
        song('s2', 'Get Lucky (Remix)'),
      ]);
      expect(found, isNull);
    });
  });

  group('popularTracks', () {
    test('keeps Deezer order and pairs each track with the library', () {
      final tracks = popularTracks(
        [top('1', 'Harbour Lights'), top('2', 'Cold Quay')],
        [song('s2', 'Cold Quay')],
      );
      expect(tracks.map((t) => t.title), ['Harbour Lights', 'Cold Quay']);
      expect(tracks.first.inLibrary, isFalse);
      expect(tracks.last.song?.id, 's2');
    });

    test('lists a song once when Deezer has it on several releases', () {
      final tracks = popularTracks(
        [top('1', 'Get Lucky'), top('2', 'Get Lucky (Radio Edit)')],
        const [],
      );
      expect(tracks, hasLength(1));
      expect(tracks.single.top?.track.id, '1');
    });

    test('gives one library song to one track only', () {
      final tracks = popularTracks(
        [top('1', 'Night Ferry'), top('2', 'Ferryman')],
        [song('s1', 'Night Ferry')],
      );
      expect(tracks.first.song?.id, 's1');
      expect(tracks.last.song, isNull);
    });
  });

  group('releasesOutsideLibrary', () {
    CatalogAlbum album(String id, String title, int year) => CatalogAlbum(
      source: 'deezer',
      id: id,
      title: title,
      releaseType: CatalogReleaseType.album,
      releaseDate: DateTime(year),
    );
    LibraryItem owned(String title) =>
        LibraryItem(id: title, name: title, kind: ItemKind.album);

    test('leaves out every edition of an album the library has', () {
      final missing = releasesOutsideLibrary(
        [
          album('1', 'Homework (25th Anniversary Edition)', 2022),
          album('2', 'Discovery', 2001),
        ],
        [owned('Homework')],
      );
      expect(missing.map((a) => a.title), ['Discovery']);
    });

    test('lists a missing album once, as its first edition, newest first', () {
      final missing = releasesOutsideLibrary([
        album('1', 'Random Access Memories (Drumless Edition)', 2023),
        album('2', 'Random Access Memories', 2013),
        album('3', 'TRON: Legacy', 2010),
        album('4', 'Alive 2007', 2007),
      ], const []);
      expect(missing.map((a) => a.id), ['2', '3', '4']);
    });

    test('finds the library copy of any edition', () {
      final copy = libraryCopyOf(
        album('1', 'Glass Harbor (Deluxe Edition)', 2026),
        [owned('Night Ferry'), owned('Glass Harbor')],
      );
      expect(copy?.name, 'Glass Harbor');
    });
  });

  group('covers the server shares between releases', () {
    LibraryItem album(String id, String name, String art) => LibraryItem(
      id: id,
      name: name,
      kind: ItemKind.album,
      images: ImageRefs(primary: art),
    );
    LibraryItem song(String id, String albumId, String art) => LibraryItem(
      id: id,
      name: id,
      kind: ItemKind.song,
      albumId: albumId,
      images: ImageRefs(primary: art, albumPrimary: 'al-$albumId'),
    );
    // Linkin Park on a real server: singles without a cover of their own all
    // show one picture of the artist's folder.
    final albums = [
      album('ht', 'Hybrid Theory', 'al-ht_133eed01'),
      album('pc', 'Papercut', 'al-pc_00634712'),
      album('tc', 'The Catalyst', 'al-tc_00634712'),
      album('us', 'Unshatter', 'al-us_00634712'),
    ];

    test('finds releases showing the same picture', () {
      expect(releasesWithSharedCover(albums), {'pc', 'tc', 'us'});
      expect(releasesWithSharedCover(albums.take(2)), isEmpty);
    });

    test("uses a song's own picture, else Deezer's cover", () {
      final covers = betterReleaseCovers(
        albums: albums,
        songs: [
          song('1', 'pc', 'mf-1_abc'),
          song('2', 'tc', 'al-tc_00634712'),
          song('3', 'ht', 'mf-3_def'),
        ],
        deezer: [
          const CatalogAlbum(
            source: 'deezer',
            id: '642966',
            title: 'The Catalyst',
            releaseType: CatalogReleaseType.ep,
            coverUrl: 'https://cdn.example/catalyst.jpg',
          ),
        ],
        songArt: (song) => Uri.parse('https://server/${song.images.primary}'),
      );
      expect(covers, {
        'pc': Uri.parse('https://server/mf-1_abc'),
        'tc': Uri.parse('https://cdn.example/catalyst.jpg'),
      });
    });
  });

  group('withDeezerCovers', () {
    CatalogAlbum release(
      String source,
      String title, {
      String? cover,
      CatalogReleaseType type = CatalogReleaseType.album,
    }) => CatalogAlbum(
      source: source,
      id: '$source:$title',
      title: title,
      releaseType: type,
      coverUrl: cover,
    );

    test('gives MusicBrainz releases the cover Deezer has', () {
      final mb = [
        release(
          'musicbrainz',
          'Десятилетие (live at Adrenaline Stadium)',
          cover: 'https://coverartarchive.org/release-group/a/front-500',
          type: CatalogReleaseType.live,
        ),
        release('musicbrainz', 'Лід', cover: 'https://coverartarchive.org/b'),
        release(
          'musicbrainz',
          'Nowhere',
          cover: 'https://coverartarchive.org/c',
        ),
      ];
      final deezer = [
        release('deezer', 'Лід', cover: 'https://dz/lid.jpg'),
        release(
          'deezer',
          'Десятилетие (Live At Adrenaline Stadium)',
          cover: 'https://dz/live.jpg',
        ),
      ];
      final result = withDeezerCovers(mb, deezer);
      expect(result.map((a) => a.coverUrl), [
        'https://dz/live.jpg',
        'https://dz/lid.jpg',
        'https://coverartarchive.org/c',
      ]);
      expect(result.first.id, mb.first.id);
      expect(result.first.releaseType, CatalogReleaseType.live);
    });

    test('takes the cover of another edition when no title matches', () {
      final result = withDeezerCovers(
        [release('musicbrainz', 'Homework (25th Anniversary Edition)')],
        [release('deezer', 'Homework', cover: 'https://dz/homework.jpg')],
      );
      expect(result.single.coverUrl, 'https://dz/homework.jpg');
    });

    test('prefers the exact title over another edition', () {
      final result = withDeezerCovers(
        [release('musicbrainz', 'Слэм и депрессия')],
        [
          release(
            'deezer',
            'Слэм и депрессия (Deluxe Edition)',
            cover: 'https://dz/deluxe.jpg',
          ),
          release('deezer', 'Слэм и депрессия', cover: 'https://dz/slam.jpg'),
        ],
      );
      expect(result.single.coverUrl, 'https://dz/slam.jpg');
    });
  });
}
