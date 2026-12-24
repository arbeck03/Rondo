import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/check_up_provider.dart';
import 'package:jplayer/src/domain/providers/chosen_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/check_up_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/privacy_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

List<LibraryItem> _album(String id, List<int> numbers, {int rate = 900000}) => [
  for (final number in numbers)
    LibraryItem(
      id: '$id-$number',
      name: 'Song $number',
      kind: ItemKind.song,
      albumId: id,
      albumName: id,
      albumArtist: 'Mara Lind',
      indexNumber: number,
      productionYear: 1999,
      genres: const ['Ambient'],
      audioSources: [AudioSourceInfo(bitRate: rate, container: 'mp3')],
    ),
];

class _Scanner extends CoverScanner {
  _Scanner(super.ref) : super(serverId: null) {
    state = const CoverScan(looked: {'Bare': false});
  }

  @override
  Future<void> run() async {}
}

void main() {
  Future<ProviderContainer> pump(WidgetTester tester, Widget section) async {
    SharedPreferences.setMockInitialValues({});
    final container = createProviderContainer(
      overrides: [
        libraryAlbumsProvider.overrideWith(
          (ref) async => albumsOf([
            ..._album('Whole', [1, 2, 3]),
            ..._album('Holes', [1, 2, 5]),
            ..._album('Small', [1, 2, 3], rate: 128000),
            ..._album('Bare', [1, 2, 3]),
          ]),
        ),
        coverScanProvider.overrideWith(_Scanner.new),
        chosenCoversDirectoryProvider.overrideWithValue(
          () async => Directory.systemTemp,
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Material(child: SingleChildScrollView(child: section)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('says what is wrong and lists the albums', (tester) async {
    await pump(tester, const CheckUpSection());

    expect(find.text('25%'), findsOneWidget);
    expect(find.text('Some work to do'), findsOneWidget);
    expect(
      find.text('1 of 4 albums have everything they need.'),
      findsOneWidget,
    );
    expect(find.text('Same album twice'), findsNothing);

    await tester.tap(find.text('Gaps in the numbering'));
    await tester.pumpAndSettle();
    expect(find.text('Holes'), findsOneWidget);
    expect(find.text('Mara Lind. Numbers 3, 4 are missing'), findsOneWidget);

    await tester.tap(find.byType(DeskIconButton).first);
    await tester.pumpAndSettle();
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('asks MusicBrainz for a cover only when told to', (tester) async {
    await pump(tester, const CheckUpSection());

    await tester.tap(find.text('Albums without a cover'));
    await tester.pumpAndSettle();
    expect(find.text('Bare'), findsOneWidget);
    expect(find.text('Find a cover'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing left here'), findsOneWidget);
  });

  testWidgets('Privacy switches an address off, with the setting it has', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pump(tester, const PrivacySection());
    Future<void> turn(String host) async {
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is DeskSwitch && w.label.startsWith(host),
        ),
      );
      await tester.pumpAndSettle();
    }

    await turn('lrclib.net');
    expect(container.read(settingProvider(AppSetting.lrclibLyrics)), isFalse);

    await turn('musicbrainz.org');
    expect(
      container.read(appSettingsProvider)[AppSetting.blockedServices],
      'musicBrainz',
    );
    await turn('musicbrainz.org');
    expect(
      container.read(appSettingsProvider)[AppSetting.blockedServices],
      '',
    );
  });
}
