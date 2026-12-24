import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/update/app_release.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/queue_cache_report_provider.dart';
import 'package:jplayer/src/domain/providers/save_later_provider.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/pages.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/app_update.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';
import 'package:mocktail/mocktail.dart';

import 'board_library.dart';
import 'design_harness.dart';

class _Downloads extends Mock implements DownloadDatabase {
  @override
  Future<List<DownloadedSong>> getDownloadedSongs([String? albumId]) async =>
      const [];

  @override
  Future<bool> isAlbumDownloaded(String albumId) async => false;
}

class _Wifi extends NetworkTypeNotifier {
  _Wifi() : super(hasCellular: false) {
    state = NetworkType.wifi;
  }
}

class _Update extends AppUpdateNotifier {
  _Update() : super(url: '') {
    state = AppUpdateState(
      enabled: true,
      phase: UpdatePhase.available,
      release: AppRelease(
        id: 'a',
        version: '1.3',
        versionCode: 400,
        url: Uri.parse('https://example.com/rondo.apk'),
        sha256: '',
        size: 31 * 1000 * 1000,
        notes: const [
          'A calmer Home',
          'Lyrics sync better',
          'Fixes for casting',
        ],
      ),
    );
  }
}

Widget _page(Widget child) => Scaffold(
  body: SafeArea(child: SingleChildScrollView(child: child)),
);

const _addresses = ServerAddresses(
  home: 'http://192.168.1.22:4533',
  remote: 'https://music.example.ts.net',
);

void main() {
  setUpAll(loadDesignFonts);

  final album = boardAlbums.firstWhere((a) => a.name == 'Night Ferry');
  final common = [
    downloadDatabaseProvider.overrideWithValue(_Downloads()),
    networkTypeProvider.overrideWith((_) => _Wifi()),
    moreFromArtistProvider.overrideWith((_, _) async => const []),
    similarAlbumsProvider.overrideWith((_, _) async => const []),
  ];

  for (final (name, scale, theme) in [
    ('', 1.0, ColorTheme.blackIce),
    ('_large_light', 2.0, ColorTheme.paperCobalt),
  ]) {
    testWidgets('the server cannot be reached$name', (tester) async {
      await pumpBoard(
        tester,
        _page(LoadTrouble(onRetry: () {})),
        offline: true,
        textScale: scale,
        theme: theme,
        overrides: [
          ...common,
          serverAddressesProvider.overrideWith((_) => _addresses),
        ],
      );
      expect(find.text('Can’t reach your server'), findsOneWidget);
      expect(find.textContaining('at home or away'), findsOneWidget);
      expect(find.text('Play what’s here'), findsOneWidget);
      await boardGolden(tester, 'no_server_now$name');
    });

    testWidgets('the album is not on this phone$name', (tester) async {
      final container = await pumpBoard(
        tester,
        AlbumPage(album: album),
        offline: true,
        textScale: scale,
        theme: theme,
        overrides: common,
      );
      await boardGolden(tester, 'not_saved$name');
      final save = find.text('Save when I’m home');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await settleBoard(tester);
      expect(container.read(saveLaterProvider), {album.id: 'Night Ferry'});
      expect(find.text('Don’t save it'), findsOneWidget);
      expect(save, findsNothing);
    });
  }

  testWidgets('one address is not called two', (tester) async {
    await pumpBoard(
      tester,
      _page(const LoadTrouble()),
      offline: true,
      overrides: [...common, serverAddressesProvider.overrideWith((_) => null)],
    );
    expect(find.textContaining('at home or away'), findsNothing);
    expect(find.text('Can’t reach your server'), findsOneWidget);
  });

  testWidgets('a page the server broke', (tester) async {
    var asked = 0;
    await pumpBoard(
      tester,
      _page(LoadTrouble(onRetry: () => asked++)),
      overrides: common,
    );
    await boardGolden(tester, 'broken');
    await tester.tap(find.text('Try again'));
    expect(asked, 1);
  });

  testWidgets('the app log shows its last lines, newest first', (tester) async {
    final folder = Directory.systemTemp.createTempSync('app_log');
    addTearDown(() => folder.deleteSync(recursive: true));
    await tester.runAsync(() async {
      final log = DeviceLog(directory: () async => folder)
        ..write('[Library] asked http://home/rest/ping?u=sam&t=secret')
        ..write('[Library] no answer');
      DeviceLog.configure(log);
      await log.flush();
    });
    await pumpBoard(
      tester,
      _page(LoadTrouble(onRetry: () {})),
      overrides: common,
    );
    await tester.tap(find.text('See the log'));
    for (var i = 0; i < 6; i++) {
      await settleBoard(tester);
    }
    final newest = tester.getTopLeft(find.textContaining('no answer'));
    final older = tester.getTopLeft(find.textContaining('rest/ping'));
    expect(newest.dy, lessThan(older.dy));
    expect(find.textContaining('secret'), findsNothing);
    expect(find.text('Send the app log'), findsOneWidget);
  });

  testWidgets('offline by choice offers the way back', (tester) async {
    final container = await pumpBoard(
      tester,
      _page(const LoadTrouble()),
      offline: true,
      overrides: [
        ...common,
        manualOfflineProvider.overrideWithValue(true),
      ],
    );
    expect(find.text('Go online'), findsOneWidget);
    expect(find.text('Can’t reach your server'), findsNothing);
    expect(container.read(manualOfflineProvider), isTrue);
  });

  testWidgets('loading shows the shape of the page', (tester) async {
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageTitle('Library'),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
                        sliver: AlbumCardsGridShimmer(
                          device: DeviceType.fromScreenSize(
                            MediaQuery.sizeOf(context),
                          ),
                          count: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      overrides: common,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await boardGolden(tester, 'loading');
  });

  testWidgets('the notices that stay', (tester) async {
    await pumpBoard(
      tester,
      _page(
        const Column(
          children: [
            ManualOfflineBanner(),
            SignedOutBanner(
              account: ServerAccount(
                serverId: 'office',
                serverType: ServerType.subsonic,
                url: 'http://office',
                userId: 'anna',
                userName: 'anna',
                token: '',
                serverName: 'Office',
                needsReauth: true,
              ),
            ),
            AppUpdateBanner(),
          ],
        ),
      ),
      overrides: [
        ...common,
        appUpdateProvider.overrideWith((_) => _Update()),
      ],
    );
    expect(find.text('Office wants your password again'), findsOneWidget);
    expect(find.text('You were signed out there'), findsOneWidget);
    expect(find.text('Look'), findsOneWidget);
    await boardGolden(tester, 'notices');
  });

  testWidgets('what is kept for playing', (tester) async {
    final songs = [
      for (final (i, song) in boardSongs.take(4).indexed)
        (
          item: song,
          filePath: '',
          cachedDate: DateTime.now(),
          sizeInBytes: 31000000 + i * 1000000,
          lastUsedDate: DateTime.now().subtract(Duration(hours: i + 2)),
          onDisk: i != 3,
        ),
    ];
    await pumpBoard(
      tester,
      const QueueCachePage(),
      overrides: [
        ...common,
        queueCacheReportProvider.overrideWith((_) async => songs),
      ],
    );
    expect(find.textContaining('4 songs'), findsOneWidget);
    expect(find.text('The file is gone'), findsOneWidget);
    await boardGolden(tester, 'queue_cache');
  });

  testWidgets('nothing is kept for playing yet', (tester) async {
    await pumpBoard(
      tester,
      const QueueCachePage(),
      overrides: [
        ...common,
        queueCacheReportProvider.overrideWith((_) async => const []),
      ],
    );
    expect(find.text('Nothing is kept yet'), findsOneWidget);
  });
}
