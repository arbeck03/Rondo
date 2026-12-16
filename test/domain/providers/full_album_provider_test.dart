import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/full_album_provider.dart';

CatalogAlbum _album(String title, {String artist = 'Green Day', int? tracks}) =>
    CatalogAlbum(
      source: 'deezer',
      id: title,
      title: title,
      releaseType: CatalogReleaseType.album,
      artistName: artist,
      additionalData: {'tracks': ?tracks},
    );

CatalogTrack _track(int number, String title, {int seconds = 200}) =>
    CatalogTrack(
      source: 'musicbrainz',
      id: 't$number',
      title: title,
      duration: Duration(seconds: seconds),
      trackNumber: number,
      discNumber: 1,
    );

LibraryItem _song(String title, {int number = 0, int seconds = 200}) =>
    LibraryItem(
      id: 'song-$title',
      name: title,
      kind: ItemKind.song,
      indexNumber: number,
      duration: Duration(seconds: seconds),
    );

void main() {
  group('closestCatalogAlbum', () {
    test('the same title wins, edition notes and all', () {
      final found = closestCatalogAlbum(
        [
          _album('American Idiot', tracks: 13),
          _album('American Idiot (Deluxe)', tracks: 22),
        ],
        title: 'American Idiot (Deluxe)',
        artist: 'Green Day',
        songCount: 1,
      );
      expect(found?.title, 'American Idiot (Deluxe)');
    });

    test('without the exact title, the smallest edition that holds the '
        'songs', () {
      final found = closestCatalogAlbum(
        [
          _album('Demon Days (Deluxe)', artist: 'Gorillaz', tracks: 20),
          _album('Demon Days (Live)', artist: 'Gorillaz', tracks: 15),
        ],
        title: 'Demon Days [2005]',
        artist: 'Gorillaz',
        songCount: 16,
      );
      expect(found?.title, 'Demon Days (Deluxe)');
    });

    test('another artist\'s album of the same name is no match', () {
      final found = closestCatalogAlbum(
        [_album('Nevermind', artist: 'Someone Else')],
        title: 'Nevermind',
        artist: 'Nirvana',
        songCount: 1,
      );
      expect(found, isNull);
    });
  });

  group('fullAlbumRows', () {
    final detail = CatalogAlbumDetail(
      album: _album('Album'),
      tracks: [
        _track(1, 'Intro'),
        _track(2, 'Song (Remastered 2011)'),
        _track(3, 'Outro'),
      ],
    );

    test('owned songs take their place; the rest are missing', () {
      final rows = fullAlbumRows(detail, [_song('Outro', number: 3)]);
      expect(rows, hasLength(3));
      expect(rows[0].song, isNull);
      expect(rows[0].track?.title, 'Intro');
      expect(rows[1].song, isNull);
      expect(rows[2].song?.name, 'Outro');
    });

    test('a song titled without the version note still counts as owned '
        'when it is the only one', () {
      final rows = fullAlbumRows(detail, [_song('Song', number: 2)]);
      expect(rows[1].song?.name, 'Song');
    });

    test('a song of another length is not the same track', () {
      final rows = fullAlbumRows(detail, [_song('Intro', seconds: 400)]);
      expect(rows.first.song, isNull);
      // It is still listed, after the album's own tracks.
      expect(rows.last.track, isNull);
      expect(rows.last.song?.name, 'Intro');
    });

    test('songs the catalogue does not list follow at the end', () {
      final rows = fullAlbumRows(detail, [
        _song('Intro', number: 1),
        _song('Bonus Track', number: 14),
      ]);
      expect(rows, hasLength(4));
      expect(rows.first.song?.name, 'Intro');
      expect(rows.last.track, isNull);
      expect(rows.last.song?.name, 'Bonus Track');
    });
  });
}
