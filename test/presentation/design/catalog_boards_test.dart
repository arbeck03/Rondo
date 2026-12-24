import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/musicbrainz_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/catalog/catalog_album_page.dart';
import 'package:jplayer/src/presentation/pages/catalog/catalog_artist_page.dart';
import 'package:jplayer/src/presentation/pages/on_the_way_page.dart';
import 'package:jplayer/src/presentation/widgets/cover_header.dart';
import 'package:jplayer/src/presentation/widgets/get_sheet.dart';
import 'package:mocktail/mocktail.dart';
import 'package:optional_features/lidarr.dart';

import 'board_library.dart';
import 'design_harness.dart';

/// `CatArtist`, `CatAlbum`, `Get`, `GetNone` and `OnTheWay` next to their
/// boards.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);
  setUpAll(() => registerFallbackValue(const SearchQuery(term: '')));

  CatalogAlbum release(String title, int year, int songs) => CatalogAlbum(
    source: 'deezer',
    id: title,
    title: title,
    artistName: 'Harbor Static',
    releaseType: CatalogReleaseType.album,
    releaseDate: DateTime(year),
    url: Uri.parse('https://example.com'),
    additionalData: {'tracks': songs, 'genre': 'Electronic'},
  );
  final albums = [
    release('Wireframe', 2025, 9),
    release('Low Voltage', 2023, 10),
    release('Dead Air', 2021, 7),
    release('First Tapes', 2018, 5),
  ];
  final artist = CatalogArtist(
    source: 'deezer',
    id: '9',
    name: 'Harbor Static',
    url: Uri.parse('https://example.com'),
  );
  final tracks = [
    for (final (index, (title, seconds)) in const [
      ('Signal Path', 192),
      ('Ground Loop', 241),
      ('Patch Bay', 167),
      ('Soft Clip', 235),
      ('Carrier', 320),
      ('Noise Floor', 284),
    ].indexed)
      CatalogTrack(
        source: 'deezer',
        id: '$index',
        title: title,
        duration: Duration(seconds: seconds),
        trackNumber: index + 1,
      ),
  ];

  List<Override> overrides({
    LidarrClient? lidarr,
    LidarrAddPlan? plan,
    Completer<LidarrAddPlan>? asking,
    bool octo = false,
    CatalogAlbum? album,
    Map<int, LidarrQueueItem> progress = const {},
  }) => [
    catalogSourcesProvider.overrideWithValue([DeezerCatalogSource()]),
    installedCatalogSourcesProvider.overrideWithValue([DeezerCatalogSource()]),
    catalogArtistProvider.overrideWith((_, _) async => artist),
    catalogAlbumsProvider.overrideWith((_, _) async => albums),
    catalogDeezerReleasesProvider.overrideWith((_, _) async => const []),
    catalogRelatedArtistsProvider.overrideWith((_, _) async => const []),
    catalogPopularProvider.overrideWith(
      (_, _) async => (tracks: <PopularTrack>[], source: PopularSource.deezer),
    ),
    catalogAlbumProvider.overrideWith(
      (_, _) async => CatalogAlbumDetail(
        album: album ?? albums.first,
        tracks: tracks,
      ),
    ),
    fanartArtistBackgroundsProvider.overrideWithValue(false),
    musicBrainzBarcodeMatchProvider.overrideWith((_, _) async => null),
    if (octo) ...[
      octoProvider.overrideWith((_) => _Octo()),
      ownedTracksProvider.overrideWith(
        (_, _) async => const LibraryCheck(),
      ),
      preparedAlbumProvider.overrideWith((_, _) async {}),
      catalogTrackIdsProvider.overrideWith(
        (_, _) async => {tracks[1].key: 'octo-1'},
      ),
      barSongProvider.overrideWithValue(
        boardSong('Ground Loop', 'Harbor Static').copyWith(id: 'octo-1'),
      ),
      barPlayingProvider.overrideWithValue(true),
    ],
    lidarrClientProvider.overrideWithValue(lidarr),
    lidarrAlbumStatusProvider.overrideWith((_, _) async => null),
    lidarrArtistStatusProvider.overrideWith((_, _) async => null),
    lidarrArtistAlbumsProvider.overrideWith(
      (_, _) async => {
        'deadair': const LidarrEntityStatus(
          LidarrEntityState.downloading,
          progress: 0.64,
          albumId: 3,
        ),
      },
    ),
    onTheWayProgressProvider.overrideWith((_) => progress),
    lidarrImportWatcherProvider.overrideWith((ref) => _Watcher(ref)),
    lidarrPlacementProvider.overrideWith(
      (_) async => const LidarrPlacement(
        defaults: LidarrAddDefaults(
          rootFolderPath: '/music',
          qualityProfileId: 1,
          metadataProfileId: 1,
        ),
        rootFolder: LidarrRootFolder(id: 1, path: '/music'),
        qualityProfile: LidarrProfile(id: 1, name: 'Lossless'),
        metadataProfile: LidarrProfile(id: 1, name: 'Standard'),
      ),
    ),
    if (plan != null || asking != null)
      lidarrAdderProvider.overrideWith(
        (ref) => _Adder(ref, asking?.future ?? Future.value(plan)),
      ),
  ];

  testWidgets('CatArtist', (tester) async {
    await pumpBoard(
      tester,
      CatalogArtistPage(artist: artist),
      overrides: overrides(),
    );
    expect(
      find.text('Not in your library. 4 albums on Deezer.'),
      findsOneWidget,
    );
    expect(find.text('Get'), findsNWidgets(3));
    expect(find.byType(ProgressRing), findsOneWidget);
    await boardGolden(tester, 'cat_artist');
  });

  testWidgets('CatAlbum, played through Octo', (tester) async {
    await pumpBoard(
      tester,
      CatalogAlbumPage(album: albums.first),
      overrides: overrides(octo: true),
    );
    expect(find.text('played through Octo'), findsOneWidget);
    expect(find.byTooltip('Play Signal Path'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.text('Not in your library yet'), findsNothing);
    expect(find.text('2025, Electronic'), findsOneWidget);
    expect(find.text('6 songs, 24 min'), findsOneWidget);
    final cover = tester.getRect(
      find.descendant(
        of: find.byType(CoverHeader),
        matching: find.byType(CoverArt),
      ),
    );
    expect(cover.size, const Size.square(148));
    expect(cover.left, 20);
    final title = tester.getRect(find.text('Wireframe').last);
    expect(title.left - cover.right, 18);
    expect(
      tester.getRect(find.text('6 songs, 24 min')).bottom,
      closeTo(cover.bottom, 0.5),
    );
    final play = tester.getRect(find.byTooltip('Play Signal Path'));
    expect(play.size, const Size.square(48));
    expect(
      tester.getRect(find.byTooltip('Play Patch Bay')).top - play.top,
      96,
    );
    await boardGolden(tester, 'cat_album');

    await tester.tap(find.text('Remember it'));
    await settleBoard(tester);
    expect(find.text('Remembered'), findsOneWidget);
  });

  testWidgets('CatAlbum with a long title, no genre and larger text', (
    tester,
  ) async {
    final album = CatalogAlbum(
      source: 'deezer',
      id: 'long',
      title:
          'Everything the Harbour Left Behind When the Last of the Boats '
          'Went Out Again',
      artistName: 'Harbor Static and the Low Tide Orchestra',
      releaseType: CatalogReleaseType.album,
      releaseDate: DateTime(2025),
    );
    await pumpBoard(
      tester,
      CatalogAlbumPage(album: album),
      textScale: 1.3,
      overrides: overrides(album: album),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('2025'), findsOneWidget);
    final header = tester.getRect(find.byType(CoverHeader));
    expect(header.height, greaterThan(148));
    expect(
      tester.getRect(find.text('6 songs, 24 min')).bottom,
      closeTo(header.bottom, 0.5),
    );
    expect(
      tester.getRect(find.text('Get this album')).top,
      greaterThan(header.bottom),
    );
    await boardGolden(tester, 'cat_album_long');
  });

  testWidgets('CatAlbum: a tap on the artist opens their page', (
    tester,
  ) async {
    final source = _Artists(artist);
    Object? opened;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => CatalogAlbumPage(album: albums.first),
        ),
        GoRoute(
          path: '/artist',
          name: Routes.catalogArtist.name,
          builder: (_, state) {
            opened = state.extra;
            return const Text('The artist');
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    final client = _Library();
    when(() => client.searchArtists(any())).thenAnswer(
      (_) async => const LibraryPage(),
    );
    await pumpBoard(
      tester,
      Router<Object>.withConfig(config: router),
      overrides: [
        ...overrides(),
        catalogSourceProvider.overrideWith((_, _) => source),
        mediaServerClientProvider.overrideWithValue(client),
      ],
    );
    await tester.tap(find.text('Harbor Static').last);
    await settleBoard(tester);
    expect(find.text('The artist'), findsOneWidget);
    expect((opened! as Map)['artist'], artist);
  });

  testWidgets('CatAlbum leaves out what is not known', (tester) async {
    const album = CatalogAlbum(
      source: 'deezer',
      id: 'bare',
      title: 'Wireframe',
      releaseType: CatalogReleaseType.album,
    );
    await pumpBoard(
      tester,
      const CatalogAlbumPage(album: album),
      overrides: overrides(album: album),
    );
    final texts = tester.widgetList<Text>(
      find.descendant(
        of: find.byType(CoverHeader),
        matching: find.byType(Text),
      ),
    );
    expect(
      [for (final text in texts) text.data],
      [
        'Wireframe',
        '6 songs, 24 min',
      ],
    );
  });

  testWidgets('CatAlbum without Octo or previews only lists', (tester) async {
    await pumpBoard(
      tester,
      CatalogAlbumPage(album: albums.first),
      textScale: 2,
      overrides: overrides(),
    );
    expect(find.text('played through Octo'), findsNothing);
    expect(find.text('30-second previews'), findsNothing);
    expect(find.byTooltip('Play Signal Path'), findsNothing);
    await boardGolden(tester, 'cat_album_200');
  });

  Future<void> openSheet(WidgetTester tester, List<Override> all) async {
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () =>
                  showGetSheet(context, LidarrAlbumTarget(albums.first)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      overrides: all,
    );
    await tester.tap(find.text('open'));
    await settleBoard(tester);
  }

  LidarrAlbum found(String title, int year, int songs) => LidarrAlbum(
    foreignAlbumId: title,
    title: title,
    releaseDate: DateTime(year),
    trackCount: songs,
    artist: const LidarrArtist(foreignArtistId: 'a', name: 'Harbor Static'),
  );

  testWidgets('Get', (tester) async {
    final plan = LidarrAddPlan(
      target: LidarrAlbumTarget(albums.first),
      albums: [
        found('Wireframe', 2025, 9),
        found('Wireframe (Deluxe)', 2026, 13),
      ],
    );
    await openSheet(tester, overrides(lidarr: _Lidarr(), plan: plan));
    expect(
      find.text('Lidarr found two versions. Pick the one you want.'),
      findsOneWidget,
    );
    await boardGolden(tester, 'get');

    await tester.tap(find.text('Wireframe (Deluxe)'));
    await tester.tap(find.text('Get their new albums too'));
    await settleBoard(tester);
    await tester.tap(find.text('Send to Lidarr'));
    await settleBoard(tester);
    expect(_Adder.sent, ('Wireframe (Deluxe)', true, 'Wireframe'));
    expect(
      find.text('Wireframe (Deluxe) is sent to Lidarr'),
      findsOneWidget,
    );
  });

  testWidgets('GetNone: asking', (tester) async {
    await openSheet(
      tester,
      overrides(lidarr: _Lidarr(), asking: Completer()),
    );
    expect(find.text('Asking Lidarr about this album'), findsOneWidget);
    await boardGolden(tester, 'get_asking');
  });

  testWidgets('GetNone: unknown to Lidarr', (tester) async {
    await openSheet(
      tester,
      overrides(
        lidarr: _Lidarr(),
        plan: LidarrAddPlan(target: LidarrAlbumTarget(albums.first)),
      ),
    );
    expect(find.text('Lidarr doesn’t know this album'), findsOneWidget);
    expect(find.text('Send to Lidarr'), findsNothing);
    await boardGolden(tester, 'get_unknown');
  });

  testWidgets('GetNone: no Lidarr', (tester) async {
    await openSheet(tester, overrides());
    expect(find.text('Lidarr isn’t connected'), findsOneWidget);
    await boardGolden(tester, 'get_none');
    await tester.tap(find.text('Connect Lidarr'));
    await settleBoard(tester);
    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('OnTheWay', (tester) async {
    final container = await pumpBoard(
      tester,
      const OnTheWayPage(),
      overrides: overrides(
        lidarr: _Lidarr(),
        progress: {
          3: const LidarrQueueItem(
            id: 1,
            title: 'Dead Air',
            albumId: 3,
            size: 100,
            sizeLeft: 36,
            timeLeft: Duration(minutes: 4),
          ),
        },
      ),
    );
    expect(find.text('Nothing on the way'), findsOneWidget);

    final now = DateTime.now();
    final list = container.read(onTheWayProvider.notifier);
    // ignore: invalid_use_of_protected_member
    list.state = OnTheWay(
      requests: [
        WantedAlbum(
          title: 'Dead Air',
          artist: 'Harbor Static',
          since: now,
          lidarrId: 3,
          stage: WayStage.downloading,
        ),
        WantedAlbum(
          title: 'Low Voltage',
          artist: 'Harbor Static',
          since: now.subtract(const Duration(hours: 5)),
          lidarrId: 4,
        ),
        WantedAlbum(
          title: 'Salt & Wire',
          artist: 'Vesper Unit',
          since: now.subtract(const Duration(days: 1)),
          lidarrId: 5,
          stage: WayStage.arrived,
          arrivedAt: now,
        ),
      ],
      remembered: [
        for (final album in [albums[0], albums[3]])
          WantedAlbum(
            title: album.title,
            artist: album.artistName,
            year: album.releaseDate!.year,
            since: now,
            catalog: album,
          ),
      ],
    );
    await settleBoard(tester);
    expect(find.text('Harbor Static, 64%, about 4 min left'), findsOneWidget);
    expect(find.text('Vesper Unit, arrived today'), findsOneWidget);
    await boardGolden(tester, 'on_the_way');

    // Holding a row takes it off the list.
    await tester.longPress(find.text('Low Voltage'));
    await settleBoard(tester);
    await tester.tap(find.text('Take off this list'));
    await settleBoard(tester);
    expect(find.text('Low Voltage'), findsNothing);
  });
}

class _Lidarr extends LidarrClient {
  _Lidarr() : super(baseUrl: 'https://lidarr.example', apiKey: 'k');
}

class _Adder extends LidarrAdder {
  _Adder(super.ref, this._plan);

  final Future<LidarrAddPlan?> _plan;
  static (String, bool, String?)? sent;

  @override
  Future<LidarrAddPlan> plan(LidarrTarget target) async => (await _plan)!;

  @override
  Future<LidarrAddOutcome> addAlbum(
    LidarrAlbum album, {
    required LidarrAddDefaults defaults,
    required bool search,
    bool monitorArtist = true,
    CatalogAlbum? catalog,
  }) async {
    sent = (album.title, monitorArtist, catalog?.title);
    return LidarrAddOutcome.added;
  }
}

/// Asks nothing.
class _Watcher extends LidarrImportWatcher {
  _Watcher(super.ref);

  @override
  Future<void> poll() async {}
}

class _Octo extends StateNotifier<OctoState> with Mock implements OctoNotifier {
  _Octo() : super(const OctoState(status: OctoStatus.ready));
}

class _Library extends Mock implements MediaServerClient {}

class _Artists extends Mock implements CatalogSource {
  _Artists(this.found);

  final CatalogArtist found;

  @override
  Future<List<CatalogArtist>> searchArtists(
    String query, {
    int limit = 20,
  }) async => [found];
}
