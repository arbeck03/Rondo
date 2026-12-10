import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:mocktail/mocktail.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

void main() {
  late MockMediaServerClient client;

  LibraryItem artist(String id, String name) =>
      LibraryItem(id: id, name: name, kind: ItemKind.artist);

  setUpAll(() => registerFallbackValue(const SearchQuery(term: '')));

  setUp(() => client = MockMediaServerClient());

  void searchReturns(List<LibraryItem> items) => when(
    () => client.searchArtists(any()),
  ).thenAnswer((_) async => LibraryPage(items: items));

  group('libraryArtistNamed', () {
    test('matches the same name written differently', () async {
      searchReturns([
        artist('1', 'Simon & Garfunkel Tribute'),
        artist('2', 'Simon and Garfunkel'),
      ]);

      final match = await libraryArtistNamed(client, 'Simon & Garfunkel');

      expect(match?.id, '2');
    });

    test('finds the artist below a page of joint credits', () async {
      when(() => client.searchArtists(any())).thenAnswer((call) async {
        final query = call.positionalArguments.first as SearchQuery;
        return LibraryPage(
          items: query.startIndex == 0
              ? [
                  for (var i = 0; i < query.limit; i++)
                    artist('j$i', 'Слава КПСС, Guest $i'),
                ]
              : [artist('main', 'Слава КПСС')],
        );
      });

      final match = await libraryArtistNamed(client, 'Слава КПСС');

      expect(match?.id, 'main');
    });

    test('does not treat a partial name as the artist', () async {
      searchReturns([artist('1', 'Radiohead Tribute')]);

      expect(await libraryArtistNamed(client, 'Radiohead'), isNull);
    });

    test('a failing search reads as not in the library', () async {
      when(
        () => client.searchArtists(any()),
      ).thenThrow(Exception('offline'));

      expect(await libraryArtistNamed(client, 'Radiohead'), isNull);
    });
  });

  group('catalogArtistsOutsideLibrary', () {
    CatalogArtist found(String id, String name) =>
        CatalogArtist(source: 'test', id: id, name: name);

    test('drops artists the library search already found', () {
      final result = catalogArtistsOutsideLibrary(
        [found('1', 'Simon & Garfunkel'), found('2', 'Simone')],
        [artist('a', 'Simon and Garfunkel')],
      );

      expect(result.map((entry) => entry.artist.id), ['2']);
      expect(result.single.owned, isNull);
    });

    test('keeps every namesake once and skips unnamed hits', () {
      final result = catalogArtistsOutsideLibrary(
        [
          found('1', 'Nirvana'),
          found('2', 'NIRVANA'),
          found('1', 'Nirvana'),
          found('3', '  '),
        ],
        const [],
      );

      expect(result.map((entry) => entry.artist.id), ['1', '2']);
    });
  });

  group('libraryArtistKey', () {
    test("carries the server's first MusicBrainz artist id", () {
      final key = libraryArtistKey(
        const LibraryItem(
          id: 'a',
          name: 'Nirvana',
          kind: ItemKind.artist,
          externalIds: {
            ExternalIdProvider.musicBrainzArtist:
                '5b11f4ce-a62d-471e-81fc-a69a8278c7da;'
                '9282c8b4-ca0b-4c6b-b7e3-4f7762dfc4d6',
          },
        ),
      );

      expect(key.artistId, 'a');
      expect(key.musicBrainzId, '5b11f4ce-a62d-471e-81fc-a69a8278c7da');
    });

    test('has no id when the server has none', () {
      expect(libraryArtistKey(artist('a', 'Nirvana')).musicBrainzId, isNull);
    });
  });

  group('missingAlbums', () {
    CatalogAlbum album(
      String id,
      String title, {
      CatalogReleaseType type = CatalogReleaseType.album,
      int? year,
    }) => CatalogAlbum(
      source: 'test',
      id: id,
      title: title,
      releaseType: type,
      releaseDate: year == null ? null : DateTime(year),
    );

    test('drops albums the library already has, ignoring punctuation', () {
      final missing = missingAlbums(
        [album('1', 'OK Computer'), album('2', 'In Rainbows!')],
        ownedTitles: ['ok computer'],
      );

      expect(missing.map((a) => a.id), ['2']);
    });

    test('an edition suffix still counts as the owned album', () {
      final missing = missingAlbums(
        [
          album('1', 'Kid A (Deluxe Edition)'),
          album('2', 'Amnesiac [Remastered]'),
        ],
        ownedTitles: ['Kid A'],
      );

      expect(missing.map((a) => a.id), ['2']);
    });

    test('keeps only albums and EPs, one per title, newest first', () {
      final missing = missingAlbums(
        [
          album('1', 'Creep', type: CatalogReleaseType.single, year: 1992),
          album('2', 'Pablo Honey', year: 1993),
          album('3', 'Pablo Honey (Japan Edition)', year: 1994),
          album('4', 'Drill', type: CatalogReleaseType.ep, year: 1992),
          album('5', 'Best Of', type: CatalogReleaseType.compilation),
          album('6', 'Undated'),
        ],
        ownedTitles: const [],
      );

      expect(missing.map((a) => a.id), ['2', '4', '6']);
    });
  });

  group('catalogAlbumsOutsideLibrary', () {
    CatalogAlbum album(String id, String title, String? artist) => CatalogAlbum(
      source: 'test',
      id: id,
      title: title,
      releaseType: CatalogReleaseType.album,
      artistName: artist,
    );

    LibraryItem owned(String name, String artist) => LibraryItem(
      id: name,
      name: name,
      kind: ItemKind.album,
      albumArtist: artist,
    );

    test('drops albums the library has, in any edition', () {
      final outside = catalogAlbumsOutsideLibrary(
        [
          album('1', 'OK Computer', 'Radiohead'),
          album('2', 'OK Computer OKNOTOK 1997 2017', 'Radiohead'),
          album('3', 'Kid A (Remastered)', 'Radiohead'),
          album('4', 'In Rainbows', 'Radiohead'),
        ],
        [owned('OK Computer', 'Radiohead'), owned('Kid A', 'Radiohead')],
      );

      expect(outside.map((a) => a.id), ['2', '4']);
    });

    test('the same title by another artist is still outside', () {
      final outside = catalogAlbumsOutsideLibrary(
        [album('1', 'Low', 'David Bowie'), album('2', 'Low', 'Low')],
        [owned('Low', 'Low')],
      );

      expect(outside.map((a) => a.id), ['1']);
    });

    test('keeps one of each artist and title', () {
      final outside = catalogAlbumsOutsideLibrary(
        [
          album('1', 'Blue Lines', 'Massive Attack'),
          album('2', 'Blue Lines (2012 Mix/Master)', 'Massive Attack'),
        ],
        const [],
      );

      expect(outside.map((a) => a.id), ['1']);
    });
  });

  group('catalogEditionlessTitle', () {
    test('drops bracketed and dashed edition notes', () {
      expect(catalogEditionlessTitle('Kid A (Deluxe Edition)'), 'Kid A');
      expect(
        catalogEditionlessTitle('OK Computer - 20th Anniversary Edition'),
        'OK Computer',
      );
      expect(
        catalogEditionlessTitle('Abbey Road (Remastered) [Super Deluxe]'),
        'Abbey Road',
      );
    });

    test('keeps titles that are only a note or have a plain dash', () {
      expect(
        catalogEditionlessTitle("(What's the Story)"),
        "(What's the Story)",
      );
      expect(
        catalogEditionlessTitle('Hail to the Thief - Live'),
        'Hail to the Thief - Live',
      );
    });
  });
}
