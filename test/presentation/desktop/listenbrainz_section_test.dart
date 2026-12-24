import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_stats.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';
import 'package:jplayer/src/presentation/desktop/pages/stats/listenbrainz_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Account extends ListenBrainzAccountNotifier {
  _Account(super.ref, ListenBrainzAccount account) : super(restore: false) {
    state = account;
  }
}

/// A month of listens: the made-up numbers only feed the layout.
ListenBrainzStats _month() {
  final now = DateTime.now().toUtc();
  final start = DateTime.utc(now.year, now.month);
  return ListenBrainzStats(
    range: StatsRange.thisMonth,
    userName: 'listener',
    lastUpdated: now.subtract(const Duration(hours: 3)),
    totalArtists: 212,
    totalAlbums: 348,
    totalSongs: 731,
    artists: [
      for (var i = 0; i < 8; i++)
        StatsArtist(name: 'Singer $i', listens: 100 - i * 10),
    ],
    albums: [
      for (var i = 0; i < 6; i++)
        StatsAlbum(name: 'Album $i', artistName: 'Artist $i', listens: 60 - i),
    ],
    songs: [
      for (var i = 0; i < 7; i++)
        StatsSong(title: 'Song $i', artistName: 'Artist $i', listens: 30 - i),
    ],
    activity: [
      for (var d = 0; d < now.day; d++)
        ActivitySlot(
          start: start.add(Duration(days: d)),
          listens: 10 + (d * 7) % 40,
        ),
    ],
    hourly: [
      for (var d = 0; d < 7; d++) [for (var h = 0; h < 24; h++) (h * d) % 9],
    ],
    countries: const [
      CountryShare(code: 'GBR', artistCount: 64, listens: 400),
      CountryShare(code: 'USA', artistCount: 52, listens: 300),
      CountryShare(code: '', artistCount: 20, listens: 90),
    ],
    countryCount: 14,
  );
}

void main() {
  Future<void> pumpStats(
    WidgetTester tester, {
    required ListenBrainzAccount account,
    ListenBrainzStats? stats,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1160, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        isOfflineProvider.overrideWithValue(false),
        listenBrainzAccountProvider.overrideWith(
          (ref) => _Account(ref, account),
        ),
        listenBrainzStatsProvider.overrideWith((ref, range) async => stats),
        artistListeningTimeProvider.overrideWith((ref, range) async => null),
        statsArtistMatchProvider.overrideWith((ref, name) async => null),
        statsAlbumMatchProvider.overrideWith((ref, key) async => null),
        statsSongMatchProvider.overrideWith((ref, key) async => null),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: const Material(child: SingleChildScrollView(child: ListenBrainzSection())),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('without an account it offers to connect ListenBrainz', (
    tester,
  ) async {
    await pumpStats(
      tester,
      account: const ListenBrainzAccount(
        status: ListenBrainzStatus.disconnected,
      ),
    );
    expect(find.text('Connect ListenBrainz to see your stats'), findsOne);
    expect(find.text('Connect'), findsOne);
    expect(find.text('This month'), findsNothing);
  });

  testWidgets('shows the cards, top lists and countries', (tester) async {
    await pumpStats(
      tester,
      account: const ListenBrainzAccount(
        status: ListenBrainzStatus.connected,
        userName: 'listener',
      ),
      stats: _month(),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('This month'), findsOne);
    expect(find.text('212'), findsOne);
    expect(find.text('from 14 countries'), findsOne);
    expect(find.text('Listening activity'), findsOne);
    expect(find.text('When you listen'), findsOne);
    expect(find.textContaining('Peak: '), findsOne);
    // Five rows each until "See all".
    expect(find.text('Singer 4'), findsOne);
    expect(find.text('Singer 5'), findsNothing);
    expect(find.text('Album 5'), findsNothing);
    expect(find.text('Show all 7'), findsOne);
    expect(find.text('United Kingdom'), findsOne);
    expect(find.text('Other'), findsOne);
    expect(find.text('Open ListenBrainz'), findsOne);

    await tester.tap(find.text('See all').first);
    await tester.pumpAndSettle();
    expect(find.text('Singer 7'), findsOne);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a period without stats says so', (tester) async {
    await pumpStats(
      tester,
      account: const ListenBrainzAccount(
        status: ListenBrainzStatus.connected,
        userName: 'listener',
      ),
    );
    expect(find.text('No stats for this period yet'), findsOne);
  });
}
