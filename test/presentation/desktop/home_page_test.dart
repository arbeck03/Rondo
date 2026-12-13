import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/pages/home_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Mixes extends TodaysPlaylistsNotifier {
  _Mixes(this.playlists);

  final List<GeneratedPlaylist> playlists;

  @override
  Future<List<GeneratedPlaylist>> build() async => playlists;
}

LibraryItem _album(String name, {String artist = 'Marlow Vance'}) =>
    LibraryItem(
      id: name,
      name: name,
      kind: ItemKind.album,
      albumArtist: artist,
    );

void main() {
  final hiddenRows = [
    AppSetting.recentReleasesHidden,
    AppSetting.recentlyPlayedHidden,
    AppSetting.frequentlyPlayedHidden,
    AppSetting.favouritesHidden,
    AppSetting.homePlaylistsHidden,
  ];

  Future<void> pumpHome(
    WidgetTester tester, {
    List<ResumePoint> resume = const [],
    List<GeneratedPlaylist> mixes = const [],
    LibraryItem? onRepeat,
    List<LibraryItem> recentlyAdded = const [],
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1160, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        for (final setting in hiddenRows)
          settingProvider(setting).overrideWithValue(true),
        isOfflineProvider.overrideWithValue(false),
        jumpBackInProvider.overrideWithValue(resume),
        todaysPlaylistsProvider.overrideWith(() => _Mixes(mixes)),
        onRepeatCardProvider.overrideWith((_) async => onRepeat),
        recentlyAddedAlbumsProvider.overrideWith((_) async => recentlyAdded),
        homePlaylistsProvider.overrideWith((_) async => const []),
        likedSongsPlaylistProvider.overrideWithValue(null),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: const Material(child: DeskHomePage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the top row shows where to resume, the mixes and On Repeat', (
    tester,
  ) async {
    await pumpHome(
      tester,
      resume: [
        (
          item: _album('Paper Suns', artist: 'The Quiet Arcade'),
          songId: 's',
          songName: 'Slow Orbit',
          songIndex: 2,
          songCount: 9,
          position: const Duration(minutes: 1, seconds: 12),
          updatedAt: DateTime(2026, 12),
        ),
      ],
      mixes: [
        GeneratedPlaylist(
          item: const LibraryItem(
            id: 'mix-1',
            name: 'Indie mix',
            kind: ItemKind.playlist,
          ),
          coverSongs: [
            const LibraryItem(
              id: 'a',
              name: 'A',
              kind: ItemKind.song,
              albumArtist: 'Vesper Unit',
            ),
            const LibraryItem(
              id: 'b',
              name: 'B',
              kind: ItemKind.song,
              albumArtist: 'Ilse Harrow',
            ),
          ],
        ),
      ],
      onRepeat: const LibraryItem(
        id: 'on-repeat',
        name: 'On Repeat',
        kind: ItemKind.playlist,
      ),
    );

    expect(find.text('JUMP BACK IN'), findsOneWidget);
    expect(find.text('Slow Orbit'), findsOneWidget);
    expect(find.text('Paper Suns · The Quiet Arcade'), findsOneWidget);
    expect(find.text('Resume at 1:12'), findsOneWidget);
    expect(find.text('Indie mix'), findsOneWidget);
    expect(find.text('Vesper Unit and more'), findsOneWidget);
    expect(find.text('On Repeat'), findsOneWidget);
    expect(find.text('Last 30 days'), findsOneWidget);
  });

  testWidgets('empty and hidden rows are left out', (tester) async {
    await pumpHome(tester, recentlyAdded: [_album('Northbound')]);

    expect(find.text('JUMP BACK IN'), findsNothing);
    expect(find.text('Recently added'), findsOneWidget);
    expect(find.text('Northbound'), findsOneWidget);
    expect(find.text('Marlow Vance'), findsOneWidget);
    expect(find.text('Recent releases'), findsNothing);
    expect(find.text('Playlists'), findsNothing);
  });
}
