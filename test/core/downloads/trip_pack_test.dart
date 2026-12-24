import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';

LibraryItem _song(String id, {int minutes = 30, int? bitRate, int? size}) =>
    LibraryItem(
      id: id,
      name: id,
      kind: ItemKind.song,
      duration: Duration(minutes: minutes),
      audioSources: [
        if (bitRate != null || size != null)
          AudioSourceInfo(bitRate: bitRate, size: size),
      ],
    );

HistoryAlbum _album(String id, {int minutes = 60}) => HistoryAlbum(
  item: LibraryItem(id: id, name: id, kind: ItemKind.album),
  songs: [
    _song('$id-1', minutes: minutes ~/ 2),
    _song('$id-2', minutes: minutes ~/ 2),
  ],
);

List<String> _ids(PackPlan plan) => [
  for (final album in plan.albums) album.album.id,
];

void main() {
  PackPlan plan(
    int hours, {
    List<HistoryAlbum> middle = const [],
    List<HistoryAlbum> due = const [],
    List<HistoryAlbum> unplayed = const [],
    Set<String> onPhone = const {},
  }) => planPack(
    need: Duration(hours: hours),
    bytesOf: (_) => 100,
    middle: middle,
    due: due,
    unplayed: unplayed,
    onPhone: onPhone,
  );

  test('half heard albums first, then due and unplayed in turns', () {
    final result = plan(
      5,
      middle: [_album('m')],
      due: [_album('d1'), _album('d2'), _album('d3')],
      unplayed: [_album('u1'), _album('u2')],
    );
    expect(_ids(result), ['m', 'd1', 'u1', 'd2', 'u2']);
    expect(result.enough, isTrue);
    expect(result.length, const Duration(hours: 5));
    expect(result.bytes, 1000);
  });

  test('nothing twice, nothing that is on the phone, no empty album', () {
    final result = plan(
      9,
      middle: [_album('a'), _album('empty', minutes: 0)],
      due: [_album('a'), _album('saved')],
      unplayed: [_album('b')],
      onPhone: {'saved'},
    );
    expect(_ids(result), ['a', 'b']);
    expect(result.enough, isFalse);
  });

  test('no source chosen packs nothing', () {
    expect(plan(2).albums, isEmpty);
    expect(plan(2).enough, isFalse);
  });

  test('a longer trip never packs less', () {
    final many = [for (var i = 0; i < 40; i++) _album('x$i', minutes: 44)];
    var before = 0;
    for (var hours = 1; hours <= 24; hours++) {
      final result = plan(hours, unplayed: many);
      expect(result.albums.length, greaterThanOrEqualTo(before));
      expect(result.length, greaterThanOrEqualTo(Duration(hours: hours)));
      before = result.albums.length;
    }
  });

  test('the size follows the file, or the quality when that is less', () {
    final song = _song('s', minutes: 1, bitRate: 1000000, size: 7500000);
    expect(savedBytesOf(song), 7500000);
    expect(savedBytesOf(song, maxBitRate: 128000), 960000);
    expect(savedBytesOf(song, maxBitRate: 9000000), 7500000);
    expect(savedBytesOf(_song('t', minutes: 1, bitRate: 160000)), 1200000);
    expect(savedBytesOf(_song('u', minutes: 1)), 2400000);
  });

  test('the hours on the ring belong to a kind of trip', () {
    for (final kind in TripKind.values) {
      expect(TripKind.of(kind.hours), kind);
    }
    expect(TripKind.of(1), TripKind.train);
    expect(TripKind.of(20), TripKind.weekend);
  });
}
