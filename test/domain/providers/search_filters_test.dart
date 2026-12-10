import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/search_filters_provider.dart';

void main() {
  const downloads = DownloadedIds(songs: {'s1'}, albums: {'a1'});
  const flacSong = LibraryItem(
    id: 's1',
    name: 'Song',
    kind: ItemKind.song,
    genres: ['Indie'],
    productionYear: 2012,
    userData: PlaybackUserData(isFavorite: true),
    audioSources: [AudioSourceInfo(codec: 'FLAC')],
  );
  const album = LibraryItem(
    id: 'a1',
    name: 'Album',
    kind: ItemKind.album,
    genres: ['indie'],
    productionYear: 1994,
  );
  const artist = LibraryItem(id: 'r1', name: 'Artist', kind: ItemKind.artist);

  test('no filters let everything through', () {
    const filters = SearchFilters();
    expect(filters.isActive, isFalse);
    for (final item in [flacSong, album, artist]) {
      expect(filters.matches(item, downloads), isTrue);
    }
  });

  test('each filter checks its own field', () {
    expect(
      const SearchFilters(lossless: true).matches(flacSong, downloads),
      isTrue,
    );
    expect(
      const SearchFilters(downloaded: true).matches(album, downloads),
      isTrue,
    );
    expect(
      const SearchFilters(genre: 'INDIE').matches(album, downloads),
      isTrue,
    );
    expect(
      const SearchFilters(
        released: ReleaseDecade.d2010s,
      ).matches(flacSong, downloads),
      isTrue,
    );
    expect(
      const SearchFilters(
        released: ReleaseDecade.d2010s,
      ).matches(album, downloads),
      isFalse,
    );
    expect(
      const SearchFilters(favourites: true).matches(album, downloads),
      isFalse,
    );
  });

  test('types a filter cannot judge drop out', () {
    const lossless = SearchFilters(lossless: true);
    expect(lossless.allows(ItemList.albums), isFalse);
    expect(lossless.matches(artist, downloads), isFalse);
    const favourites = SearchFilters(favourites: true);
    expect(favourites.allows(ItemList.artists), isTrue);
    expect(favourites.allows(ItemList.playlists), isFalse);
  });

  test('labels and count follow the sheet order', () {
    const filters = SearchFilters(
      lossless: true,
      genre: 'Indie',
      released: ReleaseDecade.older,
    );
    expect(filters.count, 3);
    expect(filters.labels, ['Lossless', 'Indie', 'Older']);
    expect(ReleaseDecade.older.contains(null), isFalse);
  });
}
