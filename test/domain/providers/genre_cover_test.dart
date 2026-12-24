import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/genre_cover_provider.dart';

Iterable<HistoryAlbum> _albums(Map<String, List<String>> genres) => albumsOf([
  for (final MapEntry(key: name, value: list) in genres.entries)
    LibraryItem(
      id: 'song-$name',
      name: name,
      kind: ItemKind.song,
      albumId: name,
      albumName: name,
      genres: list,
      images: ImageRefs(primary: name),
    ),
]).values;

void main() {
  test('two genres get two covers while there is another album', () {
    final covers = genreCoversOf(
      _albums({
        'A': ['Rock', 'Indie'],
        'B': ['Rock'],
        'C': ['Rock', 'Indie'],
      }),
    );
    expect(covers['rock']!.id, isNot(covers['indie']!.id));
  });

  test('the only album of two genres serves both', () {
    final covers = genreCoversOf(
      _albums({
        'A': ['Rock', 'Indie'],
      }),
    );
    expect(covers['rock']!.id, covers['indie']!.id);
  });

  test('the choice does not hang on the order albums come in', () {
    final genres = {
      'A': ['Rock', 'Indie'],
      'B': ['Jazz', 'Rock'],
      'C': ['Indie', 'Jazz'],
    };
    Map<String, String> chosen(Map<String, List<String>> from) =>
        genreCoversOf(_albums(from)).map((k, v) => MapEntry(k, v.id));
    expect(
      chosen(Map.fromEntries(genres.entries.toList().reversed)),
      chosen(genres),
    );
  });
}
