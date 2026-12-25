import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/letter_index.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/core/offline/library_keeper.dart';
import 'package:jplayer/src/domain/providers/library_keeper_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/libraries_provider.dart';
import 'package:jplayer/src/domain/providers/library_filter_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';
import 'design_harness.dart';

/// The made-up library of the boards, behind a server that answers at once.
LibraryItem boardAlbum(String name, String artist, int year) => LibraryItem(
  id: 'album-$name',
  name: name,
  kind: ItemKind.album,
  albumArtist: artist,
  albumArtists: [ArtistRef(id: 'artist-$artist', name: artist)],
  artists: [ArtistRef(id: 'artist-$artist', name: artist)],
  productionYear: year,
  songCount: 10,
  dateAdded: DateTime(year, 5, 2),
);

final boardAlbums = [
  boardAlbum('Slow Weather', 'Juno Pale', 2017),
  boardAlbum('Salt & Wire', 'Vesper Unit', 2026),
  boardAlbum('Low Tide Signals', 'Marlow Vance', 2024),
  boardAlbum('Undergrowth', 'Ilse Harrow', 2025),
  boardAlbum('Concrete Garden', 'Odd Meridian', 2023),
  boardAlbum('Kite Season', 'Kaito Brandt', 2022),
  boardAlbum('Amber Rooms', 'Sela North', 2021),
  boardAlbum('Tin Cathedral', 'Odd Meridian', 2022),
  boardAlbum('Night Ferry', 'Juno Pale', 2025),
  boardAlbum('Static Bloom', 'Vesper Unit', 2021),
  boardAlbum('Northbound', 'Ilse Harrow', 2018),
  boardAlbum('Paper Suns', 'The Quiet Arcade', 2020),
  boardAlbum('Glass Harbor', 'Marlow Vance', 2019),
  boardAlbum('Second Light', 'Kaito Brandt', 2026),
];

final boardArtists = [
  for (final (name, albums) in [
    ('Ilse Harrow', 4),
    ('Juno Pale', 3),
    ('Kaito Brandt', 2),
    ('Marlow Vance', 5),
    ('Odd Meridian', 2),
    ('Sela North', 3),
    ('The Quiet Arcade', 6),
    ('Vesper Unit', 2),
  ])
    LibraryItem(
      id: 'artist-$name',
      name: name,
      kind: ItemKind.artist,
      albumCount: albums,
    ),
];

final boardPlaylists = [
  for (final (name, songs) in [
    ('Night drive', 42),
    ('Sunday', 18),
    ('Gym', 61),
    ('Deep work', 27),
  ])
    LibraryItem(
      id: 'playlist-$name',
      name: name,
      kind: ItemKind.playlist,
      songCount: songs,
      owner: 'sam',
      dateAdded: DateTime(2023, 4, 2),
      duration: const Duration(hours: 2, minutes: 51),
    ),
];

final boardGenres = [
  for (final (name, albums, songs) in [
    ('Indie', 131, 1604),
    ('Electronic', 88, 900),
    ('Ambient', 62, 610),
    ('Folk', 54, 540),
    ('Jazz', 23, 230),
    ('Pop', 19, 190),
    ('Post-rock', 12, 90),
    ('Punk', 9, 120),
  ])
    LibraryItem(
      id: name,
      name: name,
      kind: ItemKind.genre,
      albumCount: albums,
      songCount: songs,
    ),
];

LibraryItem boardSong(
  String name,
  String artist, {
  int plays = 0,
  bool loved = false,
  DateTime? lovedAt,
  String album = 'Low Tide Signals',
  Duration duration = const Duration(minutes: 4, seconds: 8),
  DateTime? added,
}) => LibraryItem(
  id: 'song-$name',
  name: name,
  kind: ItemKind.song,
  duration: duration,
  albumId: 'album-$album',
  albumName: album,
  albumArtist: artist,
  albumArtists: [ArtistRef(id: 'artist-$artist', name: artist)],
  artists: [ArtistRef(id: 'artist-$artist', name: artist)],
  dateAdded: added ?? DateTime(2021, 3, 14),
  playlistItemId: name,
  userData: PlaybackUserData(
    playCount: plays,
    isFavorite: loved,
    likedAt: lovedAt,
  ),
);

final boardSongs = [
  boardSong('Meridian', 'Kaito Brandt', plays: 88),
  boardSong('Harbour Lights', 'Marlow Vance', plays: 74, loved: true),
  boardSong('Fern Line', 'Ilse Harrow', plays: 71, loved: true),
  boardSong('Half Light', 'Vesper Unit', plays: 66, loved: true),
  boardSong('Slow Orbit', 'The Quiet Arcade', plays: 60, loved: true),
  boardSong('Amber', 'Sela North', plays: 58),
  boardSong('Brick and Moss', 'Odd Meridian', plays: 51),
  boardSong('Pilot Boat', 'Juno Pale', plays: 49),
];

class BoardClient extends Mock implements MediaServerClient {
  /// The songs of every playlist.
  List<LibraryItem> playlistSongs = [
    for (final name in [
      'Pilot Boat',
      'Half Light',
      'Meridian',
      'Harbour Lights',
      'Fern Line',
      'Amber',
      'Brick and Moss',
      'Slow Orbit',
    ])
      boardSongs.firstWhere((song) => song.name == name),
  ];

  /// The albums of every artist; the board's own when null.
  List<LibraryItem>? artistAlbums;

  /// What [getItem] answers; the board's own when null.
  LibraryItem? item;

  /// The songs of every artist and album.
  List<LibraryItem> songsOfSet = const [];

  @override
  Future<LibraryPage> getSongsOfSet(LibraryQuery query) async =>
      _page(songsOfSet, query, songsOfSet.length);

  @override
  Future<LibraryPage> getSongs(String parentId) async =>
      LibraryPage(items: songsOfSet, totalRecordCount: songsOfSet.length);

  @override
  Future<LibraryItem> getItem(String id, {required ItemKind kind}) async =>
      item ??
      [...boardArtists, ...boardAlbums].firstWhere((item) => item.id == id);

  /// What [replacePlaylistItems] was asked to keep.
  List<String>? replaced;

  @override
  Future<void> replacePlaylistItems({
    required String playlistId,
    required List<String> itemIds,
  }) async => replaced = itemIds;

  LibraryPage _page(List<LibraryItem> items, LibraryQuery query, int total) =>
      LibraryPage(
        items: items.skip(query.startIndex).take(query.limit).toList(),
        totalRecordCount: total,
      );

  @override
  MediaServerCapabilities get capabilities => const MediaServerCapabilities(
    albumCountSort: true,
    albumRatingSort: true,
    quickLetterIndex: true,
    ratings: true,
    likedTimestamp: true,
  );

  @override
  Future<LibraryPage> getAlbums(LibraryQuery query) async {
    if (query.filters.contains(ItemFilterFlag.favorite)) {
      return _page(boardAlbums.sublist(2, 6), query, 38);
    }
    if (query.appearsOnArtistId != null) {
      return const LibraryPage(items: []);
    }
    if (query.artistIds.isNotEmpty) {
      if (artistAlbums case final albums?) {
        return _page(albums, query, albums.length);
      }
      return _page(
        [
          for (final album in boardAlbums)
            if (query.artistIds.contains(album.albumArtists.first.id)) album,
        ],
        query,
        2,
      );
    }
    final albums = [...boardAlbums];
    if (query.sort == ItemSort.name) {
      albums.sort((a, b) => a.name.compareTo(b.name));
    }
    return _page(albums, query, 14);
  }

  @override
  Future<LibraryPage> getArtists(LibraryQuery query) async =>
      query.filters.contains(ItemFilterFlag.favorite)
      ? _page(boardArtists.sublist(0, 3), query, 12)
      : _page(boardArtists, query, 8);

  @override
  Future<LibraryPage> getPlaylists(LibraryQuery query) async =>
      _page(boardPlaylists, query, 4);

  @override
  Future<LibraryPage> getGenres(LibraryQuery query) async =>
      _page(boardGenres, query, 8);

  @override
  Future<LibraryPage> getAllSongs(LibraryQuery query) async =>
      query.filters.contains(ItemFilterFlag.favorite)
      ? _page(
          [
            for (final song in boardSongs)
              if (song.userData.isFavorite) song,
          ],
          query,
          214,
        )
      : _page(boardSongs, query, 8);

  @override
  Future<LibraryPage> getPlaylistSongs(String playlistId) async => LibraryPage(
    items: playlistId == 'playlist-Sunday' ? const [] : playlistSongs,
    totalRecordCount: playlistSongs.length,
  );

  @override
  Stream<PlaylistSongsBatch> streamPlaylistSongs(String playlistId) =>
      Stream.value(
        PlaylistSongsBatch(
          songs: playlistSongs,
          expectedTotal: playlistSongs.length,
        ),
      );

  @override
  Future<LetterOffset?> letterOffset(
    ItemKind kind,
    LibraryQuery query,
    String letter,
  ) async => null;
}

/// Its hourly round would outlive the test.
class BoardKeeper extends Mock implements LibraryKeeperService {
  final repaired = <PlaylistRepair>[];

  @override
  Future<void> notePlaylist(String playlistId, List<LibraryItem> songs) async {}

  @override
  Future<bool> repair(PlaylistRepair repair) async {
    repaired.add(repair);
    return true;
  }
}

class _User extends Mock implements User {
  @override
  String get userId => 'sam';

  @override
  String get token => 'token';
}

class _CurrentLibrary extends AutoDisposeAsyncNotifier<LibraryItem?>
    with Mock
    implements CurrentLibraryNotifier {
  @override
  FutureOr<LibraryItem?> build() => const LibraryItem(
    id: 'music',
    name: 'Music',
    kind: ItemKind.library,
  );
}

class _Libraries extends AutoDisposeAsyncNotifier<List<LibraryItem>>
    with Mock
    implements LibrariesNotifier {
  @override
  FutureOr<List<LibraryItem>> build() => const [
    LibraryItem(id: 'music', name: 'Music', kind: ItemKind.library),
  ];
}

/// Shows [page] as the boards do, with the sample library behind it.
Future<ProviderContainer> pumpBoard(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(411, 854),
  double textScale = 1,
  ColorTheme theme = ColorTheme.blackIce,
  BoardClient? client,
  bool offline = false,
  Map<String, Object> prefs = const {},
  List<Override> overrides = const [],
}) async {
  useWindow(tester, size.width, size.height);
  if (size.height > size.width) {
    tester.view
      ..padding = const FakeViewPadding(top: 28)
      ..viewPadding = const FakeViewPadding(top: 28);
  }
  stubScreenPlugins(prefs);
  final server = client ?? BoardClient();
  final container = createProviderContainer(
    overrides: [
      mediaServerClientProvider.overrideWith((_) => server),
      serverCapabilitiesProvider.overrideWithValue(server.capabilities),
      currentUserProvider.overrideWith((_) => _User()),
      currentServerIdProvider.overrideWith((_) => 'boards'),
      currentLibraryProvider.overrideWith(_CurrentLibrary.new),
      librariesProvider.overrideWith(_Libraries.new),
      isOfflineProvider.overrideWithValue(offline),
      isSongDownloadedProvider.overrideWith((_, _) => false),
      libraryKeeperProvider.overrideWithValue(BoardKeeper()),
      savedItemIdsProvider.overrideWith(
        (_, list) async => list == ItemList.playlists
            ? {'playlist-Night drive', 'playlist-Deep work'}
            : const {},
      ),
      ...overrides,
    ],
  );
  // The placeholder cover, or a busy computer takes the picture without it.
  await precacheDesignAssets(tester, const [Images.album]);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: designApp(page, textScale: textScale, theme: theme),
    ),
  );
  await settleBoard(tester);
  return container;
}

/// Lets answers arrive and failed covers fall back to their placeholder.
Future<void> settleBoard(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
}

Future<void> boardGolden(WidgetTester tester, String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/v2_$name.png'),
);
