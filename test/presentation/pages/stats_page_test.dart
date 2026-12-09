// The Stats page (`X-Stats` in the design canvas): ListenBrainz connected,
// nothing matched in the library, invented sample data.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_stats.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';
import 'package:jplayer/src/presentation/pages/stats_page.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

import '../design/design_harness.dart';

class _Account extends ListenBrainzAccountNotifier {
  _Account(super.ref, ListenBrainzAccount initial) : super(restore: false) {
    state = initial;
  }
}

const _connected = ListenBrainzAccount(
  status: ListenBrainzStatus.connected,
  userName: 'listener_42',
  token: 'token',
);

ListenBrainzStats _sample() {
  final hourly = [for (var d = 0; d < 7; d++) List<int>.filled(24, 0)];
  for (var d = 0; d < 7; d++) {
    for (var h = 6; h < 24; h++) {
      hourly[d][h] = (d * 7 + h * 3) % 11;
    }
  }
  hourly[4][19] = 40;
  return ListenBrainzStats(
    range: StatsRange.thisMonth,
    userName: 'listener_42',
    lastUpdated: DateTime.now().subtract(const Duration(hours: 3)),
    totalArtists: 212,
    totalAlbums: 348,
    totalSongs: 731,
    activity: [
      for (var d = 1; d <= 30; d++)
        ActivitySlot(start: DateTime.utc(2026, 11, d), listens: 30),
      for (final (i, n) in [64, 37, 74, 22, 25, 29, 70, 23].indexed)
        ActivitySlot(start: DateTime.utc(2026, 12, i + 1), listens: n),
    ],
    hourly: hourly,
    artists: [
      for (final (name, n) in [
        ('Marlow Vance', 142),
        ('The Fern Line', 118),
        ('Ada Kessel', 96),
        ('Northern Brick', 71),
        ('Slow Orbit', 54),
        ('Harbour Mouth', 40),
      ])
        StatsArtist(name: name, listens: n),
    ],
    albums: [
      for (final (name, artist, n) in [
        ('Harbour Lights', 'Marlow Vance', 64),
        ('Brick and Moss', 'Northern Brick', 51),
        ('Half Light', 'Ada Kessel', 47),
      ])
        StatsAlbum(name: name, artistName: artist, listens: n),
    ],
    songs: [
      for (final (title, artist, n) in [
        ('Breakwater', 'Marlow Vance', 31),
        ('Slow Orbit', 'Slow Orbit', 27),
        ('Fern Line', 'The Fern Line', 24),
        ('Half Light', 'Ada Kessel', 22),
        ('Paper Boats', 'Marlow Vance', 19),
      ])
        StatsSong(title: title, artistName: artist, listens: n),
    ],
    countries: const [
      CountryShare(code: 'GBR', artistCount: 64, listens: 400),
      CountryShare(code: 'USA', artistCount: 52, listens: 300),
      CountryShare(code: 'DEU', artistCount: 23, listens: 120),
      CountryShare(code: 'ISL', artistCount: 11, listens: 60),
      CountryShare(code: '', artistCount: 17, listens: 50),
    ],
    countryCount: 19,
  );
}

ListeningTime _time() {
  final artists = [
    for (final (name, minutes, n) in [
      ('The Fern Line', 612, 118),
      ('Marlow Vance', 497, 142),
      ('Ada Kessel', 355, 96),
      ('Northern Brick', 254, 71),
      ('Slow Orbit', 48, 54),
      ('Harbour Mouth', 39, 40),
    ])
      ArtistTime(
        name: name,
        time: Duration(minutes: minutes),
        listens: n,
      ),
  ];
  return ListeningTime(
    artists: artists,
    total: artists.fold(Duration.zero, (sum, a) => sum + a.time),
    listens: 521,
    estimatedListens: 12,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required ListenBrainzAccount account,
  ListenBrainzStats? stats,
  ListeningTime? time,
  double height = 844,
}) async {
  stubScreenPlugins();
  useWindow(tester, 390, height);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isOfflineProvider.overrideWithValue(false),
        listenBrainzAccountProvider.overrideWith(
          (ref) => _Account(ref, account),
        ),
        for (final range in StatsRange.values)
          listenBrainzStatsProvider(range).overrideWith(
            (ref) async => range == StatsRange.thisMonth ? stats : null,
          ),
        for (final range in StatsRange.values)
          artistListeningTimeProvider(range).overrideWith(
            (ref) async => range == StatsRange.thisMonth ? time : null,
          ),
      ],
      child: designApp(const StatsPage()),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadDesignFonts);

  testWidgets('full scroll matches the design', (tester) async {
    await _pump(
      tester,
      account: _connected,
      stats: _sample(),
      time: _time(),
      height: 2400,
    );

    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('ListenBrainz · listener_42 · updated 3 h ago'), findsOne);
    expect(find.text('1,284'), findsNothing);
    expect(find.text('344'), findsOneWidget); // listens Dec 1–8
    expect(find.text('+43% vs Nov'), findsOneWidget); // 344 vs 240
    expect(find.text('from 19 countries'), findsOneWidget);
    expect(find.text('United Kingdom'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    expect(find.text('10 h 12 min'), findsOneWidget); // The Fern Line
    expect(find.text('8 h 17 min'), findsOneWidget); // Marlow Vance
    expect(find.text('142 listens'), findsNothing);
    expect(find.textContaining('12 of 521 listens'), findsOneWidget);
    expect(find.text('Harbour Mouth'), findsNothing); // sixth, collapsed
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/stats_390.png'),
    );

    await tester.tap(find.text('See all'));
    await tester.pump();
    expect(find.text('Harbour Mouth'), findsOneWidget);
  });

  testWidgets('falls back to play counts without listening time', (
    tester,
  ) async {
    await _pump(tester, account: _connected, stats: _sample(), height: 2400);

    expect(find.text('142 listens'), findsOneWidget);
  });

  testWidgets('asks to connect when no account is set', (tester) async {
    await _pump(
      tester,
      account: const ListenBrainzAccount(
        status: ListenBrainzStatus.disconnected,
      ),
    );

    expect(find.text('Connect ListenBrainz to see your stats'), findsOne);
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('says when ListenBrainz has no stats yet', (tester) async {
    await _pump(
      tester,
      account: _connected,
      stats: const ListenBrainzStats(
        range: StatsRange.thisMonth,
        userName: 'listener_42',
      ),
    );

    expect(find.text('No stats for this period yet'), findsOneWidget);
  });
}
