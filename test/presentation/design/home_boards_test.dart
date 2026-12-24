import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/mix_maker.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/song_skips_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/presentation/pages/pages.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'board_library.dart';
import 'design_harness.dart';

final _now = DateTime(2026, 12, 22, 21, 20);

/// Ten songs for every album of the boards.
final _songs = [
  for (final album in boardAlbums)
    for (var i = 1; i <= 10; i++)
      LibraryItem(
        id: '${album.id}-$i',
        name: '${album.name} $i',
        kind: ItemKind.song,
        albumId: album.id,
        albumName: album.name,
        albumArtist: album.albumArtist,
        artists: album.artists,
        genres: const ['Indie'],
        indexNumber: i,
        gain: -4.0 - i,
        productionYear: album.productionYear,
        duration: const Duration(minutes: 4, seconds: 20),
      ),
];
final _albums = albumsOf(_songs);

List<PlayedSong> _play(String album, DateTime at, {int count = 10}) => [
  for (final (i, song) in _albums['album-$album']!.songs.take(count).indexed)
    (song: song, at: at.add(Duration(seconds: 260 * i))),
];

final _day = [
  ..._play('Kite Season', DateTime(2026, 12, 22, 7, 36)),
  ..._play('Second Light', DateTime(2026, 12, 22, 8, 24), count: 3),
  ..._play('Undergrowth', DateTime(2026, 12, 22, 12, 30)),
  ..._play('Static Bloom', DateTime(2026, 12, 22, 17, 48), count: 7),
  ..._play('Glass Harbor', DateTime(2026, 12, 22, 20)),
];

final _year = [
  for (final (month, album, times) in [
    (3, 'Tin Cathedral', 5),
    (4, 'Second Light', 9),
    (5, 'Second Light', 10),
    (6, 'Night Ferry', 6),
    (7, 'Static Bloom', 4),
    (8, 'Paper Suns', 2),
    (9, 'Undergrowth', 4),
    (10, 'Low Tide Signals', 6),
    (11, 'Low Tide Signals', 7),
  ])
    for (var i = 0; i < times; i++)
      ..._play(album, DateTime(2026, month, 2 * i + 1, 19)),
  ..._day,
];

class _History extends ListeningHistoryNotifier {
  _History(this.plays);

  final List<PlayedSong> plays;

  @override
  Future<ListeningHistory> build() async =>
      ListeningHistory(plays: plays, albums: _albums);
}

ResumePoint _point(String album, int song) => (
  item: boardAlbums.firstWhere((item) => item.name == album),
  songId: 'album-$album-$song',
  songName: '$album $song',
  songIndex: song - 1,
  songCount: 10,
  position: const Duration(minutes: 1),
  updatedAt: _now,
);

ComeBack _back(
  String album,
  ComeBackKind kind, {
  int count = 0,
  DateTime? date,
  int? year,
  Season? season,
  int? earlier,
}) => ComeBack(
  album: boardAlbums.firstWhere((item) => item.name == album),
  kind: kind,
  count: count,
  date: date,
  year: year,
  season: season,
  yearsEarlier: earlier,
);

final _comesBack = [
  _back(
    'Kite Season',
    ComeBackKind.yearAgo,
    count: 2,
    year: 1,
    date: DateTime(2025, 12, 22, 20),
  ),
  _back(
    'Tin Cathedral',
    ComeBackKind.notSince,
    count: 14,
    date: DateTime(2026, 6, 10),
  ),
  _back(
    'Second Light',
    ComeBackKind.burst,
    count: 9,
    date: DateTime(2026, 5, 28),
  ),
  _back('Northbound', ComeBackKind.season, count: 3, season: Season.winter),
  _back('Amber Rooms', ComeBackKind.unfinished, count: 5),
  _back('Glass Harbor', ComeBackKind.goesWith, earlier: 5),
];

final _mixes = [
  for (final (slug, name, reason) in [
    ('part-evening', 'Evening hours', 'Because it’s evening'),
    ('steady-metal', 'Metal', 'You skip less here'),
    ('waiting', 'Never played', '214 songs waiting'),
  ])
    GeneratedPlaylist(
      item: LibraryItem(
        id: EphemeralPlaylistId.dailyMix(slug, _now),
        name: name,
        kind: ItemKind.playlist,
        overview: reason,
      ),
      coverSongs: _songs.take(40).where((s) => s.indexNumber == 1).toList(),
    ),
];

/// A cover's colour, made up from its name.
Color _colour(String id) =>
    HSLColor.fromAHSL(1, id.hashCode.abs() % 360, 0.6, 0.6).toColor();

List<Override> _overrides({
  List<PlayedSong>? plays,
  List<ResumePoint>? points,
  List<ComeBack>? comesBack,
}) => [
  clockProvider.overrideWithValue(() => _now),
  librarySongsProvider.overrideWith((_) async => _songs),
  recommenderProvider.overrideWith((_) async => null),
  listeningHistoryProvider.overrideWith(() => _History(plays ?? _year)),
  comesBackProvider.overrideWith((_) async => comesBack ?? _comesBack),
  jumpBackInProvider.overrideWithValue(
    points ??
        [
          _point('Low Tide Signals', 2),
          _point('Night Ferry', 7),
          _point('Paper Suns', 4),
        ],
  ),
  recentlyAddedAlbumsProvider.overrideWith(
    (_) async => [
      for (final album in boardAlbums.take(5))
        album.copyWith(dateAdded: DateTime(2026, 12, 10)),
    ],
  ),
  homeMixesProvider.overrideWith((_) => AsyncData(_mixes)),
  coverColorProvider.overrideWith((_, key) async => _colour(key.$1.id)),
];

void _wayTo(ProviderContainer container) {
  final list = container.read(onTheWayProvider.notifier);
  // ignore: invalid_use_of_protected_member
  list.state = OnTheWay(
    requests: [
      WantedAlbum(
        title: 'Wireframe',
        artist: 'Harbor Static',
        lidarrId: 1,
        since: DateTime(2026),
        stage: WayStage.downloading,
      ),
      WantedAlbum(
        title: 'Low Voltage',
        artist: 'Harbor Static',
        lidarrId: 2,
        since: DateTime(2026),
        stage: WayStage.found,
      ),
    ],
  );
}

class _Skips extends Mock implements SongSkipsDatabase {
  final List<String> skipped = [];

  @override
  Future<void> add({
    required String songId,
    required DateTime at,
    Duration position = Duration.zero,
  }) async => skipped.add(songId);
}

class _MixSongs extends TodaysPlaylistSongsNotifier {
  @override
  Future<List<LibraryItem>> build(String playlistId) async =>
      _songs.take(12).toList();

  @override
  Future<void> replace(List<LibraryItem> songs) async =>
      state = AsyncData(songs);
}

MixMaker _maker() {
  final library = LibraryIndex(_songs);
  final plays = [
    for (final play in _year)
      (key: library.keyOf(play.song)!, at: play.at.toUtc()),
  ];
  return MixMaker(
    Recommender(
      library: library,
      profile: TasteProfile.build(library: library, plays: plays, now: _now),
      plays: plays,
      clock: () => _now,
    ),
    clock: () => _now,
  );
}

void main() {
  setUpAll(() async {
    await loadDesignFonts();
    appInfo = PackageInfo(
      appName: 'Rondo',
      packageName: 'org.arbeck03.rondo',
      version: '1.0.0',
      buildNumber: '1',
    );
  });

  testWidgets('Home', (tester) async {
    final container = await pumpBoard(
      tester,
      const HomePage(),
      overrides: _overrides(),
    );
    _wayTo(container);
    await settleBoard(tester);
    expect(find.text('Tuesday evening'), findsOneWidget);
    expect(find.text('Song 2 of 10\n38 min left'), findsOneWidget);
    await boardGolden(tester, 'home');
  });

  testWidgets('Home, all of it', (tester) async {
    final container = await pumpBoard(
      tester,
      const HomePage(),
      size: const Size(411, 1500),
      overrides: _overrides(),
    );
    _wayTo(container);
    await settleBoard(tester);
    await boardGolden(tester, 'home_long');
  });

  testWidgets('HomeOffline', (tester) async {
    await pumpBoard(
      tester,
      const HomePage(),
      offline: true,
      overrides: [
        ..._overrides(comesBack: [_comesBack[0], _comesBack[3]]),
        downloadedAlbumsProvider.overrideWith(
          (_) async => [
            for (final name in [
              'Low Tide Signals',
              'Northbound',
              'Night Ferry',
            ])
              DownloadedAlbum(
                item: boardAlbums.firstWhere((item) => item.name == name),
                sizeInBytes: 1,
                downloadDate: _now,
              ),
          ],
        ),
        downloadedSongsProvider.overrideWith(
          (_) async => [
            for (final song in _songs)
              if (song.albumName == 'Low Tide Signals')
                DownloadedSong(
                  item: song,
                  sizeInBytes: 1,
                  downloadDate: _now,
                  filePath: '/x',
                ),
          ],
        ),
        downloadedPlaylistsProvider.overrideWith((_) async => const []),
      ],
    );
    expect(find.text('Only albums you can play right now.'), findsOneWidget);
    expect(find.text('Night Ferry'), findsOneWidget, reason: 'not to resume');
    await boardGolden(tester, 'home_offline');
  });

  testWidgets('HomeNew', (tester) async {
    await pumpBoard(
      tester,
      const HomePage(),
      overrides: _overrides(plays: [], points: [], comesBack: []),
    );
    expect(find.text('Welcome'), findsOneWidget);
    await boardGolden(tester, 'home_new');
  });

  testWidgets('ComesBack', (tester) async {
    await pumpBoard(
      tester,
      const ComesBackPage(),
      size: const Size(411, 1000),
      overrides: _overrides(),
    );
    await boardGolden(tester, 'comes_back');
  });

  testWidgets('ComesBack, nothing due', (tester) async {
    await pumpBoard(
      tester,
      const ComesBackPage(),
      overrides: _overrides(comesBack: []),
    );
    expect(find.text('Nothing is due yet'), findsOneWidget);
    expect(find.text('Play one of these at random'), findsNothing);
  });

  testWidgets('Journal', (tester) async {
    await pumpBoard(tester, const JournalPage(), overrides: _overrides());
    await boardGolden(tester, 'journal');
    await tester.tap(find.text('Week'));
    await settleBoard(tester);
    await boardGolden(tester, 'journal_week');
    await tester.tap(find.text('Month'));
    await settleBoard(tester);
    expect(find.text('December'), findsOneWidget);
  });

  testWidgets('Year', (tester) async {
    await pumpBoard(
      tester,
      const YearPage(),
      size: const Size(411, 1000),
      overrides: _overrides(),
    );
    expect(find.textContaining('Counted since 1 March'), findsOneWidget);
    await boardGolden(tester, 'year');
  });

  testWidgets('Mix', (tester) async {
    final skips = _Skips();
    await pumpBoard(
      tester,
      GeneratedPlaylistPage(playlist: _mixes.first.item),
      overrides: [
        ..._overrides(),
        mixMakerProvider.overrideWithValue(_maker()),
        songSkipsDatabaseProvider.overrideWithValue(skips),
        todaysPlaylistSongsProvider.overrideWith(_MixSongs.new),
        todaysPlaylistsProvider.overrideWith(TodaysPlaylistsNotifier.new),
      ],
    );
    await boardGolden(tester, 'mix');
    final first = _songs.first;
    expect(find.text(first.name), findsOneWidget);
    await tester.tap(
      find.byTooltip('Take ${first.name} out of this mix'),
    );
    await settleBoard(tester);
    expect(find.text(first.name), findsNothing);
    expect(skips.skipped, [first.id]);
  });

  testWidgets('HomeRows', (tester) async {
    final container = await pumpBoard(
      tester,
      const SettingsSectionPage(section: SettingsSection.home),
    );
    await boardGolden(tester, 'home_rows');
    container.read(appSettingsProvider.notifier).setHomeRowOrder([
      HomeRow.leftOff,
      HomeRow.mixes,
      HomeRow.comesBack,
    ]);
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Mixed from your library')).dy,
      lessThan(tester.getTopLeft(find.text('Comes back')).dy),
    );
  });

  for (final (name, theme, scale) in [
    ('large text', ColorTheme.blackIce, 2.0),
    ('light', ColorTheme.paperCobalt, 1.0),
  ]) {
    testWidgets('Home with $name', (tester) async {
      await pumpBoard(
        tester,
        const HomePage(),
        size: Size(411, scale > 1 ? 2600 : 854),
        textScale: scale,
        theme: theme,
        overrides: _overrides(),
      );
      await boardGolden(tester, 'home_${name.replaceAll(' ', '_')}');
    });
  }

  for (final (name, page) in [
    ('comes back', const ComesBackPage() as Widget),
    ('journal', const JournalPage()),
    ('year', const YearPage()),
  ]) {
    testWidgets('$name at twice the text size', (tester) async {
      await pumpBoard(tester, page, textScale: 2, overrides: _overrides());
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('TabletHome', (tester) async {
    await pumpBoard(
      tester,
      const HomePage(),
      size: const Size(1000, 760),
      overrides: _overrides(),
    );
    await boardGolden(tester, 'tablet_home');
  });
}
