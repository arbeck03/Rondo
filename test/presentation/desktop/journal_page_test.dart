import 'dart:io';

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/journal_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/journal_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

List<LibraryItem> _album(String id) => [
  for (var i = 1; i <= 9; i++)
    LibraryItem(
      id: '$id-$i',
      name: '$id song $i',
      kind: ItemKind.song,
      albumId: id,
      albumName: id,
      albumArtist: '$id artist',
      artists: [ArtistRef(id: id, name: '$id artist')],
      indexNumber: i,
      duration: const Duration(minutes: 4),
    ),
];

class _Saver extends FileSelectorPlatform with MockPlatformInterfaceMixin {
  _Saver(this.path);

  final String path;

  @override
  Future<FileSaveLocation?> getSaveLocation({
    List<XTypeGroup>? acceptedTypeGroups,
    SaveDialogOptions options = const SaveDialogOptions(),
  }) async => FileSaveLocation(path);
}

void main() {
  final now = DateTime(2026, 12, 22, 21);

  Future<void> pump(WidgetTester tester, Size size) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final albums = albumsOf([..._album('Low Tide'), ..._album('Glass')]);
    final container = createProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        coverColorProvider.overrideWith((ref, key) async => null),
        statsArtistMatchProvider.overrideWith((ref, name) async => null),
        journalHistoryProvider.overrideWith(
          (ref, year) => AsyncData(
            ListeningHistory(
              albums: albums,
              plays: [
                (
                  song: _album('Glass').first,
                  at: DateTime(2026, 12, 21, 9),
                  elsewhere: false,
                ),
                for (final (i, song) in _album('Low Tide').indexed)
                  (
                    song: song,
                    at: DateTime(2026, 12, 22, 8, 4 * i),
                    elsewhere: false,
                  ),
                for (final (i, song) in _album('Glass').take(7).indexed)
                  (
                    song: song,
                    at: DateTime(2026, 12, 22, 17, 4 * i),
                    elsewhere: false,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: const Material(child: DeskJournalPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(1200, 760), Size(1020, 560), Size(640, 700)]) {
    testWidgets('the day, the day before and the year at ${size.width}', (
      tester,
    ) async {
      await pump(tester, size);
      expect(find.text('Tuesday'), findsOneWidget);
      expect(find.text('1 h 04'), findsOneWidget);
      expect(find.text('2 albums, 16 songs'), findsOneWidget);
      expect(find.text('7 of 9 songs'), findsOneWidget);
      expect(find.text('First thing you played'), findsOneWidget);

      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is DeskIconButton && w.label == 'Day before',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Monday'), findsOneWidget);

      for (final view in ['Week', 'Month', 'Year']) {
        await tester.tap(find.text(view));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: view);
      }
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('Came back most'), findsOneWidget);
      expect(find.byType(AlbumCountRow), findsNWidgets(2));
      expect(find.text('From ListenBrainz'), findsOneWidget);
    });
  }

  testWidgets('the year is saved as a picture', (tester) async {
    final folder = Directory.systemTemp.createTempSync('rondo_year');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/year.png');
    FileSelectorPlatform.instance = _Saver(file.path);
    await pump(tester, const Size(1200, 760));
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Share as a picture'));
      await tester.pump();
      for (var i = 0; i < 50 && !file.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    expect(file.lengthSync(), greaterThan(5000));
    expect(find.text('Picture saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });
}
