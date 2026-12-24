import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/domain/models/models.dart';

final _now = DateTime(2026, 12, 22, 20);

List<LibraryItem> _album(
  String id, {
  int songs = 10,
  String artist = 'Marlow Vance',
  String genre = 'Indie',
  int year = 2024,
}) => [
  for (var i = 1; i <= songs; i++)
    LibraryItem(
      id: '$id-$i',
      name: 'Song $i',
      kind: ItemKind.song,
      albumId: id,
      albumName: id,
      albumArtist: artist,
      genres: [genre],
      productionYear: year,
      indexNumber: i,
      duration: const Duration(minutes: 4),
    ),
];

List<PlayedSong> _play(List<LibraryItem> songs, DateTime at, {int? count}) => [
  for (final (i, song) in songs.take(count ?? songs.length).indexed)
    (song: song, at: at.add(Duration(minutes: 4 * i)), elsewhere: false),
];

ComesBackRules _rules(
  List<List<LibraryItem>> albums,
  List<PlayedSong> plays, {
  DateTime? now,
  bool southern = false,
}) => ComesBackRules(
  albums: albumsOf([for (final album in albums) ...album]),
  plays: plays,
  now: now ?? _now,
  southern: southern,
);

void main() {
  test('half of an album in one sitting is a play, less is not', () {
    final album = _album('a');
    final albums = albumsOf(album);
    final at = DateTime(2026, 5, 1, 20);
    expect(
      sittingsOf(_play(album, at, count: 5), albums).single.isAlbumPlay,
      isTrue,
    );
    expect(
      sittingsOf(_play(album, at, count: 4), albums).single.isAlbumPlay,
      isFalse,
    );
    final split = [
      ..._play(album, at, count: 3),
      ..._play(
        album.skip(3).toList(),
        at.add(const Duration(hours: 5)),
        count: 3,
      ),
    ];
    expect(sittingsOf(split, albums).map((s) => s.isAlbumPlay), [false, false]);
  });

  test('a year ago today, within three days', () {
    final a = _album('a');
    final b = _album('b');
    final c = _album('c');
    final due = _rules(
      [a, b, c],
      [
        ..._play(a, DateTime(2025, 12, 22, 19)),
        ..._play(b, DateTime(2024, 12, 25, 19)),
        ..._play(c, DateTime(2025, 12, 26, 19)),
      ],
    ).due();
    expect(
      [for (final d in due) (d.album.id, d.kind, d.year)],
      [
        ('a', ComeBackKind.yearAgo, 1),
        ('b', ComeBackKind.yearAgo, 2),
      ],
    );
  });

  test('a year ago works over new year', () {
    final a = _album('a');
    final due = _rules(
      [a],
      _play(a, DateTime(2025, 12, 31, 19)),
      now: DateTime(2027, 1, 2, 9),
    ).due();
    expect((due.single.kind, due.single.year), (ComeBackKind.yearAgo, 1));
  });

  test('not since June needs eight plays and 120 quiet days', () {
    final a = _album('a');
    List<PlayedSong> plays(int times, DateTime last) => [
      for (var i = 0; i < times; i++)
        ..._play(a, last.subtract(Duration(days: 9 * i))),
    ];
    final due = _rules([a], plays(8, DateTime(2026, 6, 10, 19))).due();
    expect(due.single.kind, ComeBackKind.notSince);
    expect((due.single.count, due.single.date!.month), (8, 6));
    expect(_rules([a], plays(7, DateTime(2026, 6, 10, 19))).due(), isEmpty);
    expect(_rules([a], plays(8, DateTime(2026, 9, 10, 19))).due(), isEmpty);
  });

  test('nine times in May, then never', () {
    final a = _album('a');
    final may = [
      for (var i = 1; i <= 9; i++) ..._play(a, DateTime(2026, 5, 2 * i, 19)),
    ];
    final due = _rules([a], may).due();
    expect((due.single.kind, due.single.count), (ComeBackKind.burst, 9));
    // Played once more in August: the claim would no longer be true.
    final again = _rules([a], [...may, ..._play(a, DateTime(2026, 8, 3, 19))]);
    expect(again.due().where((d) => d.kind == ComeBackKind.burst), isEmpty);
  });

  test('always in winter, and only in winter', () {
    final a = _album('a');
    final winters = [
      ..._play(a, DateTime(2024, 1, 20, 19)),
      ..._play(a, DateTime(2024, 12, 5, 19)),
      ..._play(a, DateTime(2026, 1, 10, 19)),
    ];
    final due = _rules([a], winters).due();
    expect(due.single.kind, ComeBackKind.season);
    expect((due.single.season, due.single.count), (Season.winter, 3));
    expect(_rules([a], winters, now: DateTime(2026, 7, 1)).due(), isEmpty);
    expect(
      _rules(
        [a],
        [
          ...winters,
          ..._play(a, DateTime(2025, 6, 1, 19)),
          ..._play(a, DateTime(2025, 7, 1, 19)),
        ],
      ).due(),
      isEmpty,
    );
    expect(
      _rules([a], winters, southern: true).due().single.season,
      Season.summer,
    );
  });

  test('never finished names the last song heard', () {
    final a = _album('a');
    final due = _rules([a], _play(a, DateTime(2026, 11, 20, 19), count: 5));
    expect(
      (due.due().single.kind, due.due().single.count),
      (
        ComeBackKind.unfinished,
        5,
      ),
    );
    expect(
      _rules([a], _play(a, DateTime(2026, 11, 20, 19), count: 9)).due(),
      isEmpty,
    );
    expect(
      _rules([a], _play(a, DateTime(2026, 12, 12, 19), count: 5)).due(),
      isEmpty,
    );
  });

  test('goes with today: the same artist, else a close genre', () {
    final today = _album('today', year: 2024);
    final same = _album('same', year: 2019);
    final near = _album('near', artist: 'Juno Pale');
    final far = _album('far', artist: 'Odd Meridian', genre: 'Metal');
    final never = _album('never');
    final old = DateTime(2026, 8, 1, 19);
    final found = _rules(
      [today, same, near, far, never],
      [..._play(same, old), ..._play(near, old), ..._play(far, old)],
    ).goesWith([today.first]);
    expect(
      [for (final f in found) (f.album.id, f.yearsEarlier, f.genre)],
      [
        ('same', 5, null),
        ('near', null, 'Indie'),
      ],
    );
  });

  test('nothing played in the last week, and no singles', () {
    final a = _album('a');
    final single = _album('s', songs: 1);
    final due = _rules(
      [a, single],
      [
        ..._play(a, DateTime(2025, 12, 22, 19)),
        ..._play(a, DateTime(2026, 12, 18, 19), count: 1),
        ..._play(single, DateTime(2025, 12, 22, 19)),
      ],
    ).due();
    expect(due, isEmpty);
  });

  test('at most two of a kind in a row, and never filled up', () {
    ComeBack of(String id, ComeBackKind kind) => ComeBack(
      album: LibraryItem(id: id, name: id, kind: ItemKind.album),
      kind: kind,
    );
    final shown = arrangeComeBacks([
      for (var i = 0; i < 6; i++) of('u$i', ComeBackKind.unfinished),
      of('y', ComeBackKind.yearAgo),
      of('u0', ComeBackKind.goesWith),
    ]);
    expect([for (final s in shown) s.album.id], ['y', 'u0', 'u1']);
  });

  test('a reason survives being stored', () {
    final a = _album('a');
    final due = _rules([a], _play(a, DateTime(2025, 12, 22, 19))).due().single;
    final back = ComeBack.fromJson(due.toJson());
    expect(back.toJson(), due.toJson());
  });

  group('journal', () {
    final a = _album('a');
    final b = _album('b');
    final albums = albumsOf([...a, ...b]);
    final day = ListeningJournal(
      from: DateTime(2026, 12, 22),
      to: DateTime(2026, 12, 23),
      albums: albums,
      plays: [
        ..._play(a, DateTime(2026, 12, 21, 20)),
        ..._play(a, DateTime(2026, 12, 22, 8)),
        ..._play(b, DateTime(2026, 12, 22, 19), count: 3),
      ],
    );

    test('adds up the songs of the day only', () {
      expect(day.length, const Duration(minutes: 52));
      expect((day.albumCount, day.plays.length), (2, 13));
      expect([for (final s in day.sittings) s.isWhole], [true, false]);
      expect(day.parts, hasLength(2));
      expect(day.parts.first.length, const Duration(minutes: 40));
    });

    test('counts whole listens before single songs', () {
      expect(
        [for (final t in day.topAlbums) (t.album.id, t.listens, t.songs)],
        [
          ('a', 1, 10),
          ('b', 0, 3),
        ],
      );
    });

    test('spans follow the calendar', () {
      expect(JournalSpan.week.around(DateTime(2026, 12, 22)), (
        DateTime(2026, 12, 21),
        DateTime(2026, 12, 28),
      ));
      expect(
        JournalSpan.week.around(DateTime(2026, 12, 22), firstWeekday: 7).$1,
        DateTime(2026, 12, 20),
      );
      expect(
        JournalSpan.month.around(DateTime(2026, 12, 22)).$2,
        DateTime(2027),
      );
    });
  });
}
