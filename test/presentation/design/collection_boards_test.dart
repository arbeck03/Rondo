import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/playlist_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/collection_parts.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/disc_header.dart';
import 'package:mocktail/mocktail.dart';

import 'board_library.dart';
import 'design_harness.dart';

/// The shared parts of `Album`, `Playlist` and `Smart` (see also
/// `playlist_boards_test.dart` and `catalog_boards_test.dart`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  const flac = [AudioSourceInfo(codec: 'flac', bitRate: 1011000)];
  LibraryItem song(int number, String name, {int? disc, String? guest}) {
    final song = boardSong(name, 'Marlow Vance');
    return song.copyWith(
      indexNumber: number,
      discNumber: disc,
      audioSources: flac,
      duration: Duration(minutes: number == 3 ? 11 : 4, seconds: 8),
      artists: [
        ...song.artists,
        if (guest != null) ArtistRef(id: guest, name: guest),
      ],
    );
  }

  final album = boardAlbum(
    'Low Tide Signals',
    'Marlow Vance',
    2024,
  ).copyWith(genres: ['Indie'], duration: const Duration(minutes: 47));
  final songs = [
    song(1, 'Slipway'),
    song(2, 'Harbour Lights'),
    song(
      3,
      'Slack Water',
      guest: 'The Quiet Arcade with the Low Tide Orchestra',
    ),
    song(4, 'Cold Quay'),
    song(5, 'Lamplighter'),
    song(6, 'Foghorn'),
  ];
  final playlist = boardPlaylists.first;

  Future<void> open(
    WidgetTester tester,
    Widget page, {
    List<LibraryItem>? list,
    PlaybackState? playback,
    double textScale = 1,
    ColorTheme theme = ColorTheme.blackIce,
    Size size = const Size(411, 854),
    _Bar? bar,
  }) => pumpBoard(
    tester,
    page,
    textScale: textScale,
    theme: theme,
    size: size,
    client: BoardClient()
      ..songsOfSet = list ?? songs
      ..playlistSongs = list ?? songs,
    overrides: [
      downloadDatabaseProvider.overrideWithValue(_Downloads()),
      isSongDownloadedProvider.overrideWith(
        (_, id) => id == 'song-Harbour Lights' || id == 'song-Slipway',
      ),
      moreFromArtistProvider.overrideWith((_, _) async => const []),
      similarAlbumsProvider.overrideWith((_, _) async => const []),
      barSongProvider.overrideWithValue(
        playback == null ? null : (list ?? songs)[1],
      ),
      playingSourceProvider.overrideWithValue(playback?.sourceId),
      barPlayingProvider.overrideWithValue(
        playback?.status == PlaybackStatus.playing,
      ),
      if (bar != null) barControlsProvider.overrideWithValue(bar),
    ],
  );
  PlaybackState playing(String id, {bool paused = false}) => PlaybackState(
    album: null,
    songs: songs,
    status: paused ? PlaybackStatus.paused : PlaybackStatus.playing,
    position: Duration.zero,
    cacheProgress: Duration.zero,
    currentMediaIndex: 1,
    sourceId: id,
  );
  Rect play(WidgetTester tester) =>
      tester.getRect(find.byType(CollectionPlayButton));

  testWidgets('Album', (tester) async {
    await open(
      tester,
      AlbumPage(album: album),
      playback: playing(album.id),
    );
    final cover = tester.getRect(
      find.descendant(
        of: find.byType(CollectionHeader),
        matching: find.byType(CoverArt),
      ),
    );
    expect(cover.size, const Size.square(214));
    expect(cover.center.dx, 411 / 2);
    final title = tester.getRect(find.text('Low Tide Signals').last);
    expect(title.top - cover.bottom, 22);
    expect(title.left, 20);
    expect(find.text('2024, Indie, 6 songs, 47 min'), findsOneWidget);
    expect(play(tester).size, const Size.square(56));
    expect(play(tester).right, 391);
    expect(find.byTooltip('Pause'), findsOneWidget);
    for (final row in find.byType(CollectionSongRow).evaluate()) {
      expect(row.size!.height, 54);
    }
    // The lengths line up, whatever stands before them.
    final ends = [
      for (final text in ['4:08', '11:08'])
        for (final element in find.text(text).evaluate())
          tester.getRect(find.byWidget(element.widget)).right,
    ];
    expect(ends.length, greaterThan(3));
    expect(ends.toSet(), hasLength(1));
    // The artists give way, the format doesn't.
    expect(find.text('FLAC 1011'), findsWidgets);
    final format = tester.renderObject<RenderBox>(
      find.descendant(
        of: find.ancestor(
          of: find.text('Slack Water'),
          matching: find.byType(CollectionSongRow),
        ),
        matching: find.text('FLAC 1011'),
      ),
    );
    expect(
      format.size.width,
      closeTo(format.getMaxIntrinsicWidth(double.infinity), 0.5),
    );
    await boardGolden(tester, 'collection_album');
  });

  testWidgets('play starts, pauses and goes on', (tester) async {
    final bar = _Bar();
    when(bar.togglePlay).thenAnswer((_) async {});
    await open(
      tester,
      AlbumPage(album: album),
      playback: playing(album.id),
      bar: bar,
    );
    await tester.tap(find.byTooltip('Pause'));
    verify(bar.togglePlay).called(1);

    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      AlbumPage(album: album),
      playback: playing(album.id, paused: true),
      bar: bar,
    );
    await tester.tap(find.byTooltip('Play Low Tide Signals'));
    verify(bar.togglePlay).called(1);

    // Another album plays: this one offers to start.
    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      AlbumPage(album: album),
      playback: playing('other'),
      bar: bar,
    );
    expect(find.byTooltip('Pause'), findsNothing);
    expect(find.byTooltip('Play Low Tide Signals'), findsOneWidget);
  });

  testWidgets('two discs keep their headings', (tester) async {
    await open(
      tester,
      AlbumPage(album: album),
      size: const Size(411, 1200),
      list: [
        song(1, 'Slipway', disc: 1),
        song(2, 'Harbour Lights', disc: 1),
        song(1, 'Cold Quay', disc: 2),
        song(2, 'Foghorn', disc: 2),
      ],
    );
    expect(find.byType(DiscHeader), findsNWidgets(2));
    await boardGolden(tester, 'collection_discs');
  });

  testWidgets('an album without year and genre leaves them out', (
    tester,
  ) async {
    await open(
      tester,
      AlbumPage(album: album.copyWith(productionYear: null, genres: [])),
    );
    expect(find.text('6 songs, 47 min'), findsOneWidget);
  });

  testWidgets('a long title at 130% text', (tester) async {
    const long =
        'Everything the Harbour Left Behind When the Last of the Boats Went '
        'Out Again and Nobody Came to Wave';
    await open(
      tester,
      AlbumPage(
        album: album.copyWith(
          name: long,
          albumArtists: const [
            ArtistRef(id: '1', name: 'Marlow Vance'),
            ArtistRef(id: '2', name: 'The Quiet Arcade'),
            ArtistRef(
              id: '3',
              name: 'The Low Tide Orchestra and the Choir of the Harbour',
            ),
          ],
        ),
      ),
      textScale: 1.3,
      size: const Size(360, 854),
    );
    expect(tester.takeException(), isNull);
    expect(tester.widget<Text>(find.text(long).last).maxLines, 3);
    await boardGolden(tester, 'collection_album_long');
  });

  testWidgets("someone else's playlist with a description", (tester) async {
    const words =
        'Songs for the way home when it is late and the road is empty, a few '
        'loud ones to stay awake and slow ones for the last ten minutes.';
    await open(
      tester,
      PlaylistPage(
        playlist: playlist.copyWith(
          owner: 'robin',
          readOnly: true,
          overview: words,
        ),
      ),
    );
    expect(
      find.text('Made by robin, 6 songs, 2 h 51 min'),
      findsOneWidget,
    );
    expect(find.byTooltip('Edit this playlist'), findsNothing);
    final note = find.text(words);
    final before = tester.getSize(note).height;
    await tester.tap(note);
    await tester.pump();
    expect(tester.getSize(note).height, greaterThan(before));
    await tester.tap(note);
    await tester.pump();
    expect(tester.getSize(note).height, before);
    await boardGolden(tester, 'collection_playlist_other');
  });

  testWidgets('a playlist without a cover shows those of four albums', (
    tester,
  ) async {
    await open(
      tester,
      PlaylistPage(playlist: playlist),
      list: [
        for (final (i, album) in ['a', 'a', 'b', 'c', 'd', 'e'].indexed)
          song(i + 1, 'Song $i').copyWith(
            albumId: album,
            octoExternal: true,
            externalCoverUrl: 'https://example.com/$album.jpg',
          ),
      ],
    );
    final mosaic = tester.widget<CoverMosaic>(find.byType(CoverMosaic));
    expect(mosaic.images.toSet(), hasLength(4));
  });

  testWidgets('an empty playlist has nothing to play', (tester) async {
    await open(tester, PlaylistPage(playlist: playlist), list: const []);
    expect(find.text('No songs yet'), findsOneWidget);
    expect(
      tester
          .widget<CollectionPlayButton>(find.byType(CollectionPlayButton))
          .onPlay,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('1000 songs are built as they come into view', (tester) async {
    final many = [for (var i = 0; i < 1000; i++) song(i + 1, 'Song $i')];
    await open(tester, PlaylistPage(playlist: playlist), list: many);
    expect(
      find.text('Made by you, 1000 songs, 2 h 51 min'),
      findsOneWidget,
    );
    expect(
      find.byType(LibraryCollectionRow, skipOffstage: false).evaluate().length,
      lessThan(30),
    );
    final scroll = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();
    expect(find.text('Song 999'), findsOneWidget);
    expect(
      find.byType(LibraryCollectionRow, skipOffstage: false).evaluate().length,
      lessThan(40),
    );
  });

  testWidgets('a playlist at 130% text on a small phone', (tester) async {
    await open(
      tester,
      PlaylistPage(playlist: playlist),
      playback: playing(playlist.id),
      textScale: 1.3,
      size: const Size(360, 854),
    );
    expect(tester.takeException(), isNull);
    await boardGolden(tester, 'collection_playlist_130');
  });

  for (final theme in ColorTheme.values) {
    test('the play icon reads on its circle in ${theme.name}', () {
      final p = AppPalette.of(theme);
      final (a, b) = (
        p.accent.computeLuminance() + 0.05,
        p.onAccent.computeLuminance() + 0.05,
      );
      expect(a > b ? a / b : b / a, greaterThan(4.5));
    });
  }
}

class _Downloads extends Mock implements DownloadDatabase {
  @override
  Future<List<DownloadedSong>> getDownloadedSongs([String? albumId]) async =>
      const [];

  @override
  Future<List<DownloadedSong>> getDownloadedPlaylistSongs(
    String playlistId,
  ) async => const [];

  @override
  Future<bool> isAlbumDownloaded(String albumId) async => false;

  @override
  Future<bool> isPlaylistDownloaded(String playlistId) async => false;

  @override
  Future<void> updateDownloadedAlbum(LibraryItem album) async {}
}

class _Bar extends Mock implements BarControls {}
