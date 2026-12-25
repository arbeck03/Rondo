import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/scrobbling/scrobble_handler.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/desktop_main.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/library_lists.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/song_selection.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/offline_search.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Client extends Mock implements MediaServerClient {}

class _StubPlayback extends StateNotifier<PlaybackState>
    implements PlaybackNotifier {
  _StubPlayback() : super(PlaybackState.initial());

  PlaybackState get current => state;

  set current(PlaybackState next) => state = next;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubConnectivity extends StateNotifier<bool>
    implements ConnectivityNotifier {
  _StubConnectivity() : super(true);

  bool get online => state;

  set online(bool value) => state = value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Library extends CurrentLibraryNotifier {
  @override
  Future<LibraryItem?> build() async => null;
}

LibraryItem _song(String name, String album) => LibraryItem(
  id: name,
  name: name,
  kind: ItemKind.song,
  albumId: album,
);

void main() {
  late _Client client;

  setUpAll(() => registerFallbackValue(const LibraryQuery()));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
  });

  List<Override> overrides() => <Override>[
    mediaServerClientProvider.overrideWithValue(client),
    isOfflineProvider.overrideWithValue(false),
    currentLibraryProvider.overrideWith(_Library.new),
    currentServerTypeProvider.overrideWith((_) => ServerType.subsonic),
    favouriteSongsProvider.overrideWith(
      (_) async =>
          LibraryPage(items: [_song('Cold', 'a')], totalRecordCount: 1),
    ),
    librarySongsProvider.overrideWith(
      (_) async => [_song('Tide', 'a'), _song('Cold', 'a')],
    ),
  ];

  test('the desktop app counts what is played', () {
    addTearDown(ScrobbleHandler.reset);
    final container = createProviderContainer(
      overrides: [
        playbackProvider.overrideWith((ref) => _StubPlayback()),
        connectivityProvider.overrideWith((ref) => _StubConnectivity()),
      ],
    );
    recordPlays(container, version: '1');
    expect(ScrobbleHandler.services, hasLength(3));
    expect(ScrobbleHandler.services, contains('play-history'));
  });

  test('offline mode counts as offline while the server answers', () async {
    final container = createProviderContainer(overrides: overrides());
    expect(container.read(deskOfflineProvider), isFalse);
    container.read(appSettingsProvider.notifier)
      ..setEnabled(AppSetting.offlineModeToggle, value: true)
      ..setEnabled(AppSetting.manualOffline, value: true);
    expect(container.read(deskOfflineProvider), isTrue);
    expect(container.read(songsSortedHereProvider), isFalse);
  });

  test('offline search looks at saved names, artists and albums', () {
    LibraryItem song(String name, String artist) => _song(name, 'a').copyWith(
      artists: [ArtistRef(id: artist, name: artist)],
    );
    final found = searchSaved(
      'tide',
      albums: [
        const LibraryItem(id: 'x', name: 'Low Tide', kind: ItemKind.album),
        const LibraryItem(id: 'y', name: 'Harbour', kind: ItemKind.album),
      ],
      songs: [
        song('Boat', 'Tide Club'),
        song('High tide', 'B'),
        song('Tide', 'C'),
      ],
    );
    expect([for (final album in found.albums) album.name], ['Low Tide']);
    expect(
      [for (final song in found.songs) song.name],
      ['Tide', 'High tide', 'Boat'],
    );
    expect(
      searchSaved(' ', albums: [], songs: [song('A', 'B')]).songs,
      isEmpty,
    );
  });

  test('genre menus get every genre, not the first page', () async {
    final all = [
      for (var i = 0; i < 700; i++)
        LibraryItem(id: '$i', name: 'Genre $i', kind: ItemKind.genre),
    ];
    when(() => client.getGenres(any())).thenAnswer((call) async {
      final query = call.positionalArguments.single as LibraryQuery;
      return LibraryPage(
        items: all.skip(query.startIndex).take(query.limit).toList(),
        totalRecordCount: all.length,
      );
    });
    final container = createProviderContainer(overrides: overrides())
      ..listen(allGenresProvider, (_, _) {});
    expect(await container.read(allGenresProvider.future), hasLength(700));
  });

  test('songs are sorted, liked as now, with those just added', () async {
    when(() => client.getAlbums(any())).thenAnswer(
      (_) async => const LibraryPage(
        items: [
          LibraryItem(id: 'a', name: 'A', kind: ItemKind.album),
          LibraryItem(id: 'new', name: 'New', kind: ItemKind.album),
        ],
      ),
    );
    when(
      () => client.getSongs('new'),
    ).thenAnswer((_) async => LibraryPage(items: [_song('Harbour', 'new')]));
    final container = createProviderContainer(overrides: overrides())
      ..listen(sortedSongsProvider, (_, _) {})
      ..listen(favouriteSongsProvider, (_, _) {});
    container
        .read(filterProvider.notifier)
        .filter(field: EntityFilter.sortName, desc: false);
    await container.read(favouriteSongsProvider.future);
    final songs = await container.read(sortedSongsProvider.future);
    expect([for (final song in songs) song.name], ['Cold', 'Harbour', 'Tide']);
    expect(songs.first.userData.isFavorite, isTrue);
    expect(container.read(songsSortedHereProvider), isTrue);
  });

  testWidgets('typing in a long menu goes to the first match', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: Themes.of(ColorTheme.blackIce),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDeskMenu(
              context,
              position: Offset.zero,
              entries: [
                for (var i = 0; i < 100; i++)
                  DeskMenuItem(label: 'Genre $i', onSelected: () {}),
                DeskMenuItem(
                  label: 'Trip Hop',
                  onSelected: () => chosen.add('trip'),
                ),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text('Trip Hop').hitTestable(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['trip']);
  });

  testWidgets('one menu for all the selected songs', (tester) async {
    final selection = SongSelection()
      ..addAll([_song('Tide', 'a'), _song('Cold', 'a')]);
    addTearDown(selection.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showSelectionMenu(
                context,
                ref,
                selection: selection,
                position: Offset.zero,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Add to playlist'), findsOneWidget);
    expect(find.text('Save on this computer'), findsOneWidget);
    await tester.tap(find.text('Clear selection'));
    await tester.pumpAndSettle();
    expect(selection.isNotEmpty, isFalse);
  });

  testWidgets('the menu of a saved song removes it, and says so', (
    tester,
  ) async {
    late List<DeskMenuEntry> saved;
    late List<DeskMenuEntry> other;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides(),
          savedSongIdsProvider.overrideWithValue({'Tide'}),
        ],
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Consumer(
            builder: (context, ref, _) {
              saved = deskItemMenuEntries(context, ref, _song('Tide', 'a'));
              other = deskItemMenuEntries(context, ref, _song('Cold', 'a'));
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    List<String> labels(List<DeskMenuEntry> entries) => [
      for (final entry in entries)
        if (entry is DeskMenuItem) entry.label,
    ];
    expect(labels(saved), contains('Remove from this computer'));
    expect(labels(other), contains('Save on this computer'));
  });

  testWidgets('a narrow table leaves the title room', (tester) async {
    const columns = [
      SongColumn(label: 'Artist', width: 170, artist: true),
      SongColumn(label: 'Album', width: 170),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: Themes.of(ColorTheme.blackIce),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 740,
              child: SongTableColumns(
                columns: columns,
                child: Column(
                  children: [
                    const SongTableHeader(
                      titleLabel: 'Title',
                      columns: columns,
                      numbers: false,
                      durationLabel: 'Time',
                    ),
                    SongRow(
                      data: const SongRowData(
                        title: 'Song',
                        artist: 'Someone',
                        duration: '3:00',
                        values: ['Someone', 'Album name'],
                      ),
                      onPressed: () {},
                      onFavourite: () {},
                      onMenu: (_) {},
                      favouriteLabel: 'Like',
                      menuLabel: 'More',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final header = tester.getTopLeft(find.text('Artist')).dx;
    // The columns stand under their headings, further right than before.
    expect(tester.getTopLeft(find.text('Someone')).dx, header);
    expect(header, greaterThan(210));
  });
}
