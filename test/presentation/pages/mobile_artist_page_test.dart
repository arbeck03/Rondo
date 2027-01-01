import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/is_song_downloaded_provider.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_discography_page.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_header.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_popular_page.dart';
import 'package:jplayer/src/presentation/pages/artist/mobile_artist_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';
import '../design/design_harness.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

class MockUser extends Mock implements User {}

const _artist = LibraryItem(
  id: 'artist-1',
  name: 'Marlow Vance',
  kind: ItemKind.artist,
  overview:
      'Marlow Vance writes quiet, coastal songs built from field recordings, '
      'baritone guitar and tape loops. The first record appeared in 2019, '
      'recorded in a boathouse over one long winter, and the songs have '
      'stayed close to the water ever since.',
);

LibraryItem _album(
  String id,
  String name,
  int year, {
  List<String> types = const ['album'],
  List<String> genres = const ['Indie', 'Folk'],
  String artist = 'Marlow Vance',
}) => LibraryItem(
  id: id,
  name: name,
  kind: ItemKind.album,
  productionYear: year,
  releaseTypes: types,
  genres: genres,
  albumArtist: artist,
);

final _albums = [
  _album('a1', 'Glass Harbor', 2026),
  _album('s1', 'Cold Quay', 2025, types: ['single']),
  _album('a2', 'Low Tide Signals', 2024, genres: ['Indie', 'Ambient']),
  _album('a3', 'Night Ferry', 2023),
  _album('a4', 'Live at Kelp Hall', 2023, types: ['album', 'live']),
  _album('s2', 'Lantern Rooms', 2022, types: ['ep']),
  _album('a5', 'Driftwood Hymns', 2019),
];

final _appearsOn = [
  _album('x1', 'Static Bloom', 2025, artist: 'Vesper Unit'),
  _album('x2', 'Second Light', 2024, artist: 'Kaito Brandt'),
];

LibraryItem _song(String id, String title, String album, String albumId) =>
    LibraryItem(
      id: id,
      name: title,
      kind: ItemKind.song,
      albumName: album,
      albumId: albumId,
      duration: const Duration(minutes: 4, seconds: 2),
      userData: PlaybackUserData(playCount: id == 't4' ? 0 : 9),
    );

final _songs = [
  _song('t1', 'Harbour Lights', 'Low Tide Signals', 'a2'),
  _song('t2', 'Breakwater', 'Low Tide Signals', 'a2'),
  _song('t3', 'Glass Harbor', 'Glass Harbor', 'a1'),
  _song('t4', 'Paper Lighthouse', 'Glass Harbor', 'a1'),
];

CatalogTopTrack _top(String id, String title, String album) => CatalogTopTrack(
  track: CatalogTrack(
    source: 'deezer',
    id: id,
    title: title,
    duration: const Duration(minutes: 3, seconds: 40),
  ),
  album: CatalogAlbum(
    source: 'deezer',
    id: 'd-$album',
    title: album,
    releaseType: CatalogReleaseType.album,
    artistName: 'Marlow Vance',
  ),
);

final _popular = [
  PopularTrack(
    top: _top('1', 'Harbour Lights', 'Low Tide Signals'),
    song: _songs[0],
  ),
  PopularTrack(
    top: _top('2', 'Breakwater', 'Low Tide Signals'),
    song: _songs[1],
  ),
  PopularTrack(top: _top('3', 'Glass Harbor', 'Glass Harbor'), song: _songs[2]),
  PopularTrack(top: _top('4', 'Cold Quay', 'Cold Quay')),
  PopularTrack(top: _top('5', 'Undertow', 'Driftwood Hymns')),
  PopularTrack(top: _top('6', 'Night Ferry', 'Night Ferry')),
  PopularTrack(
    top: _top('7', 'Paper Lighthouse', 'Glass Harbor'),
    song: _songs[3],
  ),
  PopularTrack(top: _top('8', 'Lantern Rooms', 'Lantern Rooms')),
];

/// The day the goldens were drawn on.
final _today = DateTime(2026, 12, 16);
final _newest = _today.subtract(const Duration(days: 30));

CatalogAlbum _deezerAlbum(
  String id,
  String title,
  DateTime date, {
  CatalogReleaseType type = CatalogReleaseType.album,
}) => CatalogAlbum(
  source: 'deezer',
  id: id,
  title: title,
  releaseType: type,
  releaseDate: date,
  artistName: 'Marlow Vance',
);

final _deezer = [
  _deezerAlbum('d1', 'Tidewater', _newest, type: CatalogReleaseType.single),
  _deezerAlbum('d2', 'Glass Harbor (Deluxe Edition)', DateTime(2026, 3, 6)),
  _deezerAlbum(
    'd3',
    'Salt Year',
    DateTime(2021, 5, 14),
    type: CatalogReleaseType.single,
  ),
];

const _months = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', //
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];

void main() {
  late MediaServerClient client;
  late User user;

  setUpAll(() async {
    registerFallbackValue(const LibraryQuery());
    registerFallbackValue(_artist);
    registerFallbackValue(ImageKind.primary);
    await loadDesignFonts();
  });

  setUp(() {
    artistPageNow = () => _today;
    addTearDown(() => artistPageNow = DateTime.now);
    client = MockMediaServerClient();
    user = MockUser();
    when(() => user.userId).thenReturn('user-1');
    when(() => user.token).thenReturn('token');
    when(
      () => client.getItem(_artist.id, kind: ItemKind.artist),
    ).thenAnswer((_) async => _artist);
    when(() => client.getAlbums(any())).thenAnswer((call) async {
      final query = call.positionalArguments.first as LibraryQuery;
      final items = query.appearsOnArtistId != null ? _appearsOn : _albums;
      return LibraryPage(items: items, totalRecordCount: items.length);
    });
    when(
      () => client.getSongsOfSet(any()),
    ).thenAnswer((_) async => LibraryPage(items: _songs, totalRecordCount: 4));
    when(
      () => client.imageUri(
        any(),
        kind: any(named: 'kind'),
        size: any(named: 'size'),
      ),
    ).thenReturn(null);
  });

  Widget app(Widget page) {
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => client),
        currentUserProvider.overrideWith((_) => user),
        serverCapabilitiesProvider.overrideWithValue(
          const MediaServerCapabilities(),
        ),
        isSongDownloadedProvider.overrideWith((_, _) => false),
        fanartArtistBackgroundsProvider.overrideWithValue(false),
        catalogSourcesProvider.overrideWithValue([DeezerCatalogSource()]),
        artistPopularProvider.overrideWith(
          (ref, key) async => (tracks: _popular, source: PopularSource.deezer),
        ),
        similarArtistsProvider.overrideWith((ref, key) async => const []),
        installedCatalogSourcesProvider.overrideWithValue([
          DeezerCatalogSource(),
        ]),
        deezerReleasesProvider.overrideWith((ref, key) async => _deezer),
      ],
    );
    return UncontrolledProviderScope(
      container: container,
      child: designApp(page),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the phone artist page shows every section of the design', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 390, 2700);
    await tester.pumpWidget(app(const MobileArtistPage(artist: _artist)));
    await settle(tester);

    expect(find.text('7 albums in your library'), findsOneWidget);
    expect(find.text('Play the lot'), findsOneWidget);
    expect(find.text('Mix'), findsOneWidget);
    for (final genre in ['Indie', 'Folk', 'Ambient']) {
      expect(find.text(genre), findsOneWidget);
    }
    expect(find.text('First release here in 2019'), findsOneWidget);
    expect(find.text('Read more'), findsOneWidget);
    var above = 0.0;
    for (final title in [
      'About',
      'Latest release',
      'Popular tracks',
      'Albums',
      'Singles and EPs',
      'You play these most',
      'Appears on',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
      final top = tester.getTopLeft(find.text(title)).dy;
      expect(top, greaterThan(above), reason: title);
      above = top;
    }
    // The covers of a kind stand in one line, the missing ones among them.
    expect(
      tester.getTopLeft(find.text('2026 · Single')).dy,
      tester.getTopLeft(find.text('2025 · Single')).dy,
    );
    expect(find.text('Glass Harbor'), findsWidgets);
    expect(find.textContaining('Missing'), findsNothing);
    expect(find.text('Not in your library'), findsNothing);
    final day = '${_newest.day} ${_months[_newest.month - 1]} ${_newest.year}';
    expect(find.text('NEW · $day'), findsOneWidget);
    expect(find.text('Tidewater'), findsWidgets);
    // Owned in another edition: not listed again.
    expect(find.text('Glass Harbor (Deluxe Edition)'), findsNothing);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/artist_mobile_390.png'),
    );
  });

  testWidgets('a tablet held sideways gets the two-pane artist page', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 1280, 800);
    await tester.pumpWidget(app(const MobileArtistPage(artist: _artist)));
    await settle(tester);

    expect(find.byType(ArtistTopBar), findsNothing);
    expect(find.text('Marlow Vance'), findsWidgets);
    expect(find.text('Latest release'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/artist_tablet_1280.png'),
    );
  });

  testWidgets('the popular list ranks every track', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await tester.pumpWidget(app(const ArtistPopularPage(artist: _artist)));
    await settle(tester);

    expect(find.text('Popular tracks'), findsOneWidget);
    expect(
      find.textContaining(
        '8 songs, most played on Deezer, 4 in your library',
      ),
      findsOneWidget,
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Low Tide Signals, 4:02'), findsWidgets);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/artist_popular_390.png'),
    );
  });

  testWidgets('the discography filters by kind', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 390, 844);
    await tester.pumpWidget(app(const ArtistDiscographyPage(artist: _artist)));
    await settle(tester);

    expect(find.text('All 9'), findsOneWidget);
    expect(find.text('Albums 5'), findsOneWidget);
    expect(find.text('Singles and EPs 4'), findsOneWidget);
    expect(find.text('Missing 2'), findsOneWidget);
    expect(find.text('Appears on 2'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/artist_discography_390.png'),
    );

    await tester.tap(find.text('Singles and EPs 4'));
    await tester.pump();
    expect(find.text('Tidewater'), findsOneWidget);
    expect(find.text('Cold Quay'), findsOneWidget);
    expect(find.text('Glass Harbor'), findsNothing);

    await tester.tap(find.text('Missing 2'));
    await tester.pump();
    expect(find.text('Tidewater'), findsOneWidget);
    expect(find.text('Salt Year'), findsOneWidget);
    expect(find.text('Cold Quay'), findsNothing);
  });

  testWidgets('latest release shows library album while Deezer is loading', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 390, 2700);
    final deezerGate = Completer<List<CatalogAlbum>>();
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => client),
        currentUserProvider.overrideWith((_) => user),
        serverCapabilitiesProvider.overrideWithValue(
          const MediaServerCapabilities(),
        ),
        isSongDownloadedProvider.overrideWith((_, _) => false),
        fanartArtistBackgroundsProvider.overrideWithValue(false),
        catalogSourcesProvider.overrideWithValue([DeezerCatalogSource()]),
        artistPopularProvider.overrideWith(
          (ref, key) async => (tracks: _popular, source: PopularSource.deezer),
        ),
        similarArtistsProvider.overrideWith((ref, key) async => const []),
        installedCatalogSourcesProvider.overrideWithValue([
          DeezerCatalogSource(),
        ]),
        catalogAlbumProvider.overrideWith((ref, key) async => null),
        deezerReleasesProvider.overrideWith((ref, key) => deezerGate.future),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: designApp(const MobileArtistPage(artist: _artist)),
      ),
    );
    await settle(tester);

    // Library's newest album ("Glass Harbor") appears immediately under
    // Latest release without waiting for Deezer.
    expect(find.text('Latest release'), findsOneWidget);
    expect(find.text('Glass Harbor'), findsWidgets);
    expect(find.text('Tidewater'), findsNothing);

    deezerGate.complete(_deezer);
    await settle(tester);
    expect(find.text('Tidewater'), findsWidgets);
  });
}
