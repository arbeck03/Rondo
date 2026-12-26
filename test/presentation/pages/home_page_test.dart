import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/play_history_database_provider.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/play_history_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/home_sections_provider.dart';
import 'package:jplayer/src/domain/providers/libraries_provider.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/home/left_off.dart';
import 'package:jplayer/src/presentation/pages/home_page.dart';
import 'package:jplayer/src/presentation/widgets/horizontal_scroll_region.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/dev_tools_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

class MockCurrentLibraryNotifier extends AutoDisposeAsyncNotifier<LibraryItem?>
    with Mock
    implements CurrentLibraryNotifier {}

class MockLibrariesNotifier extends AutoDisposeAsyncNotifier<List<LibraryItem>>
    with Mock
    implements LibrariesNotifier {}

class MockMediaServerClient extends Mock implements MediaServerClient {}

class MockDownloadManager extends Mock implements DownloadManager {}

class MockDownloadDatabase extends Mock implements DownloadDatabase {}

class MockPlayHistoryDatabase extends Mock implements PlayHistoryDatabase {}

class FakeTodaysPlaylistsNotifier extends TodaysPlaylistsNotifier {
  FakeTodaysPlaylistsNotifier(this.playlists);

  final List<GeneratedPlaylist> playlists;
  int regenerateCount = 0;

  @override
  Future<List<GeneratedPlaylist>> build() async => playlists;

  @override
  Future<void> regenerate() async => regenerateCount++;
}

class _SomeHistory extends ListeningHistoryNotifier {
  @override
  Future<ListeningHistory> build() async => ListeningHistory(
    plays: [
      (
        song: const LibraryItem(id: 's', name: 's', kind: ItemKind.song),
        at: DateTime(2026),
      ),
    ],
  );
}

String _kindLabel(ItemKind kind) => switch (kind) {
  ItemKind.album => 'Album',
  ItemKind.playlist => 'Playlist',
  ItemKind.song => 'Song',
  ItemKind.artist => 'Artist',
  ItemKind.genre => 'Genre',
  ItemKind.library => 'Library',
  ItemKind.unknown => 'Item',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CurrentLibraryNotifier mockCurrentLibraryNotifier;
  late LibrariesNotifier mockLibrariesNotifier;
  late FakeTodaysPlaylistsNotifier fakeTodaysPlaylists;
  late MockMediaServerClient mockClient;
  late MockDownloadManager mockDownloadManager;
  late MockDownloadDatabase mockDownloadDatabase;
  late MockPlayHistoryDatabase mockPlayHistory;

  List<LibraryItem> createItems(int count, ItemKind kind, {String? prefix}) =>
      List.generate(
        count,
        (index) => LibraryItem(
          id: '${prefix ?? kind.name}-${index + 1}',
          name: '${_kindLabel(kind)} ${index + 1}',
          kind: kind,
          albumArtist: 'Artist ${index + 1}',
        ),
      );

  List<GeneratedPlaylist> createGenerated(int count) => List.generate(
    count,
    (index) => GeneratedPlaylist(
      item: LibraryItem(
        id: 'generated-$index',
        name: 'Mix ${index + 1}',
        kind: ItemKind.playlist,
      ),
      coverSongs: const [],
    ),
  );

  final mockLibrary = LibraryItem(
    id: 'library-1',
    name: 'Music',
    kind: ItemKind.library,
    collectionType: 'music',
  );

  Widget getWidgetUT({
    List<LibraryItem>? favourites,
    List<LibraryItem>? recentlyPlayed,
    List<LibraryItem>? recentlyAdded,
    List<LibraryItem>? playlists,
    List<LibraryItem>? frequentlyPlayed,
    List<GeneratedPlaylist>? generated,
    List<LibraryItem>? recentReleases,
    bool isOffline = false,
    bool devTools = false,
    bool generatedDisabled = false,
    bool recentReleasesHidden = false,
    Set<AppSetting> hidden = const {},
    bool recentlyAddedShown = true,
    ContentUpdateInterval? updateInterval,
    VoidCallback? onRecentlyAddedFetch,
    bool playlistsFromServer = false,
  }) {
    return createTestApp(
      providerContainer: createProviderContainer(
        overrides: [
          // These are about the rows below it; see drift_boards_test.dart.
          driftShownProvider.overrideWithValue(false),
          currentUserProvider.overrideWith(
            (_) => const User(userId: 'user-1', token: 't'),
          ),
          isOfflineProvider.overrideWith((_) => isOffline),
          if (updateInterval != null)
            contentUpdateIntervalProvider.overrideWithValue(updateInterval),
          devToolsEnabledProvider.overrideWith((_) => devTools),
          if (generatedDisabled)
            settingProvider(
              AppSetting.generatedPlaylistsDisabled,
            ).overrideWithValue(true),
          if (recentReleasesHidden)
            settingProvider(
              AppSetting.recentReleasesHidden,
            ).overrideWithValue(true),
          // Off until it is switched on; most of these are about it too.
          if (recentlyAddedShown &&
              !hidden.contains(AppSetting.recentlyAddedHidden))
            settingProvider(
              AppSetting.recentlyAddedHidden,
            ).overrideWithValue(false),
          for (final setting in hidden)
            settingProvider(setting).overrideWithValue(true),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 22, 20)),
          listeningHistoryProvider.overrideWith(_SomeHistory.new),
          leftOffProvider.overrideWith((_) async => const []),
          comesBackProvider.overrideWith((_) async => const []),
          downloadedAlbumsProvider.overrideWith((_) async => const []),
          recentReleasesProvider.overrideWith(
            (_) async =>
                recentReleases ??
                createItems(10, ItemKind.album, prefix: 'release'),
          ),
          itemCoverSchemeProvider.overrideWith((_, _) async => null),
          favouriteSongsProvider.overrideWith((_) async => const LibraryPage()),
          favouriteAlbumsProvider.overrideWith(
            (_) async =>
                favourites ??
                createItems(3, ItemKind.album, prefix: 'favourite'),
          ),
          favouritePlaylistsProvider.overrideWith((_) async => const []),
          recentlyPlayedAlbumsProvider.overrideWith(
            (_) async =>
                recentlyPlayed ??
                createItems(3, ItemKind.album, prefix: 'played'),
          ),
          recentlyAddedAlbumsProvider.overrideWith((_) async {
            onRecentlyAddedFetch?.call();
            return recentlyAdded ??
                createItems(3, ItemKind.album, prefix: 'added');
          }),
          if (!playlistsFromServer)
            homePlaylistsProvider.overrideWith(
              (_) async =>
                  playlists ??
                  createItems(3, ItemKind.playlist, prefix: 'playlist'),
            ),
          frequentlyPlayedAlbumsProvider.overrideWith(
            (_) async =>
                frequentlyPlayed ??
                createItems(3, ItemKind.album, prefix: 'frequent'),
          ),
          todaysPlaylistsProvider.overrideWith(() {
            return fakeTodaysPlaylists = FakeTodaysPlaylistsNotifier(
              generated ?? createGenerated(3),
            );
          }),
          currentLibraryProvider.overrideWith(() => mockCurrentLibraryNotifier),
          librariesProvider.overrideWith(() => mockLibrariesNotifier),
          mediaServerClientProvider.overrideWith((_) => mockClient),
          downloadManagerProvider.overrideWithValue(mockDownloadManager),
          downloadDatabaseProvider.overrideWithValue(mockDownloadDatabase),
          playHistoryDatabaseProvider.overrideWithValue(mockPlayHistory),
          downloadedCollectionsProvider.overrideWith(
            (_) async => (albums: <String>{}, playlists: <String>{}),
          ),
        ],
      ),
      home: const HomePage(),
    );
  }

  Future<void> pumpHome(
    WidgetTester widgetTester, {
    List<LibraryItem>? favourites,
    List<LibraryItem>? recentlyPlayed,
    List<LibraryItem>? recentlyAdded,
    List<LibraryItem>? playlists,
    List<LibraryItem>? frequentlyPlayed,
    List<GeneratedPlaylist>? generated,
    List<LibraryItem>? recentReleases,
    bool isOffline = false,
    bool devTools = false,
    bool generatedDisabled = false,
    bool recentReleasesHidden = false,
    Set<AppSetting> hidden = const {},
    bool recentlyAddedShown = true,
    ContentUpdateInterval? updateInterval,
    VoidCallback? onRecentlyAddedFetch,
    bool playlistsFromServer = false,
    Size size = const Size(390, 2000),
  }) async {
    widgetTester.view.physicalSize = size;
    widgetTester.view.devicePixelRatio = 1;
    addTearDown(widgetTester.view.reset);

    await widgetTester.pumpWidget(
      getWidgetUT(
        favourites: favourites,
        recentlyPlayed: recentlyPlayed,
        recentlyAdded: recentlyAdded,
        playlists: playlists,
        frequentlyPlayed: frequentlyPlayed,
        generated: generated,
        recentReleases: recentReleases,
        isOffline: isOffline,
        devTools: devTools,
        generatedDisabled: generatedDisabled,
        recentReleasesHidden: recentReleasesHidden,
        hidden: hidden,
        recentlyAddedShown: recentlyAddedShown,
        updateInterval: updateInterval,
        onRecentlyAddedFetch: onRecentlyAddedFetch,
        playlistsFromServer: playlistsFromServer,
      ),
    );
    await widgetTester.pump(Duration.zero);
    await widgetTester.pump(Duration.zero);
  }

  setUpAll(() async {
    await loadDesignFonts();
    registerFallbackValue(const LibraryQuery());
    registerFallbackValue(likedSongsPlaylistFor('user-1'));
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    // For every test: an unanswered plugin call of one fails the next.
    stubScreenPlugins();
    mockCurrentLibraryNotifier = MockCurrentLibraryNotifier();
    mockLibrariesNotifier = MockLibrariesNotifier();
    mockClient = MockMediaServerClient();
    mockDownloadManager = MockDownloadManager();
    mockDownloadDatabase = MockDownloadDatabase();
    mockPlayHistory = MockPlayHistoryDatabase();
    when(
      () => mockPlayHistory.trackedSongCount(
        window: any(named: 'window'),
        minPlays: any(named: 'minPlays'),
      ),
    ).thenAnswer((_) async => onRepeatMinimumSongs);
    when(mockCurrentLibraryNotifier.build).thenAnswer((_) async => mockLibrary);
    when(mockLibrariesNotifier.build).thenAnswer((_) async => [mockLibrary]);
    when(
      () => mockClient.capabilities,
    ).thenReturn(const MediaServerCapabilities());
    when(
      mockClient.resolveCapabilities,
    ).thenAnswer((_) async => const MediaServerCapabilities());
  });

  Future<void> openCardMenu(WidgetTester widgetTester, String name) async {
    await widgetTester.longPress(
      find.ancestor(of: find.text(name), matching: find.byType(AlbumView)),
    );
    await widgetTester.pumpAndSettle();
  }

  group('HomePage', () {
    for (final size in const [Size(390, 2000), Size(1400, 2400)]) {
      testWidgets(
        '- refetches playlists with the sort picked in the header at $size',
        (
          widgetTester,
        ) async {
          when(() => mockClient.getPlaylists(any())).thenAnswer(
            (_) async => LibraryPage(
              items: createItems(3, ItemKind.playlist, prefix: 'playlist'),
              totalRecordCount: 3,
            ),
          );
          await pumpHome(widgetTester, playlistsFromServer: true, size: size);
          await widgetTester.pumpAndSettle();

          final sortButton = find.descendant(
            of: find.ancestor(
              of: find.text('Playlists'),
              matching: find.byType(ItemCarousel),
            ),
            matching: find.byTooltip('Sort playlists'),
          );
          expect(sortButton, findsOneWidget);
          await widgetTester.tap(sortButton);
          await widgetTester.pumpAndSettle();
          await widgetTester.tap(find.text('Name').last);
          await widgetTester.pumpAndSettle();

          var queries = verify(
            () => mockClient.getPlaylists(captureAny()),
          ).captured.cast<LibraryQuery>();
          expect(queries.last.sort, ItemSort.name);
          expect(queries.last.direction, SortDirection.ascending);
          expect(sortButton, findsOneWidget);

          await widgetTester.tap(sortButton);
          await widgetTester.pumpAndSettle();
          await widgetTester.tap(find.text('Name').last);
          await widgetTester.pumpAndSettle();

          queries = verify(
            () => mockClient.getPlaylists(captureAny()),
          ).captured.cast<LibraryQuery>();
          expect(queries.last.sort, ItemSort.name);
          expect(queries.last.direction, SortDirection.descending);
        },
      );
    }

    testWidgets('- shows every section that has content', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester);

      expect(find.text('Recently played'), findsOneWidget);
      expect(find.text('Made for you'), findsOneWidget);
      expect(find.text('Recently added'), findsOneWidget);
      expect(find.text('Favourites'), findsOneWidget);
      expect(find.text('Playlists'), findsOneWidget);
      expect(find.text('Frequently played'), findsOneWidget);
      expect(find.byType(ItemCarousel), findsNWidgets(6));
      expect(find.text('Recent releases'), findsOneWidget);
      expect(find.byType(ReleaseCard), findsAtLeastNWidgets(2));
    });

    testWidgets('- leaves Recently added out until it is switched on', (
      widgetTester,
    ) async {
      var fetches = 0;
      await pumpHome(
        widgetTester,
        recentlyAddedShown: false,
        onRecentlyAddedFetch: () => fetches++,
      );

      expect(find.text('Recently added'), findsNothing);
      expect(find.text('Recent releases'), findsOneWidget);
      expect(find.byType(ItemCarousel), findsNWidgets(5));
      expect(fetches, 0);
    });

    testWidgets('- lets the next release card peek in on a phone', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester);

      // One row of 252 px cards (HomeV1); the second peeks in.
      final cards = find.byType(ReleaseCard);
      final first = widgetTester.getRect(cards.first);
      final second = widgetTester.getRect(cards.at(1));
      expect(first.left, 20);
      expect(first.width, 252);
      expect(second.left, first.right + 14);
      expect(second.left, lessThan(390));
      expect(second.top, first.top);
    });

    testWidgets('- hides recent releases when the setting is on', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester, recentReleasesHidden: true);

      expect(find.text('Recent releases'), findsNothing);
      expect(find.byType(ReleaseCard), findsNothing);
    });

    testWidgets('- hides recently added, playlists and frequently played', (
      widgetTester,
    ) async {
      await pumpHome(
        widgetTester,
        hidden: const {
          AppSetting.recentlyAddedHidden,
          AppSetting.homePlaylistsHidden,
          AppSetting.frequentlyPlayedHidden,
        },
      );

      expect(find.text('Recently added'), findsNothing);
      expect(find.text('Playlists'), findsNothing);
      expect(find.text('Frequently played'), findsNothing);
      expect(find.text('Recent releases'), findsOneWidget);
    });

    testWidgets('- scrolls two rows of release cards sideways when wide', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester, size: const Size(1400, 2400));

      final cards = find.byType(ReleaseCard);
      final first = widgetTester.getRect(cards.first);
      final second = widgetTester.getRect(cards.at(1));
      expect(first.left, 24);
      expect(first.width, ReleaseCardStrip.columnWidth);
      expect(second.left, first.left);
      expect(second.top, greaterThan(first.bottom));
      final count = cards.evaluate().length;
      expect(count, greaterThanOrEqualTo(8));
      final rects = [
        for (var i = 0; i < count; i++) widgetTester.getRect(cards.at(i)),
      ];
      expect(
        rects.any((rect) => rect.left < 1400 && rect.right > 1400),
        isTrue,
      );
      expect(find.byType(HorizontalScrollRegion), findsWidgets);
    });

    testWidgets('- refetches recently added on the update interval', (
      widgetTester,
    ) async {
      var fetches = 0;
      await pumpHome(
        widgetTester,
        updateInterval: ContentUpdateInterval.min1,
        onRecentlyAddedFetch: () => fetches++,
      );
      expect(fetches, 1);

      await widgetTester.pump(const Duration(minutes: 1));
      await widgetTester.pump(Duration.zero);
      expect(fetches, 2);

      await widgetTester.pump(const Duration(minutes: 1));
      await widgetTester.pump(Duration.zero);
      expect(fetches, 3);
    });

    testWidgets('- never refetches when updates are off', (
      widgetTester,
    ) async {
      var fetches = 0;
      await pumpHome(
        widgetTester,
        updateInterval: ContentUpdateInterval.never,
        onRecentlyAddedFetch: () => fetches++,
      );

      await widgetTester.pump(const Duration(hours: 1));
      await widgetTester.pump(Duration.zero);
      expect(fetches, 1);
    });

    testWidgets('- keeps the usual order until it is changed', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester);

      final titles = [
        'Recently added',
        'Recent releases',
        'Made for you',
        'Recently played',
        'Favourites',
        'Playlists',
        'Frequently played',
      ].map((title) => widgetTester.getTopLeft(find.text(title)).dy).toList();

      for (var i = 1; i < titles.length; i++) {
        expect(titles[i - 1], lessThan(titles[i]));
      }
    });

    testWidgets('- hides only the sections that came back empty', (
      widgetTester,
    ) async {
      await pumpHome(
        widgetTester,
        recentlyPlayed: const [],
        frequentlyPlayed: const [],
      );

      expect(find.text('Recently played'), findsNothing);
      expect(find.text('Frequently played'), findsNothing);
      expect(find.text('Recently added'), findsOneWidget);
      expect(find.text('Playlists'), findsOneWidget);
    });

    testWidgets(
      '- keeps only the Liked songs entry when everything is empty',
      (widgetTester) async {
        await pumpHome(
          widgetTester,
          favourites: const [],
          recentlyPlayed: const [],
          recentlyAdded: const [],
          playlists: const [],
          frequentlyPlayed: const [],
          generated: const [],
        );

        expect(find.text('Recently played'), findsNothing);
        expect(find.text('Made for you'), findsNothing);
        expect(find.text('Recently added'), findsNothing);
        expect(find.text('Frequently played'), findsNothing);
        expect(find.text('Favourites'), findsNothing);

        expect(find.text('Playlists'), findsOneWidget);
        expect(find.text('Liked songs'), findsOneWidget);
        expect(find.text('On repeat'), findsOneWidget);
        expect(find.byType(AlbumView), findsNWidgets(2));
      },
    );

    testWidgets('- hides On repeat until enough tracked songs exist', (
      widgetTester,
    ) async {
      when(
        () => mockPlayHistory.trackedSongCount(
          window: any(named: 'window'),
          minPlays: any(named: 'minPlays'),
        ),
      ).thenAnswer((_) async => onRepeatMinimumSongs - 1);

      await pumpHome(widgetTester, playlists: const []);

      expect(find.text('Liked songs'), findsOneWidget);
      expect(find.text('On repeat'), findsNothing);
    });

    testWidgets('- lists Liked songs and On repeat ahead of the real '
        'playlists', (widgetTester) async {
      final realPlaylists = createItems(2, ItemKind.playlist);
      await pumpHome(widgetTester, playlists: realPlaylists);
      widgetTester.view.physicalSize = const Size(1600, 2000);
      await widgetTester.pump();
      await widgetTester.pump(const Duration(seconds: 1));

      expect(find.text('Liked songs'), findsOneWidget);
      final liked = widgetTester.getTopLeft(find.text('Liked songs')).dx;
      final onRepeat = widgetTester.getTopLeft(find.text('On repeat')).dx;
      final real = widgetTester
          .getTopLeft(find.text(realPlaylists.first.name))
          .dx;
      expect(liked, lessThan(onRepeat));
      expect(onRepeat, lessThan(real));
    });

    testWidgets('- offers play and download on the Liked songs card', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester);
      await openCardMenu(widgetTester, 'Liked songs');

      expect(find.text('Play playlist'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Add to favourites'), findsNothing);
    });

    testWidgets('- downloads Liked songs from the card menu', (
      widgetTester,
    ) async {
      final liked = likedSongsPlaylistFor('user-1');
      final songs = createItems(2, ItemKind.song);
      when(
        () => mockClient.getAllSongs(any()),
      ).thenAnswer((_) async => LibraryPage(items: songs));
      when(
        () => mockDownloadDatabase.isPlaylistDownloaded(liked.id),
      ).thenAnswer((_) async => false);
      when(
        () => mockDownloadManager.downloadPlaylist(any(), any()),
      ).thenAnswer((_) async {});
      await pumpHome(widgetTester);
      await openCardMenu(widgetTester, 'Liked songs');

      await widgetTester.tap(find.text('Download'));
      await widgetTester.pumpAndSettle();

      verify(
        () => mockDownloadManager.downloadPlaylist(liked, songs),
      ).called(1);
      verifyNever(() => mockClient.getPlaylistSongs(any()));
    });

    testWidgets('- offers play and download on a Made for you card', (
      widgetTester,
    ) async {
      final generated = createGenerated(2);
      await pumpHome(widgetTester, generated: generated);
      await openCardMenu(widgetTester, generated.first.item.name);

      expect(find.text('Play playlist'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
    });

    testWidgets('- replaces the sections with a notice when offline', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester, isOffline: true);

      expect(find.byType(LoadTrouble), findsOneWidget);
      expect(find.byType(ItemCarousel), findsNothing);
      expect(find.text('Recently added'), findsNothing);
    });

    testWidgets(
      '- gives every row with a full list a See all link',
      (
        widgetTester,
      ) async {
        await pumpHome(widgetTester);

        final seeAll = find.text('See all');
        expect(seeAll, findsNWidgets(5));
        for (final title in [
          'Recently added',
          'Favourites',
          'Playlists',
          'Recently played',
          'Frequently played',
        ]) {
          expect(
            find.ancestor(
              of: seeAll,
              matching: find.widgetWithText(ItemCarousel, title),
            ),
            findsOneWidget,
          );
        }
      },
    );

    testWidgets('- rebuilds the mixes from the debug action', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester, devTools: true);

      final button = find.descendant(
        of: find.widgetWithText(ItemCarousel, 'Made for you'),
        matching: find.byIcon(Icons.refresh),
      );
      expect(button, findsOneWidget);
      expect(fakeTodaysPlaylists.regenerateCount, 0);

      await widgetTester.tap(button);
      await widgetTester.pump();

      expect(fakeTodaysPlaylists.regenerateCount, 1);
    });

    testWidgets('- keeps the debug action reachable when no mix qualified', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester, generated: const [], devTools: true);

      expect(find.text('Made for you'), findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(ItemCarousel, 'Made for you'),
          matching: find.byIcon(Icons.refresh),
        ),
        findsOneWidget,
      );
    });

    testWidgets('- drops the shelf entirely when the setting disables it', (
      widgetTester,
    ) async {
      await pumpHome(
        widgetTester,
        devTools: true,
        generatedDisabled: true,
      );

      expect(find.text('Made for you'), findsNothing);
      expect(find.byIcon(Icons.refresh), findsNothing);
      expect(find.text('Recently played'), findsOneWidget);
    });

    testWidgets('- names the library, which opens the switcher', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester);

      expect(find.byTooltip('Listening stats'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);
      await widgetTester.tap(find.text(mockLibrary.name));
      await widgetTester.pump();
      await widgetTester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MusicSwitcher), findsOneWidget);
    });

    testWidgets('- has the pin and offline buttons their settings ask for', (
      widgetTester,
    ) async {
      await pumpHome(widgetTester);
      final container = ProviderScope.containerOf(
        widgetTester.element(find.byType(HomePage)),
      );
      final settings = container.read(appSettingsProvider.notifier);
      expect(find.byType(PinnedItemsButton), findsOneWidget);
      expect(find.byType(OfflineModeButton), findsNothing);

      settings
        ..setEnabled(AppSetting.pinsEnabled, value: true)
        ..setEnabled(AppSetting.offlineModeToggle, value: true);
      await widgetTester.pump();
      expect(find.byType(PinnedItemsButton), findsOneWidget);
      expect(find.byType(OfflineModeButton), findsOneWidget);
      expect(
        widgetTester.getTopLeft(find.byType(OfflineModeButton)).dx,
        widgetTester.getTopRight(find.byType(PinnedItemsButton)).dx,
      );

      await widgetTester.tap(find.byType(PinnedItemsButton));
      await widgetTester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('Nothing pinned yet.'), findsOneWidget);
      await widgetTester.tapAt(const Offset(10, 1900));
      await widgetTester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('Nothing pinned yet.'), findsNothing);

      settings.setEnabled(AppSetting.pinsEnabled, value: false);
      await widgetTester.pump();
      expect(find.byType(PinnedItemsButton), findsNothing);
    });
  });

  testWidgets('home on a tablet held sideways', (widgetTester) async {
    stubScreenPlugins();
    await precacheDesignAssets(widgetTester, const [
      Images.album,
      Images.builtInLiked,
      Images.builtInOnRepeat,
    ]);
    await pumpHome(widgetTester, size: const Size(1280, 800));
    await widgetTester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await widgetTester.pump(const Duration(seconds: 1));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home_tablet_1280.png'),
    );
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('home at $width px matches the design', (widgetTester) async {
      stubScreenPlugins();
      await precacheDesignAssets(widgetTester, const [
        Images.album,
        Images.builtInLiked,
        Images.builtInOnRepeat,
      ]);
      await pumpHome(widgetTester, size: Size(width, 1400));
      await widgetTester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await widgetTester.pump(const Duration(seconds: 1));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_${width.toInt()}.png'),
      );
    });
  }
}
