import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:optional_features/lidarr.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/genre_albums_provider.dart';
import 'package:jplayer/src/domain/providers/more_from_artist_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/similar_albums_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/artist/mobile_artist_page.dart';
import 'package:jplayer/src/presentation/pages/favourite_songs_page.dart';
import 'package:jplayer/src/presentation/pages/favourites_page.dart';
import 'package:jplayer/src/presentation/pages/genre_albums_page.dart';
import 'package:jplayer/src/presentation/widgets/song_row_view.dart';
import 'package:mocktail/mocktail.dart';

import 'board_library.dart';
import 'design_harness.dart';

/// `Favourites`, `Genre`, `Artist` and `ArtistMenu` next to their boards in
/// `design/v2`, and the album page, which has none.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  final now = DateTime.now();
  LibraryItem played(LibraryItem album, int plays, {int daysAgo = 200}) =>
      album.copyWith(
        userData: PlaybackUserData(
          playCount: plays,
          played: plays > 0,
          lastPlayed: plays > 0 ? now.subtract(Duration(days: daysAgo)) : null,
        ),
      );
  LibraryItem album(String name) =>
      boardAlbums.firstWhere((album) => album.name == name);

  final marlow = boardArtists.firstWhere(
    (artist) => artist.name == 'Marlow Vance',
  );
  final artist = marlow.copyWith(
    overview:
        'Quiet, coastal songs built from field recordings, baritone guitar '
        'and tape loops. The first album appeared in 2019.',
  );
  final artistAlbums = [
    played(boardAlbum('Undersea EP', 'Marlow Vance', 2025), 0),
    played(album('Low Tide Signals'), 12),
    played(album('Glass Harbor'), 40, daysAgo: 1),
  ];
  final artistSongs = [
    boardSong('Harbour Lights', 'Marlow Vance', plays: 74, loved: true),
    boardSong('Undersea', 'Marlow Vance', plays: 30).copyWith(
      artists: const [
        ArtistRef(id: 'artist-Marlow Vance', name: 'Marlow Vance'),
        ArtistRef(id: 'artist-Sela North', name: 'Sela North'),
        ArtistRef(id: 'artist-Juno Pale', name: 'Juno Pale'),
      ],
    ),
    boardSong(
      'Cold Quay and Everything That Was Left There',
      'Marlow Vance',
      plays: 21,
      loved: true,
    ),
    boardSong('Breakwater', 'Marlow Vance'),
  ];
  CatalogArtist similar(String name) =>
      CatalogArtist(source: 'musicbrainz', id: name, name: name);
  final artistOverrides = <Override>[
    fanartArtistBackgroundsProvider.overrideWithValue(false),
    catalogSourcesProvider.overrideWithValue([DeezerCatalogSource()]),
    deezerReleasesProvider.overrideWith(
      (_, _) async => [
        for (final (id, name, year) in [
          ('1', 'Salt Year', 2021),
          ('2', 'Kelp', 2018),
        ])
          CatalogAlbum(
            source: 'deezer',
            id: id,
            title: name,
            releaseType: CatalogReleaseType.album,
            releaseDate: DateTime(year),
            artistName: 'Marlow Vance',
          ),
      ],
    ),
    artistPopularProvider.overrideWith(
      (_, _) async => (
        tracks: const <PopularTrack>[],
        source: PopularSource.server,
      ),
    ),
    similarArtistsProvider.overrideWith(
      (_, _) async => [
        for (final artist in boardArtists.take(4))
          (artist: similar(artist.name), owned: artist),
      ],
    ),
    barSongProvider.overrideWithValue(artistSongs.first),
  ];
  BoardClient artistClient() => BoardClient()
    ..item = artist
    ..artistAlbums = artistAlbums
    ..songsOfSet = artistSongs;

  testWidgets('Favourites', (tester) async {
    final songs = [
      boardSong(
        'Slow Orbit',
        'The Quiet Arcade',
        loved: true,
        lovedAt: now,
      ),
      boardSong(
        'Half Light',
        'Vesper Unit',
        loved: true,
        lovedAt: now.subtract(const Duration(days: 1)),
      ),
      boardSong(
        'Fern Line',
        'Ilse Harrow',
        loved: true,
        lovedAt: DateTime(2021, 10, 3),
      ),
    ];
    await pumpBoard(
      tester,
      const FavouriteSongsPage(),
      client: _LovedSongs(songs),
    );
    // A playlist: its cover, title, buttons and every song, nothing to open
    // for the rest.
    expect(find.text('Favourites'), findsWidgets);
    expect(find.textContaining('3 songs'), findsOneWidget);
    expect(find.text('See all'), findsNothing);
    expect(find.textContaining('4 albums, 3 artists'), findsOneWidget);
    expect(find.text('Vesper Unit, loved yesterday'), findsOneWidget);
    expect(find.text('Ilse Harrow, loved in 2021'), findsOneWidget);
    await boardGolden(tester, 'favourites');
  });

  testWidgets('Favourites, the albums and artists', (tester) async {
    await pumpBoard(tester, const FavouritesPage());
    expect(find.textContaining('4 albums, 3 artists'), findsOneWidget);
    expect(find.text('Songs'), findsNothing);
    await boardGolden(tester, 'favourites_others');
  });

  testWidgets('no favourites', (tester) async {
    await pumpBoard(
      tester,
      const FavouritesPage(),
      overrides: [
        favouriteSongsProvider.overrideWith((_) async => const LibraryPage()),
        favouriteAlbumsProvider.overrideWith((_) async => const []),
        favouriteArtistsProvider.overrideWith((_) async => const []),
        favouritePlaylistsProvider.overrideWith((_) async => const []),
      ],
    );
    expect(find.text('Nothing loved yet'), findsOneWidget);
    expect(find.byType(PrimaryButton), findsNothing);
  });

  final genreAlbums = [
    for (final (i, album) in boardAlbums.indexed)
      played(album, const [0, 0, 40, 0, 0, 3, 11, 0, 5, 0, 2, 21, 30, 0][i]),
  ];

  test('- a genre knows what is played, unplayed and by whom', () {
    expect(mostPlayedAlbums(genreAlbums).map((album) => album.name).take(4), [
      'Low Tide Signals',
      'Glass Harbor',
      'Paper Suns',
      'Amber Rooms',
    ]);
    expect(unplayedAlbums(genreAlbums), hasLength(7));
    expect(unplayedAlbums(genreAlbums).first.productionYear, 2026);
    expect(artistsOfAlbums(genreAlbums).map((artist) => artist.name).take(3), [
      'Marlow Vance',
      'The Quiet Arcade',
      'Sela North',
    ]);
  });

  testWidgets('Genre', (tester) async {
    final overrides = [
      genreAlbumsProvider.overrideWith(() => _GenreAlbums(genreAlbums)),
    ];
    await pumpBoard(
      tester,
      GenreAlbumsPage(genre: boardGenres.first),
      overrides: overrides,
    );
    expect(find.text('14 albums, 1,604 songs'), findsOneWidget);
    await boardGolden(tester, 'genre');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -560));
    await settleBoard(tester);
    expect(
      find.text('7 albums you own and haven’t heard.'),
      findsOneWidget,
    );
    expect(find.text('All albums'), findsOneWidget);
  });

  testWidgets('Artist', (tester) async {
    await pumpBoard(
      tester,
      MobileArtistPage(artist: artist),
      client: artistClient(),
      overrides: artistOverrides,
    );
    expect(find.text('3 albums in your library'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Latest release'), findsOneWidget);
    await boardGolden(tester, 'artist');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await settleBoard(tester);
    // Owned and missing in one line.
    expect(find.text('Low Tide Signals'), findsWidgets);
    expect(find.text('Salt Year'), findsOneWidget);
    expect(find.text('You play these most'), findsOneWidget);
    expect(find.text('Breakwater'), findsNothing);
    await boardGolden(tester, 'artist_below');
  });

  testWidgets('ArtistSongs: rows of 52 under a heading of 44', (tester) async {
    await pumpBoard(
      tester,
      MobileArtistPage(artist: artist),
      client: artistClient(),
      overrides: artistOverrides,
      size: const Size(411, 2000),
    );
    final rows = find.byType(SongRowView);
    expect(rows, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      expect(tester.getSize(rows.at(i)).height, 52);
    }
    expect(
      tester.getTopLeft(rows.at(1)).dy,
      tester.getBottomLeft(rows.first).dy,
    );
    final heading = find.widgetWithText(SectionHeader, 'You play these most');
    expect(
      tester.getTopLeft(rows.first).dy,
      tester.getBottomLeft(heading).dy,
    );
    expect(tester.getSize(heading).height, 14 + 44);
    // The guests come from the song, and without any there is one name.
    expect(find.text('Marlow Vance, Sela North, Juno Pale'), findsOneWidget);
    expect(
      find.descendant(of: rows.first, matching: find.text('Marlow Vance')),
      findsOneWidget,
    );
    final more = find.descendant(
      of: rows.first,
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(more.last), const Size(48, 48));
  });

  testWidgets('Artist at 200% text, light', (tester) async {
    await pumpBoard(
      tester,
      MobileArtistPage(artist: artist),
      client: artistClient(),
      overrides: artistOverrides,
      textScale: 2,
      theme: ColorTheme.paperCobalt,
    );
    await boardGolden(tester, 'artist_200');
  });

  testWidgets('ArtistMenu', (tester) async {
    await pumpBoard(
      tester,
      MobileArtistPage(artist: artist),
      client: artistClient(),
      overrides: [
        ...artistOverrides,
        lidarrClientProvider.overrideWithValue(
          LidarrClient(baseUrl: 'https://lidarr.example', apiKey: 'k'),
        ),
      ],
    );
    await tester.tap(find.byTooltip('Options for Marlow Vance').first);
    await settleBoard(tester);
    expect(find.text('3 albums, 4 songs'), findsOneWidget);
    for (final row in [
      'Shuffle everything',
      'Mix from this artist',
      'Play after this song',
      'Save all 3 albums',
      'Add to favourites',
      'Keep on Home',
      'Get their new albums',
    ]) {
      expect(find.text(row), findsOneWidget, reason: row);
    }
    await boardGolden(tester, 'artist_menu');
  });

  testWidgets('an own album, as the shared parts draw it', (tester) async {
    await pumpBoard(
      tester,
      AlbumPage(
        album: played(
          album('Low Tide Signals'),
          12,
        ).copyWith(genres: ['Indie', 'Ambient']),
      ),
      client: BoardClient()
        ..songsOfSet = [
          for (final (i, song) in artistSongs.indexed)
            song.copyWith(indexNumber: i + 1),
        ],
      overrides: [
        downloadDatabaseProvider.overrideWithValue(_Downloads()),
        barSongProvider.overrideWithValue(artistSongs[1]),
        moreFromArtistProvider.overrideWith((_, _) async => artistAlbums),
        similarAlbumsProvider.overrideWith((_, _) async => boardAlbums),
      ],
    );
    expect(find.text('2024, Indie, Ambient, 4 songs, 17 min'), findsOneWidget);
    await boardGolden(tester, 'album');
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -500),
    );
    await settleBoard(tester);
    await boardGolden(tester, 'album_below');
  });
}

class _Downloads extends Mock implements DownloadDatabase {
  @override
  Future<List<DownloadedSong>> getDownloadedSongs([String? albumId]) async =>
      const [];

  @override
  Future<bool> isAlbumDownloaded(String albumId) async => false;

  @override
  Future<void> updateDownloadedAlbum(LibraryItem album) async {}
}

class _GenreAlbums extends GenreAlbumsNotifier {
  _GenreAlbums(this.albums);

  final List<LibraryItem> albums;

  @override
  List<LibraryItem> build(String arg) => albums;
}

class _LovedSongs extends BoardClient {
  _LovedSongs(this.songs);

  final List<LibraryItem> songs;

  @override
  Future<LibraryPage> getAllSongs(LibraryQuery query) async =>
      LibraryPage(items: songs, totalRecordCount: songs.length);
}
