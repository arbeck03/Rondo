import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlists/song_lines.dart';
import 'package:jplayer/src/domain/models/models.dart';

import '../../presentation/design/board_library.dart';

void main() {
  LibraryItem song(String title, String artist, [String album = 'Album']) =>
      boardSong(title, artist, album: album);

  final index = SongLineIndex([
    song('Группа крови', 'Кино'),
    song('Звезда по имени Солнце', 'Кино'),
    song('Ёлка', 'Мумий Тролль'),
    song('Всё идёт по плану', 'Гражданская Оборона'),
    song('Мой рок-н-ролл', 'Би-2'),
    song('Полковнику никто не пишет', 'Би-2'),
    song('Harbor Wall', 'Marlow Vance'),
    song('Glass Harbor', 'Marlow Vance'),
    song('Low Cloud', 'Juno Pale'),
    song("Don't Stop Me Now", 'Queen'),
    song('Under Pressure', 'Queen'),
    song('22', 'Taylor Swift'),
    song('99 Problems', 'Jay-Z'),
    song('Angel', 'Massive Attack'),
    song('Heroes (2017 Remaster)', 'David Bowie'),
    song('Halo', 'Beyoncé'),
    song('Years', 'Someone'),
  ]);
  List<String> find(String line) => [
    for (final song in index.find(line)) song.name,
  ];

  for (final (line, title) in const [
    ('Группа крови', 'Группа крови'),
    ('кино - группа крови', 'Группа крови'),
    ('ГРУППА КРОВИ — КИНО', 'Группа крови'),
    ('3. «Группа крови» – Кино', 'Группа крови'),
    ('Кино Группа крови', 'Группа крови'),
    ('звезда по имени', 'Звезда по имени Солнце'),
    ('Елка', 'Ёлка'),
    ('Мумий Тролль - ёлка!', 'Ёлка'),
    ('Все идет по плану', 'Всё идёт по плану'),
    // й written as two characters.
    ('Мои\u0306 рок-н-ролл', 'Мой рок-н-ролл'),
    ('Би-2: Полковнику никто не пишет', 'Полковнику никто не пишет'),
    ('12) Би 2 - Полковнику никто не пишет 4:51', 'Полковнику никто не пишет'),
    ('- low cloud', 'Low Cloud'),
    ('01 Low Cloud', 'Low Cloud'),
    ('01 - Juno Pale - Low Cloud', 'Low Cloud'),
    ('Dont stop me now', "Don't Stop Me Now"),
    ('Don’t Stop Me Now (Remastered 2011)', "Don't Stop Me Now"),
    ('Queen - Don’t Stop Me Now - 2011 Remaster', "Don't Stop Me Now"),
    ('Queen & David Bowie - Under Pressure', 'Under Pressure'),
    ('Queen, David Bowie - Under Pressure', 'Under Pressure'),
    ('22 - Taylor Swift', '22'),
    ('99 Problems', '99 Problems'),
    ('7. 99 Problems', '99 Problems'),
    ('7. Years', 'Years'),
    ('David Bowie – Heroes', 'Heroes (2017 Remaster)'),
    ('Beyonce - Halo', 'Halo'),
  ]) {
    test('“$line”', () => expect(find(line), [title]));
  }

  test('several matches, the title that starts with it first', () {
    expect(find('harbor'), ['Harbor Wall', 'Glass Harbor']);
  });

  test('not a song by someone else, nor every song of an artist', () {
    expect(find('Queen - Angel'), isEmpty);
    expect(find('Кино'), isEmpty);
    expect(find('Tide Machine'), isEmpty);
    expect(find('1.'), isEmpty);
  });

  test('lines without words are left out', () {
    expect(songLinesOf('a\r\n\r\n ---\n  б \n'), ['a', 'б']);
  });

  test('terms for the server', () {
    expect(SongLineIndex.termsOf('3. Кино — Группа крови 4:45'), [
      'Группа крови',
      'Кино',
    ]);
  });
}
