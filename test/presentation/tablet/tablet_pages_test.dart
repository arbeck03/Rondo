import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/tablet/tablet_album_page.dart';
import 'package:jplayer/src/presentation/pages/downloads_page.dart';
import 'package:jplayer/src/presentation/pages/playlist_page.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_page.dart';
import 'package:jplayer/src/presentation/tablet/tablet_downloads.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';
import '../design/design_harness.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

class MockDownloadDatabase extends Mock implements DownloadDatabase {}

class MockDownloadManager extends Mock implements DownloadManager {}

const _artist = 'Marlow Vance';

const _album = LibraryItem(
  id: 'album-1',
  name: 'Low Tide Signals',
  kind: ItemKind.album,
  albumArtist: _artist,
  albumArtists: [ArtistRef(id: 'artist-1', name: _artist)],
  productionYear: 2024,
  genres: ['Indie'],
  images: ImageRefs(primary: 'cover-1'),
);

LibraryItem _song(int n, String name, int seconds, {int disc = 1}) =>
    LibraryItem(
      id: 'song-$n',
      name: name,
      kind: ItemKind.song,
      albumArtist: _artist,
      albumName: _album.name,
      albumId: _album.id,
      indexNumber: n,
      discNumber: disc,
      duration: Duration(seconds: seconds),
    );

final _songs = [
  _song(1, 'Breakwater', 222),
  _song(2, 'Harbour Lights', 248),
  _song(3, 'Undertow', 195),
  _song(4, 'Slack Water', 301),
  _song(5, 'The Long Pier', 237, disc: 2),
  _song(6, 'Salt Letters', 262, disc: 2),
];

final _otherAlbums = [
  for (final (i, name) in [
    'Glass Harbor',
    'Cold Quay',
    'Pilot Light',
    'First Tide',
  ].indexed)
    LibraryItem(
      id: 'other-$i',
      name: name,
      kind: ItemKind.album,
      albumArtist: _artist,
      productionYear: 2019 + i,
    ),
];

const _playlist = LibraryItem(
  id: 'playlist-1',
  name: 'Night drive',
  kind: ItemKind.playlist,
);

final _playlistSongs = [
  for (final (i, (name, artist)) in [
    ('Breakwater', 'Marlow Vance'),
    ('Slow Orbit', 'The Quiet Arcade'),
    ('Fern Line', 'Ilse Harrow'),
    ('Half Light', 'Vesper Unit'),
    ('Brick and Moss', 'Odd Meridian'),
    ('Meridian', 'Kaito Brandt'),
    ('Amber', 'Sela North'),
    ('Undertow', 'Marlow Vance'),
    ('Glass Harbor', 'Marlow Vance'),
  ].indexed)
    LibraryItem(
      id: 'p-song-$i',
      name: name,
      kind: ItemKind.song,
      albumArtist: artist,
      albumName: 'Album $i',
      playlistItemId: 'entry-$i',
      duration: Duration(seconds: 180 + i * 17),
    ),
];

/// The tablet frame around [page]: the rail, and a stand-in for the player
/// bar (the frame test draws the real one).
Widget _frame(Widget page, {int selected = 1}) => Builder(
  builder: (context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabletNavRail(
          items: [
            TabletRailItem(icon: RondoIcons.home, label: s.tabHome),
            TabletRailItem(icon: RondoIcons.library, label: s.tabLibrary),
            TabletRailItem(icon: RondoIcons.search, label: s.tabSearch),
          ],
          selected: selected,
          onSelected: (_) {},
        ),
        Expanded(
          child: Column(
            children: [
              Expanded(child: page),
              Container(
                height: TabletLayout.playerBarHeight,
                decoration: BoxDecoration(
                  color: p.surface,
                  border: Border(top: BorderSide(color: p.divider)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  },
);

void main() {
  late MockMediaServerClient client;
  late MockDownloadDatabase downloads;
  late MockDownloadManager downloadManager;

  setUpAll(() async {
    registerFallbackValue(_album);
    registerFallbackValue(ItemKind.album);
    registerFallbackValue(ImageKind.primary);
    registerFallbackValue(LibraryQuery());
    await loadDesignFonts();
  });

  setUp(() {
    client = MockMediaServerClient();
    downloads = MockDownloadDatabase();
    downloadManager = MockDownloadManager();
    when(() => client.capabilities).thenReturn(const MediaServerCapabilities());
    when(
      () => client.imageUri(
        any(),
        kind: any(named: 'kind'),
        size: any(named: 'size'),
      ),
    ).thenReturn(null);
    when(
      () => client.getItem(any(), kind: any(named: 'kind')),
    ).thenAnswer((_) async => _album);
    when(
      () => client.getSongs(any()),
    ).thenAnswer((_) async => LibraryPage(items: _songs));
    when(
      () => client.getSimilarAlbums(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => const LibraryPage(items: []));
    when(
      () => client.getAlbums(any()),
    ).thenAnswer((_) async => LibraryPage(items: _otherAlbums));
    when(() => client.streamPlaylistSongs(any())).thenAnswer(
      (_) => Stream.value(
        PlaylistSongsBatch(
          songs: _playlistSongs,
          expectedTotal: _playlistSongs.length,
        ),
      ),
    );
    when(() => downloads.getDownloadedSongs(any())).thenAnswer((_) async => []);
    when(() => downloads.updateDownloadedAlbum(any())).thenAnswer((_) async {});
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    int selected = 1,
    List<Override> overrides = const [],
  }) async {
    useWindow(tester, 1280, 800);
    stubScreenPlugins();
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => client),
        baseUrlProvider.overrideWith((_) => 'https://music.example'),
        currentUserProvider.overrideWith(
          (_) => const User(userId: 'user-1', token: 't'),
        ),
        downloadManagerProvider.overrideWithValue(downloadManager),
        downloadDatabaseProvider.overrideWithValue(downloads),
        downloadBadgeProvider.overrideWith((_, _) => null),
        isOfflineProvider.overrideWithValue(false),
        ...overrides,
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: designApp(_frame(page, selected: selected)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('Album: cover and actions left, songs right', (tester) async {
    await pumpPage(tester, const AlbumPage(album: _album));
    expect(find.byType(TabletAlbumPage), findsOneWidget);
    expect(find.text('Harbour Lights'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tablet_album.png'),
    );
  });

  testWidgets('Playlist: cover and controls left, songs right', (
    tester,
  ) async {
    await pumpPage(tester, const PlaylistPage(playlist: _playlist));
    expect(find.text('Fern Line'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tablet_playlist.png'),
    );
  });

  testWidgets('Downloads: the list left, the chosen album right', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 18);
    when(() => downloads.getDownloadedSongs(any())).thenAnswer(
      (_) async => [
        for (final song in _songs.take(5))
          DownloadedSong(
            item: song,
            filePath: '/tmp/${song.id}.flac',
            sizeInBytes: 30 << 20,
            downloadDate: now,
          ),
      ],
    );
    await pumpPage(
      tester,
      const DownloadsPage(),
      selected: 2,
      overrides: [
        downloadedPlaylistsProvider.overrideWith(
          (_) async => [
            DownloadedPlaylist(
              item: _playlist,
              sizeInBytes: 412 << 20,
              downloadDate: now,
            ),
          ],
        ),
        downloadedAlbumsProvider.overrideWith(
          (_) async => [
            DownloadedAlbum(
              item: _album,
              sizeInBytes: 318 << 20,
              downloadDate: now,
            ),
            DownloadedAlbum(
              item: _otherAlbums.first,
              sizeInBytes: 96 << 20,
              downloadDate: now,
            ),
          ],
        ),
        downloadedSongsProvider.overrideWith((_) async => const []),
        standaloneDownloadedSongsProvider.overrideWith(
          (_) async => [
            DownloadedSong(
              item: _playlistSongs[1],
              filePath: '/tmp/a.flac',
              sizeInBytes: 10 << 20,
              downloadDate: now,
            ),
          ],
        ),
      ],
    );
    expect(find.byType(TabletDownloads), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tablet_downloads.png'),
    );
  });

  testWidgets('Settings: sections left, the open one right', (tester) async {
    appInfo = PackageInfo(
      appName: 'Rondo',
      packageName: 'org.arbeck03.rondo',
      version: '1.3',
      buildNumber: '400',
    );
    await pumpPage(tester, const SettingsPage(), selected: 3);
    await tester.tap(find.text('Sound'));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tablet_settings.png'),
    );
  });
}
