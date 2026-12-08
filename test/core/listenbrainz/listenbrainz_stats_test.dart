import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_stats.dart';

int _ts(int y, int m, int d) =>
    DateTime.utc(y, m, d).millisecondsSinceEpoch ~/ 1000;

void main() {
  group('parsing', () {
    test('artists, albums and songs', () {
      final artists = parseArtists({
        'artists': [
          {
            'artist_mbid': 'a-1',
            'artist_name': 'Morphine',
            'listen_count': 19,
          },
          {
            'artist_mbids': ['a-2'],
            'artist_name': 'Hey Colossus',
            'listen_count': 17,
          },
          {'listen_count': 3},
        ],
      });
      expect(artists.map((a) => (a.name, a.mbid, a.listens)), [
        ('Morphine', 'a-1', 19),
        ('Hey Colossus', 'a-2', 17),
      ]);

      final albums = parseAlbums({
        'release_groups': [
          {
            'artist_name': 'Morphine',
            'caa_id': 14670890955,
            'caa_release_mbid': 'rel-1',
            'listen_count': 18,
            'release_group_mbid': 'rg-1',
            'release_group_name': 'Cure for Pain',
          },
        ],
      });
      expect(albums.single.name, 'Cure for Pain');
      expect(albums.single.releaseGroupMbid, 'rg-1');
      expect(
        albums.single.coverUrl,
        'https://coverartarchive.org/release/rel-1/14670890955-250.jpg',
      );

      final songs = parseSongs({
        'recordings': [
          {
            'artist_name': 'Morphine',
            'listen_count': 3,
            'release_name': 'Cure for Pain',
            'track_name': 'Buena',
          },
        ],
      });
      expect(songs.single.title, 'Buena');
      expect(songs.single.albumName, 'Cure for Pain');
      expect(songs.single.coverUrl, isNull);
    });

    test('a missing payload parses to nothing', () {
      expect(parseArtists(null), isEmpty);
      expect(parseActivity(null), isEmpty);
      expect(parseHourly(null), isNull);
      expect(parseCountries(null), isEmpty);
    });

    test('daily activity becomes a Monday-first grid', () {
      final grid = parseHourly({
        'daily_activity': {
          'Monday': [
            {'hour': 7, 'listen_count': 2},
          ],
          'Sunday': [
            {'hour': 23, 'listen_count': 5},
          ],
        },
      })!;
      expect(grid[0][7], 2);
      expect(grid[6][23], 5);
      expect(grid.expand((r) => r).reduce((a, b) => a + b), 7);
    });

    test('countries beyond the top four are summed as Other', () {
      final countries = parseCountries({
        'artist_map': [
          for (final (code, n) in [
            ('GBR', 72),
            ('USA', 133),
            ('FRA', 38),
            ('AUS', 23),
            ('DEU', 21),
            ('CAN', 14),
          ])
            {'country': code, 'artist_count': n, 'listen_count': n * 2},
        ],
      });
      expect(countries.map((c) => (c.name, c.artistCount)), [
        ('United States', 133),
        ('United Kingdom', 72),
        ('France', 38),
        ('Australia', 23),
        ('Other', 35),
      ]);
    });
  });

  group('activityChart', () {
    List<ActivitySlot> days(DateTime from, List<int> counts) => [
      for (final (i, n) in counts.indexed)
        ActivitySlot(
          start: DateTime.utc(from.year, from.month, from.day + i),
          listens: n,
        ),
    ];

    test('a month in progress is padded and compared day for day', () {
      final slots = parseActivity({
        'listening_activity': [
          for (var d = 1; d <= 30; d++)
            {'from_ts': _ts(2026, 11, d), 'listen_count': d <= 5 ? 10 : 99},
          for (var d = 1; d <= 5; d++)
            {'from_ts': _ts(2026, 12, d), 'listen_count': d == 3 ? 30 : 6},
        ],
      });

      final chart = activityChart(StatsRange.thisMonth, slots);

      expect(chart.bars, hasLength(31));
      expect(chart.bars.first.start, DateTime.utc(2026, 12));
      expect(chart.bars[5].listens, isNull);
      expect(chart.bars.last.start, DateTime.utc(2026, 12, 31));
      expect(chart.total, 54);
      expect(chart.previousTotal, 50);
      expect(chart.changePercent, 8);
      expect(chart.busiest?.start, DateTime.utc(2026, 12, 3));
    });

    test('a week starts on Monday and has seven bars', () {
      final slots = [
        ...days(DateTime.utc(2026, 11, 23), [1, 0, 8, 1, 10, 11, 12]),
        ...days(DateTime.utc(2026, 11, 30), [0, 1, 0, 7, 1, 31]),
      ];

      final chart = activityChart(StatsRange.thisWeek, slots);

      expect(chart.bars, hasLength(7));
      expect(chart.bars.first.start, DateTime.utc(2026, 11, 30));
      expect(chart.bars.last.listens, isNull);
      expect(chart.total, 40);
      expect(chart.previousTotal, 31);
    });

    test('all time starts at the first year with listens', () {
      final slots = [
        for (var y = 2002; y <= 2026; y++)
          ActivitySlot(
            start: DateTime.utc(y),
            listens: y < 2010 ? 0 : y - 2000,
          ),
      ];

      final chart = activityChart(StatsRange.allTime, slots);

      expect(chart.bars.first.start.year, 2010);
      expect(chart.bars, hasLength(17));
      expect(chart.previousTotal, isNull);
      expect(chart.changePercent, isNull);
      expect(chart.busiest?.start.year, 2026);
    });

    test('no slots give an empty chart', () {
      expect(activityChart(StatsRange.thisYear, const []).bars, isEmpty);
    });
  });

  group('heat map', () {
    test('shifts UTC hours into the local zone, across days', () {
      final utc = [for (var d = 0; d < 7; d++) List<int>.filled(24, 0)];
      utc[0][22] = 4; // Monday 22:00 UTC
      utc[6][23] = 1; // Sunday 23:00 UTC

      final local = localHeatmap(utc, const Duration(hours: 3));

      expect(local[1][0], 4); // Tuesday 01:00 → column 0–3
      expect(local[0][0], 1); // Monday 02:00, wrapped from Sunday
      expect(local.expand((r) => r).reduce((a, b) => a + b), 5);
    });

    test('levels split the busiest cell into quarters', () {
      expect(heatLevel(0, 40), 0);
      expect(heatLevel(1, 40), 1);
      expect(heatLevel(10, 40), 1);
      expect(heatLevel(11, 40), 2);
      expect(heatLevel(40, 40), 4);
      expect(heatLevel(3, 0), 0);
    });
  });
}
