import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_source.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/album_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/playlist_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/favourites_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Client extends Mock implements MediaServerClient {}

class _Database extends Mock implements DownloadDatabase {}

LibraryItem _song(
  String name, {
  int disc = 1,
  int track = 1,
  String codec = 'flac',
}) => LibraryItem(
  id: name,
  name: name,
  kind: ItemKind.song,
  discNumber: disc,
  indexNumber: track,
  duration: const Duration(minutes: 3, seconds: 42),
  audioSources: [AudioSourceInfo(codec: codec)],
);

void main() {
  const album = LibraryItem(
    id: 'low-tide',
    name: 'Low Tide Signals',
    kind: ItemKind.album,
    productionYear: 2024,
    genres: ['Indie'],
    albumArtist: 'Marlow Vance',
  );

  late _Client client;
  late _Database database;

  setUpAll(() {
    registerFallbackValue(ItemKind.album);
    registerFallbackValue(album);
    registerFallbackValue(ImageKind.primary);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
    database = _Database();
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
    ).thenThrow(Exception('offline'));
    when(() => database.getDownloadedSongs(any())).thenAnswer((_) async => []);
  });

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1192, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => client),
        downloadDatabaseProvider.overrideWithValue(database),
        isOfflineProvider.overrideWithValue(false),
        settingProvider(AppSetting.albumArtTint).overrideWithValue(false),
        barSongProvider.overrideWithValue(null),
        resumeOfferProvider.overrideWith((_, _) => null),
        downloadBadgeProvider.overrideWith((_, _) => null),
        similarAlbumsProvider.overrideWith((_, _) async => const []),
        favouriteAlbumsProvider.overrideWith((_) async => const []),
        favouriteArtistsProvider.overrideWith((_) async => const []),
        favouritePlaylistsProvider.overrideWith((_) async => const []),
        favouriteSongsProvider.overrideWith((_) async => const LibraryPage()),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Material(child: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an album shows its header and its songs by disc', (
    tester,
  ) async {
    when(() => client.getSongs('low-tide')).thenAnswer(
      (_) async => LibraryPage(
        items: [
          _song('The Long Pier', disc: 2),
          _song('Breakwater'),
          _song('Harbour Lights', track: 2),
        ],
      ),
    );
    await pump(tester, const DeskAlbumPage(album: album));

    expect(find.text('Low Tide Signals'), findsOneWidget);
    expect(find.text('Marlow Vance'), findsOneWidget);
    // Every song says its own format.
    expect(find.text('FLAC'), findsNWidgets(3));
    expect(find.text('Disc 1'), findsOneWidget);
    expect(find.text('Disc 2'), findsOneWidget);
    // Disc 1 comes first, in track order.
    final breakwater = tester.getTopLeft(find.text('Breakwater')).dy;
    final harbour = tester.getTopLeft(find.text('Harbour Lights')).dy;
    final pier = tester.getTopLeft(find.text('The Long Pier')).dy;
    expect(breakwater, lessThan(harbour));
    expect(harbour, lessThan(pier));
    expect(find.bySemanticsLabel('Play Low Tide Signals'), findsOneWidget);
  });

  testWidgets('an album whose songs differ in format says so by song', (
    tester,
  ) async {
    when(() => client.getSongs('low-tide')).thenAnswer(
      (_) async => LibraryPage(
        items: [
          _song('Breakwater'),
          _song('Undertow', codec: 'mp3'),
        ],
      ),
    );
    await pump(tester, const DeskAlbumPage(album: album));

    expect(find.text('FLAC'), findsOneWidget);
    expect(find.text('MP3'), findsOneWidget);
    // One disc needs no disc headers.
    expect(find.text('Disc 1'), findsNothing);
  });

  testWidgets('a song taken off a playlist can be put back', (tester) async {
    final songs = [
      for (final name in ['One', 'Two'])
        _song(name).copyWith(playlistItemId: 'entry-$name'),
    ];
    when(() => client.streamPlaylistSongs('mix')).thenAnswer(
      (_) => Stream.value(PlaylistSongsBatch(songs: songs, expectedTotal: 2)),
    );
    when(
      () => client.removePlaylistItem(
        playlistId: any(named: 'playlistId'),
        entryId: any(named: 'entryId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => client.replacePlaylistItems(
        playlistId: any(named: 'playlistId'),
        itemIds: any(named: 'itemIds'),
      ),
    ).thenAnswer((_) async {});
    await pump(
      tester,
      const DeskPlaylistPage(
        playlist: LibraryItem(id: 'mix', name: 'Mix', kind: ItemKind.playlist),
      ),
    );
    await tester.tap(find.text('One'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from playlist'));
    await tester.pump(const Duration(milliseconds: 400));
    verify(
      () => client.removePlaylistItem(playlistId: 'mix', entryId: 'entry-One'),
    ).called(1);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    verify(
      () => client.replacePlaylistItems(
        playlistId: 'mix',
        itemIds: ['One', 'Two'],
      ),
    ).called(1);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DeskPlaylistPage)),
    );
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('favourites with nothing liked says how to add some', (
    tester,
  ) async {
    await pump(tester, const DeskFavouritesPage());

    expect(find.text('No favourites yet'), findsOneWidget);
    expect(find.text('Shuffle'), findsNothing);
  });

  test('an item page sits under its Browse view in the sidebar', () {
    expect(sidebarLocation('/album/a1'), '/browse/albums');
    expect(sidebarLocation('/artist/a1'), '/browse/artists');
    expect(sidebarLocation('/playlist/p1'), '/browse/playlists');
    expect(sidebarLocation('/genre/g1'), '/browse/genres');
    expect(sidebarLocation('/favourites'), '/favourites');
  });

  test('downloads sort by name on this computer', () {
    final items = [
      const LibraryItem(id: '1', name: 'beta', kind: ItemKind.album),
      const LibraryItem(id: '2', name: 'Alpha', kind: ItemKind.album),
    ];
    final ascending = BrowseSource.sortLocally(
      items,
      const Filter(orderBy: EntityFilter.sortName),
    );
    expect(ascending.map((item) => item.name), ['Alpha', 'beta']);
    final descending = BrowseSource.sortLocally(
      items,
      const Filter(orderBy: EntityFilter.sortName, desc: true),
    );
    expect(descending.map((item) => item.name), ['beta', 'Alpha']);
  });

  test('a format shows only when every song shares it', () {
    expect(sharedFormat([_song('a'), _song('b')]), 'FLAC');
    expect(sharedFormat([_song('a'), _song('b', codec: 'mp3')]), isNull);
    expect(sharedFormat(const []), isNull);
  });
}
