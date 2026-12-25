import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlists/song_basket.dart';
import 'package:jplayer/src/domain/models/models.dart';

LibraryItem _song(String id) =>
    LibraryItem(id: id, name: id, kind: ItemKind.song);

void main() {
  final [a, b, c, d, e, f] = [
    for (final id in ['a', 'b', 'c', 'd', 'e', 'f']) _song(id),
  ];
  List<String> ids(Iterable<LibraryItem> songs) => [
    for (final song in songs) song.id,
  ];

  test('keeps the order and never holds a song twice', () {
    final basket = SongBasket(inside: ['b'])
      ..toggle(c)
      ..toggle(b)
      ..tickAll([a, b, c, d, d]);
    expect(ids(basket.songs), ['c', 'a', 'd']);
    basket.untickAll([a, b]);
    expect(ids(basket.songs), ['c', 'd']);
  });

  test('similar songs are never repeated', () {
    final basket = SongBasket(inside: ['b'])
      ..toggle(a)
      ..showSimilar(a, [a, b, c, c, d]);
    expect(ids(basket.similarTo('a')), ['c', 'd']);
    basket
      ..toggle(c)
      ..showSimilar(c, [a, d, e]);
    expect(ids(basket.similarTo('c')), ['e']);
  });

  test('similar songs stay while one is ticked, however deep', () {
    final basket = SongBasket()
      ..toggle(a)
      ..showSimilar(a, [b, c])
      ..toggle(b)
      ..showSimilar(b, [d, e])
      ..toggle(d)
      ..toggle(b)
      ..toggle(a);
    expect(ids(basket.similarTo('a')), ['b', 'c']);
    expect(ids(basket.similarTo('b')), ['d', 'e']);
    // Ticked and left out again: now nothing under it is ticked.
    basket
      ..toggle(d)
      ..toggle(a)
      ..toggle(a);
    expect(basket.similarTo('a'), isEmpty);
    expect(basket.similarTo('b'), isEmpty);
  });

  test('nothing is shown under a song that is not ticked', () {
    final basket = SongBasket()..showSimilar(f, [a]);
    expect(basket.similarTo('f'), isEmpty);
  });
}
