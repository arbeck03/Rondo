import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/library/check_up.dart';
import 'package:jplayer/src/domain/models/models.dart';

LibraryItem _song(
  int number, {
  int? disc,
  int bitRate = 900000,
  String container = 'flac',
  int? year = 1999,
  List<String> genres = const ['Ambient'],
}) => LibraryItem(
  id: '$disc-$number',
  name: 'Song $number',
  kind: ItemKind.song,
  indexNumber: number,
  discNumber: disc,
  productionYear: year,
  genres: genres,
  audioSources: [AudioSourceInfo(bitRate: bitRate, container: container)],
);

HistoryAlbum _album(
  String id,
  List<LibraryItem> songs, {
  String name = 'Tidewater',
  String artist = 'Mara Lind',
}) => HistoryAlbum(
  item: LibraryItem(
    id: id,
    name: name,
    kind: ItemKind.album,
    albumArtist: artist,
  ),
  songs: songs,
);

void main() {
  test('a complete album has nothing to point out', () {
    final result = checkUp([
      _album('a', [_song(1), _song(2), _song(3)]),
    ]);
    expect(result.values.expand((list) => list), isEmpty);
  });

  test('gaps, per disc', () {
    expect(missingNumbers([_song(1), _song(2), _song(5)]), ['3', '4']);
    expect(
      missingNumbers([
        _song(1, disc: 1),
        _song(2, disc: 1),
        _song(1, disc: 2),
        _song(3, disc: 2),
      ]),
      ['2-2'],
    );
  });

  test('a few picked songs, no numbers, and 101-style numbers are no gap', () {
    expect(missingNumbers([_song(4), _song(9)]), isEmpty);
    expect(missingNumbers([_song(0), _song(0), _song(0)]), isEmpty);
    expect(missingNumbers([_song(101), _song(102), _song(103)]), isEmpty);
  });

  test('low quality counts lossy files under 192 kbps', () {
    final result = checkUp([
      _album('a', [
        _song(1, bitRate: 128000, container: 'mp3'),
        _song(2, bitRate: 160000, container: 'mp3'),
        _song(3, bitRate: 192000, container: 'mp3'),
      ]),
      _album('b', [
        _song(1, bitRate: 150000),
        _song(2, bitRate: 0, container: 'mp3'),
      ], name: 'Other'),
    ])[CheckUpKind.quality]!;
    expect(result.single.album.id, 'a');
    expect((result.single.count, result.single.rate), (2, 128));
  });

  test('the same album twice, but not an edition or another artist', () {
    final result = checkUp([
      _album('a', [_song(1)]),
      _album('b', [_song(1, container: 'mp3', bitRate: 320000)]),
      _album('c', [_song(1)], name: 'Tidewater (Deluxe)'),
      _album('d', [_song(1)], artist: 'Someone'),
    ])[CheckUpKind.twice]!;
    expect([for (final f in result) f.album.id], ['a', 'b']);
    expect(
      [for (final f in result) f.formats],
      [
        {'FLAC'},
        {'MP3'},
      ],
    );
  });

  test('a single named like its album is no copy of it', () {
    final songs = [for (var i = 1; i <= 12; i++) _song(i)];
    final result = checkUp([
      _album('album', songs),
      _album('single', [_song(1), _song(2)]),
    ])[CheckUpKind.twice]!;
    expect(result, isEmpty);
    final again = checkUp([
      _album('album', songs),
      _album('single', [_song(1), _song(2)]),
      _album('copy', songs.take(11).toList()),
    ])[CheckUpKind.twice]!;
    expect([for (final f in again) f.album.id], ['album', 'copy']);
  });

  test('no year or genre only when no song has it', () {
    final result = checkUp([
      _album('a', [_song(1, year: null, genres: const []), _song(2)]),
      _album('b', [_song(1, year: null)], name: 'B'),
      _album('c', [_song(1, genres: const [])], name: 'C'),
    ])[CheckUpKind.tags]!;
    expect(
      [for (final f in result) (f.album.id, f.noYear, f.noGenre)],
      [('b', true, false), ('c', false, true)],
    );
  });

  test('the text file names what is wrong with what', () {
    final text = checkUpText(
      checkUp([
        _album('a', [_song(1), _song(3), _song(4)]),
      ]),
      title: (kind) => kind.name,
      detail: (_, finding) => finding.missing.join(', '),
    );
    expect(text, 'gaps (1)\n- Mara Lind: Tidewater (2)\n');
  });
}
