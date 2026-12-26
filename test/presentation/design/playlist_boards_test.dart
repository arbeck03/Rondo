import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/library_keeper_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/smart_playlists/smart_playlist_refresher.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/playlist_page.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/playlist_editor.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';
import 'package:jplayer/src/presentation/widgets/collection_parts.dart';
import 'package:mocktail/mocktail.dart';

import 'board_library.dart';
import 'design_harness.dart';

class _Sync extends Mock implements DownloadSync {}

class _Refresher extends Mock implements SmartPlaylistRefresher {
  @override
  Future<SmartSnapshot?> contents(
    String playlistId, {
    bool force = false,
  }) async => SmartSnapshot(
    playlistId: playlistId,
    songs: boardSongs,
    seed: 1,
    refreshedAt: DateTime.now().subtract(const Duration(hours: 3)),
    definedAt: DateTime(2026),
    matched: boardSongs.length,
  );

  @override
  Future<SmartResult> preview(
    SmartRules rules, {
    String? playlistId,
    void Function(int scanned)? onProgress,
  }) async => SmartResult(
    songs: boardSongs,
    matched: 214,
    scanned: 900,
    truncated: false,
    evaluatedAt: DateTime(2026),
  );
}

class _NothingDownloaded extends Mock implements PlaylistSongsSource {
  @override
  Future<List<LibraryItem>> downloadedSnapshot(String playlistId) async =>
      const [];
}

/// Stops answering after [songs].
class _BreakingClient extends BoardClient {
  _BreakingClient(this.songs);

  final List<LibraryItem> songs;

  @override
  Stream<PlaylistSongsBatch> streamPlaylistSongs(String playlistId) async* {
    if (songs.isNotEmpty) yield PlaylistSongsBatch(songs: songs);
    throw const OfflineException();
  }
}

/// Playlists next to their boards in `design/v2` (`Playlist`,
/// `PlaylistEdit`, `Smart`, `SmartEdit`, `RuleField`, `CoverEdit`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  final playlist = boardPlaylists.first;
  final smart = SmartPlaylist(
    id: SmartPlaylist.newId(),
    name: 'Never played',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    rules: const SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(
            field: SmartField.playCount,
            operator: RuleOperator.equals,
            number: 0,
          ),
          SmartRule(
            field: SmartField.dateAdded,
            operator: RuleOperator.notInLast,
            period: RulePeriod(30, PeriodUnit.days),
          ),
          SmartRule(
            field: SmartField.genre,
            operator: RuleOperator.isNoneOf,
            refs: [RuleRef(id: 'Live', name: 'Live')],
          ),
        ],
      ),
      sort: SmartSort(SmartSortField.dateAdded),
    ),
  );
  final smartOverrides = <Override>[
    smartPlaylistProvider.overrideWith((_, _) => smart),
    smartPlaylistRefresherProvider.overrideWithValue(_Refresher()),
  ];
  Finder icon(RondoIcons icon) =>
      find.byWidgetPredicate((w) => w is RondoIcon && w.icon == icon);

  Future<void> opened(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await settleBoard(tester);
  }

  testWidgets('Playlist', (tester) async {
    await pumpBoard(
      tester,
      PlaylistPage(playlist: playlist),
      overrides: [barSongProvider.overrideWithValue(boardSongs[1])],
    );
    expect(
      find.text('Made by you, 8 songs, 2 h 51 min'),
      findsOneWidget,
    );
    await boardGolden(tester, 'playlist');

    await opened(tester, icon(RondoIcons.search));
    await tester.enterText(find.byType(TextField), 'amber');
    await settleBoard(tester);
    expect(find.byType(LibraryCollectionRow), findsOneWidget);
  });

  testWidgets('Playlist at 200% text, light', (tester) async {
    await pumpBoard(
      tester,
      PlaylistPage(playlist: playlist),
      textScale: 2,
      theme: ColorTheme.paperCobalt,
    );
    await boardGolden(tester, 'playlist_200');
  });

  testWidgets('Playlist on a tablet', (tester) async {
    await pumpBoard(
      tester,
      PlaylistPage(playlist: playlist),
      size: const Size(1180, 800),
    );
    await boardGolden(tester, 'playlist_tablet');
  });

  testWidgets('an empty playlist', (tester) async {
    final client = BoardClient()..playlistSongs = const [];
    await pumpBoard(tester, PlaylistPage(playlist: playlist), client: client);
    expect(find.text('No songs yet'), findsOneWidget);
    await tester.tap(icon(RondoIcons.edit));
    await settleBoard(tester);
    expect(find.text('Edit playlist'), findsOneWidget);
    expect(find.text('Add songs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final loaded in [0, 3]) {
    testWidgets('no pencil when only $loaded songs came', (tester) async {
      final client = _BreakingClient(boardSongs.take(loaded).toList());
      await pumpBoard(
        tester,
        PlaylistPage(playlist: playlist),
        client: client,
        overrides: [
          playlistSongsSourceProvider.overrideWithValue(_NothingDownloaded()),
        ],
      );
      expect(icon(RondoIcons.edit), findsNothing);
    });
  }

  testWidgets('a playlist that lost songs offers them back', (tester) async {
    final keeper = BoardKeeper();
    final repair = (
      playlistId: playlist.id,
      replacements: {'old': boardSongs.first},
    );
    await pumpBoard(
      tester,
      PlaylistPage(playlist: playlist),
      overrides: [
        libraryKeeperProvider.overrideWithValue(keeper),
        playlistRepairsProvider.overrideWith((_) => {playlist.id: repair}),
      ],
    );
    expect(find.textContaining('A song left when its file'), findsOneWidget);
    await boardGolden(tester, 'playlist_replaced');
    await tester.tap(find.text('Put back'));
    await settleBoard(tester);
    expect(keeper.repaired, [repair]);
  });

  testWidgets('PlaylistEdit', (tester) async {
    final client = BoardClient();
    await pumpBoard(
      tester,
      PlaylistPage(playlist: playlist),
      client: client,
      overrides: [downloadSyncProvider.overrideWithValue(_Sync())],
    );
    await opened(tester, icon(RondoIcons.edit));
    expect(find.text('Edit playlist'), findsOneWidget);
    expect(find.text('Add songs'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey(0))).height,
      54,
    );

    await tester.tap(find.text('Half Light'));
    await tester.tap(find.text('Fern Line'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('2 chosen'), findsOneWidget);
    await boardGolden(tester, 'playlist_edit');

    await tester.tap(find.text('To the top'));
    await tester.pump();
    await tester.tap(find.text('Meridian'));
    await tester.pump();
    await tester.tap(find.text('Take out'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await settleBoard(tester);
    expect(client.replaced, [
      'song-Half Light',
      'song-Fern Line',
      'song-Pilot Boat',
      'song-Harbour Lights',
      'song-Amber',
      'song-Brick and Moss',
      'song-Slow Orbit',
    ]);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    final client = BoardClient();
    await pumpBoard(
      tester,
      PlaylistEditor(playlist: playlist, songs: client.playlistSongs),
      client: client,
    );
    await tester.tap(find.text('Meridian'));
    await tester.pump();
    await tester.tap(find.text('To the top'));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await settleBoard(tester);
    expect(find.text('Leave without saving?'), findsOneWidget);
    expect(client.replaced, isNull);
  });

  testWidgets('Smart', (tester) async {
    await pumpBoard(
      tester,
      PlaylistPage(playlist: smart.item),
      overrides: smartOverrides,
    );
    expect(
      find.text('Updates itself, 8 songs, 33 min'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Played 0 times, added more than 30 days ago, except Live',
      ),
      findsOneWidget,
    );
    expect(find.text('added 2021'), findsWidgets);
    expect(icon(RondoIcons.sliders), findsOneWidget);
    await boardGolden(tester, 'smart');

    // How often it changes is in the menu.
    await opened(tester, find.byTooltip('Options for Never played'));
    await opened(tester, find.text('Checked 3 h ago, changes every day'));
    expect(find.text('Check the rules now'), findsOneWidget);
  });

  testWidgets('SmartEdit and RuleField', (tester) async {
    await pumpBoard(
      tester,
      SmartPlaylistEditor(existing: smart),
      overrides: smartOverrides,
    );
    expect(find.text('214 songs match now'), findsOneWidget);
    await boardGolden(tester, 'smart_edit');

    await opened(tester, find.widgetWithText(SecondaryButton, 'Rule'));
    await boardGolden(tester, 'rule_field');

    await tester.tap(find.text('Year'));
    await settleBoard(tester);
    expect(find.text('between'), findsOneWidget);
    expect(find.text('Choose'), findsOneWidget);
    expect(
      find.text('Finish the rules in red to see which songs match.'),
      findsOneWidget,
    );

    await opened(tester, find.text('Choose'));
    await tester.enterText(find.byType(EditableText).at(1), '1990');
    await tester.enterText(find.byType(EditableText).at(2), '1999');
    await tester.pump();
    await tester.tap(find.text('Use'));
    await settleBoard(tester);
    expect(find.text('1990 to 1999'), findsOneWidget);
  });

  testWidgets('CoverEdit', (tester) async {
    await pumpBoard(
      tester,
      PlaylistCoverEditor(playlist: playlist, songs: boardSongs),
    );
    await boardGolden(tester, 'cover_edit_default');
    await tester.tap(find.text('Picture'));
    await settleBoard(tester);
    await boardGolden(tester, 'cover_edit');
    await tester.tap(find.text('Words'));
    await settleBoard(tester);
    await boardGolden(tester, 'cover_edit_words');
    await tester.tap(find.text('Colour'));
    await settleBoard(tester);
    await boardGolden(tester, 'cover_edit_colour');
  });

  testWidgets('PhoneDefault, PhoneOwn', (tester) async {
    await pumpBoard(
      tester,
      PlaylistCoverEditor(
        playlist: LibraryItem(
          id: EphemeralPlaylistId.dailyMix('listenbrainz', DateTime(2026)),
          name: 'ListenBrainz picks',
          kind: ItemKind.playlist,
        ),
        songs: boardSongs,
      ),
    );
    await boardGolden(tester, 'cover_built_in_default');
    await tester.tap(find.text('Picture'));
    await settleBoard(tester);
    await boardGolden(tester, 'cover_built_in_sign');
  });
}
