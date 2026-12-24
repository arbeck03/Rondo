import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';

LibraryItem _song(String album, int number, {String artist = 'Marlow Vance'}) =>
    LibraryItem(
      id: '$album-$number',
      name: '$album song $number',
      kind: ItemKind.song,
      albumId: album,
      albumName: album,
      albumArtist: artist,
      artists: [ArtistRef(id: artist, name: artist)],
      indexNumber: number,
      duration: const Duration(minutes: 4),
    );

PlayedSong _play(LibraryItem song, DateTime at) =>
    (song: song, at: at, elsewhere: false);

void main() {
  final a = [for (var i = 1; i <= 10; i++) _song('a', i)];
  final b = [for (var i = 1; i <= 10; i++) _song('b', i, artist: 'Ilse')];
  final albums = albumsOf([...a, ...b]);
  final monday = DateTime(2026, 12, 21, 20);

  test('a day has its length, its albums and one part per album', () {
    final journal = ListeningJournal(
      from: DateTime(2026, 12, 21),
      to: DateTime(2026, 12, 22),
      albums: albums,
      plays: [
        for (final (i, song) in a.indexed)
          _play(song, monday.add(Duration(minutes: 4 * i))),
        _play(b.first, monday.add(const Duration(hours: 2))),
        _play(b.first, DateTime(2026, 12, 22, 8)),
      ],
    );
    expect(journal.length, const Duration(minutes: 44));
    expect(journal.albumCount, 2);
    expect(journal.parts, hasLength(2));
    expect(journal.parts.first.length, const Duration(minutes: 40));
    expect(journal.sittings.first.isWhole, isTrue);
    expect(journal.sittings.last.different, 1);
    expect(journal.hours[0][20], 10);
    expect(journal.hours[0][22], 1);
  });

  test('a year ranks albums by how often they went through, artists by time '
      'and songs by plays', () {
    final journal = ListeningJournal(
      from: DateTime(2026),
      to: DateTime(2027),
      albums: albums,
      plays: [
        for (var day = 1; day <= 3; day++)
          for (final song in a) _play(song, DateTime(2026, 3, day, 20)),
        for (var i = 0; i < 40; i++)
          _play(b.first, DateTime(2026, 5, 1, 10, 4 * i)),
      ],
    );
    expect(journal.topAlbums.first.album.id, 'a');
    expect(journal.topAlbums.first.listens, 3);
    expect(journal.topAlbums.first.alwaysEvening, isTrue);
    expect(journal.topArtists.first.name, 'Ilse');
    expect(journal.topArtists.first.topSongPlays, 40);
    expect(journal.topSongs.first.song.id, 'b-1');
    expect(journal.months[2].plays, hasLength(30));
  });

  test('ListenBrainz adds what this computer does not know, once', () {
    final at = DateTime(2026, 12, 21, 9);
    HistoryListen listen(String title, DateTime at, {String? album}) =>
        HistoryListen(
          listenedAt: at.millisecondsSinceEpoch ~/ 1000,
          artists: const [(name: 'Marlow Vance', mbid: null)],
          artistCredit: 'Marlow Vance',
          trackName: title,
          albumName: album,
        );
    final elsewhere = playedElsewhere(LibraryIndex(a), [
      listen('Not in the library', at, album: 'Far'),
      listen('a song 2', at.add(const Duration(hours: 1))),
      listen('a song 1', monday.add(const Duration(seconds: 20))),
    ]);
    final merged = mergePlayed([_play(a.first, monday)], elsewhere);

    expect(
      [for (final play in merged) play.song.name],
      ['Not in the library', 'a song 2', 'a song 1'],
    );
    expect(merged[1].song.id, 'a-2');
    expect([for (final play in merged) play.elsewhere], [true, true, false]);
    expect(merged.first.song.duration, typicalTrackLength);
    expect(sittingsOf(merged, albums).first.isElsewhere, isTrue);
  });
}
