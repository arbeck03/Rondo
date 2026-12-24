import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_album_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/album_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/servers_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Client extends Mock implements MediaServerClient {}

class _Database extends Mock implements DownloadDatabase {}

class _Downloads extends Mock implements DownloadManager {}

/// Octo as it is once its endpoint passed the check.
class _ReadyOcto extends OctoNotifier {
  _ReadyOcto(Ref ref, {OctoStatus status = OctoStatus.ready})
    : super(ref, supported: true) {
    state = OctoState(
      status: status,
      supported: true,
      enabled: status != OctoStatus.off,
      url: 'https://octo.example.com',
    );
  }
}

LibraryItem _song(String name, {int track = 1}) => LibraryItem(
  id: name,
  name: name,
  kind: ItemKind.song,
  discNumber: 1,
  indexNumber: track,
  duration: const Duration(minutes: 3),
);

const _album = LibraryItem(
  id: 'low-tide',
  name: 'Low Tide Signals',
  kind: ItemKind.album,
  albumArtist: 'Marlow Vance',
);

const _catalogAlbum = CatalogAlbum(
  source: 'deezer',
  id: '1',
  title: 'Low Tide Signals',
  releaseType: CatalogReleaseType.album,
  artistName: 'Marlow Vance',
);

const _owned = CatalogTrack(
  source: 'deezer',
  id: '11',
  title: 'Breakwater',
  duration: Duration(minutes: 3),
  trackNumber: 1,
  discNumber: 1,
);

const _lacking = CatalogTrack(
  source: 'deezer',
  id: '12',
  title: 'A song the library lacks',
  duration: Duration(minutes: 3),
  trackNumber: 2,
  discNumber: 1,
);

const _detail = CatalogAlbumDetail(
  album: _catalogAlbum,
  tracks: [_owned, _lacking],
);

void main() {
  late _Client client;
  late _Database database;
  late _Downloads downloads;

  setUpAll(() {
    registerFallbackValue(ItemKind.album);
    registerFallbackValue(_album);
    registerFallbackValue(ImageKind.primary);
    registerFallbackValue(<LibraryItem>[]);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
    database = _Database();
    downloads = _Downloads();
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
    when(
      () => client.getSongs('low-tide'),
    ).thenAnswer((_) async => LibraryPage(items: [_song('Breakwater')]));
    when(() => database.getDownloadedSongs(any())).thenAnswer((_) async => []);
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(1192, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => client),
        downloadDatabaseProvider.overrideWithValue(database),
        downloadManagerProvider.overrideWithValue(downloads),
        isOfflineProvider.overrideWithValue(false),
        settingProvider(AppSetting.albumArtTint).overrideWithValue(false),
        barSongProvider.overrideWithValue(null),
        resumeOfferProvider.overrideWith((_, _) => null),
        downloadBadgeProvider.overrideWith((_, _) => null),
        similarAlbumsProvider.overrideWith((_, _) async => const []),
        installedCatalogSourcesProvider.overrideWithValue([
          DeezerCatalogSource(),
        ]),
        ...overrides,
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

  testWidgets('"Show full album" lists the songs the library lacks too', (
    tester,
  ) async {
    LibraryAlbumKey? asked;
    await pump(
      tester,
      const DeskAlbumPage(album: _album),
      overrides: [
        fullAlbumProvider.overrideWith((ref, key) async {
          asked = key;
          return _detail;
        }),
      ],
    );
    expect(find.text('A song the library lacks'), findsNothing);

    await tester.tap(find.bySemanticsLabel('More for this album'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show full album'));
    await tester.pumpAndSettle();

    expect(asked?.title, 'Low Tide Signals');
    expect(asked?.songCount, 1);
    expect(find.text('A song the library lacks'), findsOneWidget);
    expect(find.textContaining('1 of 2 songs'), findsOneWidget);
    // Looks like the library's songs: no "Not in library" mark.
    expect(find.text('Not in library'), findsNothing);

    await tester.tap(find.bySemanticsLabel('More for this album'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show only my songs'));
    await tester.pumpAndSettle();
    expect(find.text('A song the library lacks'), findsNothing);
  });

  testWidgets('a downloaded album that gained songs offers to fetch them', (
    tester,
  ) async {
    when(
      () => downloads.missingFrom(any(), any()),
    ).thenAnswer((_) async => 3);
    await pump(
      tester,
      const DeskAlbumPage(album: _album),
      overrides: [
        downloadBadgeProvider.overrideWith(
          (_, _) => DownloadBadge.downloaded,
        ),
      ],
    );

    expect(find.bySemanticsLabel('Download 3 new songs'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('with Octo a catalogue album plays in full and marks what '
      'the library lacks', (tester) async {
    await pump(
      tester,
      const DeskCatalogueAlbumPage(
        source: 'deezer',
        id: '1',
        initial: _catalogAlbum,
      ),
      overrides: [
        octoProvider.overrideWith(_ReadyOcto.new),
        catalogAlbumProvider.overrideWith((_, _) async => _detail),
        ownedTracksProvider.overrideWith(
          (_, _) async =>
              LibraryCheck(owned: {_owned.key: _song('Breakwater')}),
        ),
        preparedAlbumProvider.overrideWith((_, _) async {}),
        catalogTrackIdsProvider.overrideWith((_, _) async => const {}),
        lidarrAddVisibleProvider.overrideWithValue(false),
      ],
    );

    // The one track the library lacks, and the album as a whole.
    expect(find.text('Not in library'), findsOneWidget);
    expect(find.textContaining('Not in your library.'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.bySemanticsLabel('Options for Low Tide Signals'), findsOne);
    expect(
      find.bySemanticsLabel('Options for A song the library lacks'),
      findsOne,
    );
    // Full tracks, not previews.
    expect(find.textContaining('Previews'), findsNothing);
  });

  testWidgets('without Octo a catalogue album keeps its previews', (
    tester,
  ) async {
    await pump(
      tester,
      const DeskCatalogueAlbumPage(
        source: 'deezer',
        id: '1',
        initial: _catalogAlbum,
      ),
      overrides: [
        catalogAlbumProvider.overrideWith((_, _) async => _detail),
        lidarrAddVisibleProvider.overrideWithValue(false),
      ],
    );

    expect(find.text('Not in library'), findsNothing);
    expect(find.textContaining('Not in your library.'), findsOneWidget);
    expect(find.text('Play'), findsNothing);
  });

  testWidgets('Settings › Servers has the Octo switch', (tester) async {
    await pump(
      tester,
      const SingleChildScrollView(child: ServersSection()),
      overrides: [octoProvider.overrideWith(_ReadyOcto.new)],
    );

    expect(find.text('Octo'), findsOneWidget);
    expect(find.text('Enable Octo'), findsOneWidget);
    expect(
      find.textContaining('https://octo.example.com'),
      findsOneWidget,
    );
    expect(find.text('Change'), findsOneWidget);
  });
}
