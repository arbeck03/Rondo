import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/library/check_up.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/check_up_provider.dart';
import 'package:jplayer/src/domain/providers/chosen_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/storage_use_provider.dart';
import 'package:jplayer/src/domain/providers/trip_pack_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/downloads_page.dart';
import 'package:jplayer/src/presentation/pages/saved/pack_page.dart';
import 'package:jplayer/src/presentation/pages/saved/save_rules.dart';
import 'package:jplayer/src/presentation/pages/saved/saved_parts.dart';
import 'package:jplayer/src/presentation/pages/saved/saving_page.dart';
import 'package:jplayer/src/presentation/pages/settings/check_up_page.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';
import 'package:mocktail/mocktail.dart';

import 'board_library.dart';
import 'design_harness.dart';

const _mb = 1024 * 1024;
const _gb = 1024 * _mb;
final _now = DateTime(2026, 12, 24, 9);

class _Saver extends StateNotifier<AutoSaves> with Mock implements AutoSaver {
  _Saver(super.state);
}

class _Scanner extends StateNotifier<CoverScan>
    with Mock
    implements CoverScanner {
  _Scanner(super.state);

  @override
  Future<void> run() async {}

  @override
  Future<void> skip(String albumId) async =>
      state = state.copyWith(skipped: {...state.skipped, albumId});
}

LibraryItem _named(String name) =>
    boardAlbums.firstWhere((album) => album.name == name);

DownloadedAlbum _saved(LibraryItem album, int megabytes, int age) =>
    DownloadedAlbum(
      item: album,
      sizeInBytes: megabytes * _mb,
      downloadDate: _now.subtract(Duration(days: age)),
    );

final _albums = [
  _saved(_named('Low Tide Signals'), 318, 1),
  _saved(_named('Night Ferry'), 412, 3),
  _saved(_named('Kite Season'), 96, 4),
  for (var i = 0; i < 15; i++)
    _saved(boardAlbums[i % boardAlbums.length], 200, 10 + i),
];

final _songs = [
  for (var i = 0; i < 195; i++)
    DownloadedSong(
      item: LibraryItem(
        id: 's$i',
        name: 'Landfall $i',
        kind: ItemKind.song,
        duration: const Duration(minutes: 4),
        artists: const [ArtistRef(id: 'a', name: 'Mara Lind')],
      ),
      filePath: '/tmp/s$i.flac',
      sizeInBytes: 20 * _mb,
      downloadDate: _now,
    ),
];

List<Override> _phone({
  List<DownloadedAlbum>? albums,
  bool playlists = true,
  List<DownloadedSong>? songs,
  AutoSaves saves = const AutoSaves(),
  int free = 35 * _gb,
}) => [
  downloadedAlbumsProvider.overrideWith((_) async => albums ?? _albums),
  downloadedPlaylistsProvider.overrideWith(
    (_) async => [
      if (playlists)
        DownloadedPlaylist(
          item: boardPlaylists.first,
          sizeInBytes: (1.1 * _gb).round(),
          downloadDate: _now.subtract(const Duration(days: 2)),
        ),
    ],
  ),
  downloadedSongsProvider.overrideWith((_) async => songs ?? _songs),
  standaloneDownloadedSongsProvider.overrideWith((_) async => const []),
  savedPlaylistSongCountProvider.overrideWith((_, _) async => 42),
  wholeAlbumIdsProvider.overrideWith(
    (_) async => {for (final album in albums ?? _albums) album.item.id},
  ),
  storageUseProvider.overrideWith(
    (_) async => (
      saved: (5.4 * _gb).round(),
      recent: (1.4 * _gb).round(),
      covers: 0,
      savedSongs: 210,
    ),
  ),
  phoneRoomReaderProvider.overrideWithValue(
    () async => (free: free, total: 128 * _gb),
  ),
  autoSaverProvider.overrideWith((_) => _Saver(saves)),
  networkTypeProvider.overrideWith(
    (_) => NetworkTypeNotifier(hasCellular: false),
  ),
];

KeptAlbum _kept(String name, {bool done = false, int megabytes = 318}) =>
    KeptAlbum(
      album: _named(name),
      reasons: const {KeptFor.trip},
      bytes: megabytes * _mb,
      songs: 9,
      done: done,
    );

AutoSaves _packing({SaveHalt? halt, bool paused = false, int done = 7}) {
  final kept = [
    for (final (i, album) in boardAlbums.take(12).indexed)
      _kept(album.name, done: i < done),
  ];
  return AutoSaves(
    trip: const Trip(kind: TripKind.flight, removeWhenHome: true),
    albums: {for (final album in kept) album.album.id: album},
    halt: halt,
    paused: paused,
  );
}

class _Activity extends DownloadActivityNotifier {
  _Activity(this.collections);

  final Map<String, double> collections;

  @override
  DownloadActivity build() => DownloadActivity(collections: collections);
}

PackPlan _plan(int hours) => PackPlan([
  for (final album in boardAlbums.take(hours < 12 ? 12 : boardAlbums.length))
    (
      album: album,
      length: const Duration(minutes: 45),
      bytes: 324 * _mb,
      songs: 9,
    ),
], enough: hours < 12);

HistoryAlbum _library(LibraryItem album) =>
    HistoryAlbum(item: album, songs: const []);

final CheckUp _checkUp = (
  albums: 412,
  good: 381,
  findings: {
    CheckUpKind.cover: [
      for (final album in boardAlbums.take(12)) CheckUpFinding(_library(album)),
    ],
    CheckUpKind.quality: [
      for (final album in boardAlbums.take(9))
        CheckUpFinding(_library(album), count: 9, rate: 128),
    ],
    CheckUpKind.gaps: [
      for (final album in boardAlbums.take(4))
        CheckUpFinding(_library(album), missing: const ['4', '7']),
    ],
    CheckUpKind.twice: [
      for (final album in boardAlbums.take(3))
        for (final format in ['FLAC', 'MP3'])
          CheckUpFinding(_library(album), formats: {format}),
    ],
    CheckUpKind.tags: [
      for (final album in boardAlbums.take(3))
        CheckUpFinding(_library(album), noYear: true),
    ],
  },
);

List<Override> _checked([CheckUp? result]) => [
  checkUpProvider.overrideWith((_) => AsyncData(result ?? _checkUp)),
  coverScanProvider.overrideWith((_) => _Scanner(const CoverScan())),
  chosenCoversDirectoryProvider.overrideWithValue(
    () => Directory.systemTemp.createTemp('covers'),
  ),
  coverChoicesProvider.overrideWith(
    (_, key) async => [
      for (var i = 0; i < (key.album.length.isEven ? 3 : 0); i++)
        'asset:///assets/images/album_sample.png',
    ],
  ),
];

void main() {
  setUpAll(loadDesignFonts);

  testWidgets('Offline', (tester) async {
    await pumpBoard(tester, const DownloadsPage(), overrides: _phone());
    await settleBoard(tester);
    expect(find.text('18 albums'), findsOneWidget);
    expect(find.text('enough for 13 hours'), findsOneWidget);
    await boardGolden(tester, 'offline_page');
  });

  testWidgets('RemoveSave', (tester) async {
    await pumpBoard(tester, const DownloadsPage(), overrides: _phone());
    await settleBoard(tester);
    await tester.tap(find.byTooltip('Remove Low Tide Signals').first);
    await settleBoard(tester);
    expect(find.textContaining('Frees 318'), findsOneWidget);
    await boardGolden(tester, 'remove_save');
  });

  testWidgets('OfflineNone', (tester) async {
    await pumpBoard(
      tester,
      const DownloadsPage(),
      overrides: _phone(albums: [], songs: [], playlists: false),
    );
    await settleBoard(tester);
    await boardGolden(tester, 'offline_none');
  });

  testWidgets('the packed bag can be kept or emptied', (tester) async {
    await pumpBoard(
      tester,
      const DownloadsPage(),
      overrides: _phone(saves: _packing(done: 12)),
    );
    await settleBoard(tester);
    await tester.tap(find.byType(PackCard));
    await settleBoard(tester);
    expect(find.text('Keep it all'), findsOneWidget);
    expect(find.text('Remove it now'), findsOneWidget);
    await boardGolden(tester, 'offline_packed');
  });

  testWidgets('an album that only belongs to a playlist has no ×', (
    tester,
  ) async {
    await pumpBoard(
      tester,
      const DownloadsPage(),
      overrides: [
        ..._phone(albums: [_albums.first]),
        wholeAlbumIdsProvider.overrideWith((_) async => <String>{}),
      ],
    );
    await settleBoard(tester);
    expect(find.text('Low Tide Signals'), findsOneWidget);
    expect(find.byTooltip('Remove Low Tide Signals'), findsNothing);
  });

  testWidgets('Pack', (tester) async {
    await pumpBoard(
      tester,
      const PackPage(),
      overrides: [
        ..._phone(),
        packPlanProvider.overrideWith(
          (_, wish) => AsyncData(_plan(wish.hours)),
        ),
      ],
    );
    await settleBoard(tester);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('12 albums'), findsOneWidget);
    await boardGolden(tester, 'pack');
    await tester.tap(find.text('Longer'));
    await tester.pump();
    expect(find.text('24'), findsOneWidget);
    expect(find.textContaining('there is no more to pack'), findsOneWidget);
  });

  testWidgets('Pack leaves no empty strip above the bar', (tester) async {
    const bar = 144.0;
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(padding: const EdgeInsets.only(bottom: bar)),
          child: const PackPage(),
        ),
      ),
      overrides: [
        ..._phone(),
        packPlanProvider.overrideWith(
          (_, wish) => AsyncData(_plan(wish.hours)),
        ),
      ],
    );
    await settleBoard(tester);
    final screen = tester.getRect(find.byType(PackPage)).bottom;
    final button = tester.getRect(
      find.ancestor(
        of: find.text('Pack it'),
        matching: find.byType(PrimaryButton),
      ),
    );
    expect(screen - bar - button.bottom, inInclusiveRange(0, 40));
  });

  testWidgets('Pack does not start when it does not fit', (tester) async {
    await pumpBoard(
      tester,
      const PackPage(),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
      overrides: [
        ..._phone(free: 2 * _gb),
        packPlanProvider.overrideWith(
          (_, wish) => AsyncData(_plan(wish.hours)),
        ),
      ],
    );
    await settleBoard(tester);
    expect(find.textContaining('only 2'), findsOneWidget);
    await boardGolden(tester, 'pack_large_text');
  });

  testWidgets('Saving', (tester) async {
    await pumpBoard(
      tester,
      const SavingPage(),
      overrides: [
        ..._phone(saves: _packing()),
        downloadActivityProvider.overrideWith(
          () => _Activity({boardAlbums[7].id: 0.62}),
        ),
      ],
    );
    await settleBoard(tester);
    expect(find.text('7 of 12'), findsOneWidget);
    expect(find.text('Packing for the flight'), findsOneWidget);
    expect(find.text('Song 6 of 9'), findsOneWidget);
    await boardGolden(tester, 'saving');
  });

  testWidgets('Saving says what it waits for', (tester) async {
    await pumpBoard(
      tester,
      const SavingPage(),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
      overrides: _phone(saves: _packing(halt: SaveHalt.noWifi)),
    );
    await settleBoard(tester);
    expect(find.text('Waiting for Wi-Fi'), findsOneWidget);
    await boardGolden(tester, 'saving_large_text');
  });

  testWidgets('Saving with nothing to do', (tester) async {
    await pumpBoard(tester, const SavingPage(), overrides: _phone());
    await settleBoard(tester);
    expect(find.text('Nothing is being saved'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
  });

  testWidgets('SaveRules', (tester) async {
    await pumpBoard(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showSaveRules(context),
            child: const Text('open'),
          ),
        ),
      ),
      overrides: [
        ..._phone(),
        deviceHasCellularProvider.overrideWithValue(true),
      ],
    );
    await tester.tap(find.text('open'));
    await settleBoard(tester);
    await boardGolden(tester, 'save_rules');
    await tester.tap(find.text('Never use more than'));
    await settleBoard(tester);
    expect(find.text('32 GB'), findsOneWidget);
  });

  testWidgets('On this phone, light, large text', (tester) async {
    await pumpBoard(
      tester,
      const DownloadsPage(),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
      overrides: _phone(),
    );
    await settleBoard(tester);
    await boardGolden(tester, 'offline_large_text');
  });

  testWidgets('Health', (tester) async {
    await pumpBoard(tester, const CheckUpPage(), overrides: _checked());
    await settleBoard(tester);
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('FLAC and MP3 next to each other'), findsOneWidget);
    await boardGolden(tester, 'health');
  });

  testWidgets('Health with nothing wrong', (tester) async {
    await pumpBoard(
      tester,
      const CheckUpPage(),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
      overrides: _checked((albums: 40, good: 40, findings: const {})),
    );
    await settleBoard(tester);
    expect(find.text('Everything is in order'), findsOneWidget);
    expect(find.text('Send the list to my computer'), findsNothing);
    await boardGolden(tester, 'health_good');
  });

  testWidgets('HealthFix', (tester) async {
    await pumpBoard(
      tester,
      const CheckUpListPage(kind: CheckUpKind.cover),
      overrides: _checked(),
    );
    await settleBoard(tester);
    expect(find.text('12 without a cover'), findsOneWidget);
    await boardGolden(tester, 'health_fix');
  });

  testWidgets('the other findings are a list', (tester) async {
    await pumpBoard(
      tester,
      const CheckUpListPage(kind: CheckUpKind.gaps),
      overrides: _checked(),
    );
    await settleBoard(tester);
    expect(find.textContaining('Numbers 4, 7 are missing'), findsWidgets);
    await boardGolden(tester, 'health_gaps');
  });
}
