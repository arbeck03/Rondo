import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/widgets/playlist_editor.dart';
import 'package:mocktail/mocktail.dart';

import '../design/board_library.dart';
import '../design/design_harness.dart';
import 'add_songs_harness.dart';

class _Sync extends Mock implements DownloadSync {}

class _Client extends BoardClient {
  Object? error;
  int saves = 0;

  @override
  Future<void> replacePlaylistItems({
    required String playlistId,
    required List<String> itemIds,
  }) async {
    saves++;
    if (error case final error?) throw error;
    replaced = itemIds;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  late _Client client;
  late FakeFinder finder;
  setUp(() {
    client = _Client();
    finder = FakeFinder();
  });

  Future<void> edit(
    WidgetTester tester, {
    LibraryItem? playlist,
    Size size = const Size(411, 854),
    double textScale = 1,
  }) async {
    await pumpBoard(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showPlaylistEditor(
            context,
            playlist ?? boardPlaylists.first,
            insidePlaylist,
          ),
          child: const Text('open'),
        ),
      ),
      client: client,
      size: size,
      textScale: textScale,
      overrides: [
        songFinderProvider.overrideWithValue(finder),
        downloadSyncProvider.overrideWithValue(_Sync()),
      ],
    );
    await tester.tap(find.text('open'));
    await settleBoard(tester);
  }

  Future<void> addTwo(WidgetTester tester) async {
    await tester.tap(find.text('Add songs'));
    await tester.steps();
    await tester.tick('Undersea');
    await tester.tick('Harbor Wall');
    await tester.tap(find.text('Add 2 songs'));
    await tester.steps();
  }

  final before = [for (final song in insidePlaylist) song.id];

  testWidgets('added songs go to the end and are saved with Done', (
    tester,
  ) async {
    await edit(tester);
    await addTwo(tester);
    expect(find.text('10 songs'), findsOneWidget);
    expect(client.saves, 0);
    await tester.tap(find.text('Done'));
    await tester.steps();
    expect(client.replaced, [
      ...before,
      'song-Undersea',
      'song-Harbor Wall',
    ]);
    expect(find.text('Edit playlist'), findsNothing);
  });

  testWidgets('Cancel drops them', (tester) async {
    await edit(tester);
    await addTwo(tester);
    await tester.tap(find.text('Cancel'));
    await tester.steps();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await tester.steps();
    expect(client.saves, 0);
    expect(find.text('Edit playlist'), findsNothing);
  });

  testWidgets('added songs are in the playlist for the next search', (
    tester,
  ) async {
    await edit(tester);
    await addTwo(tester);
    // And one that was taken out can be added again.
    await tester.tap(find.text('Half Light'));
    await tester.pump();
    await tester.tap(find.text('Take out'));
    await tester.steps(2);
    await tester.tap(find.text('Add songs'));
    await tester.steps();
    await tester.look('undersea');
    expect(find.text('Already in'), findsOneWidget);
    await tester.look('half light');
    expect(find.text('Already in'), findsNothing);
    await tester.tick('Half Light');
    await tester.tap(find.text('Add 1 song'));
    await tester.steps();
    await tester.tap(find.text('Done'));
    await tester.steps();
    expect(client.replaced, [
      for (final id in before)
        if (id != 'song-Half Light') id,
      'song-Undersea',
      'song-Harbor Wall',
      'song-Half Light',
    ]);
  });

  testWidgets('a failed save keeps the songs and tries again', (tester) async {
    client.error = const OfflineException();
    await edit(tester);
    await addTwo(tester);
    await tester.tap(find.text('Done'));
    await tester.steps();
    expect(find.text('Could not save the playlist'), findsOneWidget);
    expect(find.text('10 songs'), findsOneWidget);
    client.error = null;
    await tester.tap(find.text('Try again'));
    await tester.steps();
    expect(client.saves, 2);
    expect(client.replaced, [
      ...before,
      'song-Undersea',
      'song-Harbor Wall',
    ]);
  });

  testWidgets('200 songs at once', (tester) async {
    final many = [
      for (var i = 0; i < 200; i++) boardSong('Song $i', 'Marlow Vance'),
    ];
    finder.album = many;
    await edit(tester);
    await tester.tap(find.text('Add songs'));
    await tester.steps();
    await tester.look('northbound');
    await tester.tap(find.text('Add all'));
    await tester.steps(2);
    await tester.tap(find.text('Add 200 songs'));
    await tester.steps();
    expect(find.text('208 songs'), findsOneWidget);
    expect(find.text('Song 199'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.steps();
    expect(client.replaced, [...before, for (final song in many) song.id]);
  });

  testWidgets('no Add songs in a playlist one can not change', (tester) async {
    await edit(
      tester,
      playlist: boardPlaylists.first.copyWith(readOnly: true),
    );
    expect(find.text('Add songs'), findsNothing);
  });

  testWidgets('no Add songs in a playlist with rules', (tester) async {
    await edit(
      tester,
      playlist: boardPlaylists.first.copyWith(id: SmartPlaylist.newId()),
    );
    expect(find.text('Add songs'), findsNothing);
  });

  testWidgets('fits a small phone with 130% text', (tester) async {
    await edit(tester, size: const Size(360, 640), textScale: 1.3);
    await tester.tap(find.text('Pilot Boat'));
    await tester.steps(2);
    expect(find.text('1 chosen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
