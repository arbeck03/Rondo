import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/listenbrainz/country_names.dart';

/// The periods ListenBrainz calculates user statistics for.
enum StatsRange {
  thisWeek('this_week', 'This week'),
  thisMonth('this_month', 'This month'),
  thisYear('this_year', 'This year'),
  allTime('all_time', 'All time');

  const StatsRange(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

@immutable
class StatsArtist {
  const StatsArtist({required this.name, required this.listens, this.mbid});

  final String name;
  final String? mbid;
  final int listens;
}

@immutable
class StatsAlbum {
  const StatsAlbum({
    required this.name,
    required this.artistName,
    required this.listens,
    this.releaseGroupMbid,
    this.caaReleaseMbid,
    this.caaId,
  });

  final String name;
  final String artistName;
  final int listens;
  final String? releaseGroupMbid;
  final String? caaReleaseMbid;
  final int? caaId;

  /// A 250 px front cover from the Cover Art Archive, if ListenBrainz knows
  /// one.
  String? get coverUrl => coverArtUrl(
    caaReleaseMbid: caaReleaseMbid,
    caaId: caaId,
    releaseGroupMbid: releaseGroupMbid,
  );
}

@immutable
class StatsSong {
  const StatsSong({
    required this.title,
    required this.artistName,
    required this.listens,
    this.albumName,
    this.recordingMbid,
    this.caaReleaseMbid,
    this.caaId,
  });

  final String title;
  final String artistName;
  final String? albumName;
  final int listens;
  final String? recordingMbid;
  final String? caaReleaseMbid;
  final int? caaId;

  String? get coverUrl =>
      coverArtUrl(caaReleaseMbid: caaReleaseMbid, caaId: caaId);
}

String? coverArtUrl({
  String? caaReleaseMbid,
  int? caaId,
  String? releaseGroupMbid,
}) {
  if (caaReleaseMbid != null && caaId != null) {
    return 'https://coverartarchive.org/release/$caaReleaseMbid/$caaId-250.jpg';
  }
  if (releaseGroupMbid != null) {
    return 'https://coverartarchive.org/release-group/$releaseGroupMbid/front-250';
  }
  return null;
}

/// One bar of the activity chart: a day, a month or a year, in UTC as
/// ListenBrainz counts them.
@immutable
class ActivitySlot {
  const ActivitySlot({required this.start, required this.listens});

  final DateTime start;
  final int listens;
}

@immutable
class CountryShare {
  const CountryShare({
    required this.code,
    required this.artistCount,
    required this.listens,
  });

  /// ISO 3166-1 alpha-3, as ListenBrainz sends it; empty for "Other".
  final String code;
  final int artistCount;
  final int listens;

  String get name => code.isEmpty ? 'Other' : countryName(code);
}

@immutable
class ListenBrainzStats {
  const ListenBrainzStats({
    required this.range,
    required this.userName,
    this.lastUpdated,
    this.totalArtists,
    this.totalAlbums,
    this.totalSongs,
    this.artists = const [],
    this.albums = const [],
    this.songs = const [],
    this.activity = const [],
    this.hourly,
    this.countries = const [],
    this.countryCount,
  });

  final StatsRange range;
  final String userName;
  final DateTime? lastUpdated;
  final int? totalArtists;
  final int? totalAlbums;
  final int? totalSongs;
  final List<StatsArtist> artists;
  final List<StatsAlbum> albums;
  final List<StatsSong> songs;

  /// The previous period and the current one, oldest first.
  final List<ActivitySlot> activity;

  /// Listens by weekday (Monday first) and hour, in UTC.
  final List<List<int>>? hourly;
  final List<CountryShare> countries;

  /// How many countries the artists come from, all of them.
  final int? countryCount;

  bool get isEmpty =>
      artists.isEmpty &&
      albums.isEmpty &&
      songs.isEmpty &&
      activity.every((slot) => slot.listens == 0);
}

// ---------------------------------------------------------------------------
// Parsing. Every parser takes a stats `payload` and tolerates missing keys.

int _int(Object? value) => value is num ? value.toInt() : 0;

int? _intOrNull(Object? value) => value is num ? value.toInt() : null;

String? _string(Object? value) =>
    value is String && value.isNotEmpty ? value : null;

List<Map<String, Object?>> _maps(Object? value) => [
  if (value is List)
    for (final entry in value)
      if (entry is Map) entry.cast<String, Object?>(),
];

DateTime? _utc(Object? seconds) => seconds is num
    ? DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000, isUtc: true)
    : null;

DateTime? lastUpdatedOf(Map<String, Object?>? payload) =>
    _utc(payload?['last_updated']);

List<StatsArtist> parseArtists(Map<String, Object?>? payload) => [
  for (final json in _maps(payload?['artists']))
    if (_string(json['artist_name']) case final name?)
      StatsArtist(
        name: name,
        mbid:
            _string(json['artist_mbid']) ??
            switch (json['artist_mbids']) {
              final List<Object?> ids when ids.isNotEmpty => _string(ids.first),
              _ => null,
            },
        listens: _int(json['listen_count']),
      ),
];

List<StatsAlbum> parseAlbums(Map<String, Object?>? payload) => [
  for (final json in _maps(payload?['release_groups']))
    if (_string(json['release_group_name']) case final name?)
      StatsAlbum(
        name: name,
        artistName: _string(json['artist_name']) ?? '',
        listens: _int(json['listen_count']),
        releaseGroupMbid: _string(json['release_group_mbid']),
        caaReleaseMbid: _string(json['caa_release_mbid']),
        caaId: _intOrNull(json['caa_id']),
      ),
];

List<StatsSong> parseSongs(Map<String, Object?>? payload) => [
  for (final json in _maps(payload?['recordings']))
    if (_string(json['track_name']) case final title?)
      StatsSong(
        title: title,
        artistName: _string(json['artist_name']) ?? '',
        albumName: _string(json['release_name']),
        listens: _int(json['listen_count']),
        recordingMbid: _string(json['recording_mbid']),
        caaReleaseMbid: _string(json['caa_release_mbid']),
        caaId: _intOrNull(json['caa_id']),
      ),
];

List<ActivitySlot> parseActivity(Map<String, Object?>? payload) => [
  for (final json in _maps(payload?['listening_activity']))
    if (_utc(json['from_ts']) case final start?)
      ActivitySlot(start: start, listens: _int(json['listen_count'])),
]..sort((a, b) => a.start.compareTo(b.start));

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

List<List<int>>? parseHourly(Map<String, Object?>? payload) {
  final days = payload?['daily_activity'];
  if (days is! Map) return null;
  final grid = [for (var d = 0; d < 7; d++) List<int>.filled(24, 0)];
  for (final (d, day) in _weekdays.indexed) {
    for (final json in _maps(days[day])) {
      final hour = _int(json['hour']);
      if (hour >= 0 && hour < 24) grid[d][hour] += _int(json['listen_count']);
    }
  }
  return grid;
}

/// The countries with the most artists, then the rest as one "Other" row.
List<CountryShare> parseCountries(
  Map<String, Object?>? payload, {
  int top = 4,
}) {
  final all = [
    for (final json in _maps(payload?['artist_map']))
      if (_string(json['country']) case final code?)
        CountryShare(
          code: code,
          artistCount: _int(json['artist_count']),
          listens: _int(json['listen_count']),
        ),
  ]..sort((a, b) => b.artistCount.compareTo(a.artistCount));
  if (all.length <= top + 1) return all;
  final rest = all.skip(top);
  return [
    ...all.take(top),
    CountryShare(
      code: '',
      artistCount: rest.fold(0, (sum, c) => sum + c.artistCount),
      listens: rest.fold(0, (sum, c) => sum + c.listens),
    ),
  ];
}

int? countryCountOf(Map<String, Object?>? payload) {
  final map = payload?['artist_map'];
  return map is List ? map.length : null;
}

// ---------------------------------------------------------------------------
// The activity chart.

/// One bar; `listens` is null for a slot still to come in this period.
typedef ChartBar = ({DateTime start, int? listens});

@immutable
class ActivityChart {
  const ActivityChart({
    required this.bars,
    required this.total,
    this.previousTotal,
    this.busiest,
  });

  final List<ChartBar> bars;

  /// Listens in the current period.
  final int total;

  /// Listens in the previous period over the same number of days (months),
  /// so a period in progress is compared fairly. Null for all time.
  final int? previousTotal;
  final ChartBar? busiest;

  int get maxListens => bars.fold(0, (m, b) => math.max(m, b.listens ?? 0));

  /// The change against the previous period, in whole percent.
  int? get changePercent {
    final previous = previousTotal;
    if (previous == null || previous == 0) return null;
    return ((total - previous) * 100 / previous).round();
  }
}

DateTime statsPeriodStart(StatsRange range, DateTime t) => switch (range) {
  StatsRange.thisWeek => DateTime.utc(t.year, t.month, t.day - (t.weekday - 1)),
  StatsRange.thisMonth => DateTime.utc(t.year, t.month),
  StatsRange.thisYear => DateTime.utc(t.year),
  StatsRange.allTime => DateTime.utc(0),
};

DateTime _nextSlot(StatsRange range, DateTime t) => switch (range) {
  StatsRange.thisWeek ||
  StatsRange.thisMonth => DateTime.utc(t.year, t.month, t.day + 1),
  StatsRange.thisYear => DateTime.utc(t.year, t.month + 1),
  StatsRange.allTime => DateTime.utc(t.year + 1),
};

int _slotsInPeriod(StatsRange range, DateTime start) => switch (range) {
  StatsRange.thisWeek => 7,
  StatsRange.thisMonth => DateTime.utc(start.year, start.month + 1, 0).day,
  StatsRange.thisYear => 12,
  StatsRange.allTime => 0,
};

ActivityChart activityChart(StatsRange range, List<ActivitySlot> slots) {
  if (slots.isEmpty) return const ActivityChart(bars: [], total: 0);

  if (range == StatsRange.allTime) {
    final first = slots.indexWhere((s) => s.listens > 0);
    final shown = first < 0 ? <ActivitySlot>[] : slots.sublist(first);
    final bars = [for (final s in shown) (start: s.start, listens: s.listens)];
    return ActivityChart(
      bars: bars,
      total: shown.fold(0, (sum, s) => sum + s.listens),
      busiest: _busiest(bars),
    );
  }

  final start = statsPeriodStart(range, slots.last.start);
  final current = [
    for (final s in slots)
      if (!s.start.isBefore(start)) s,
  ];
  final previous = [
    for (final s in slots)
      if (s.start.isBefore(start)) s,
  ];
  final bars = <ChartBar>[
    for (final s in current) (start: s.start, listens: s.listens),
  ];
  var next = bars.isEmpty ? start : _nextSlot(range, bars.last.start);
  while (bars.length < _slotsInPeriod(range, start)) {
    bars.add((start: next, listens: null));
    next = _nextSlot(range, next);
  }
  return ActivityChart(
    bars: bars,
    total: current.fold(0, (sum, s) => sum + s.listens),
    previousTotal: previous.isEmpty
        ? null
        : previous
              .take(current.length)
              .fold<int>(0, (sum, s) => sum + s.listens),
    busiest: _busiest(bars),
  );
}

ChartBar? _busiest(List<ChartBar> bars) {
  ChartBar? best;
  for (final bar in bars) {
    final listens = bar.listens ?? 0;
    if (listens > 0 && listens > (best?.listens ?? 0)) best = bar;
  }
  return best;
}

// ---------------------------------------------------------------------------
// The weekday × hour heat map.

/// [hourlyUtc] shifted into the local time zone at [offset] and summed into
/// [bucketHours]-hour columns. Rows are Monday to Sunday.
List<List<int>> localHeatmap(
  List<List<int>> hourlyUtc,
  Duration offset, {
  int bucketHours = 3,
}) {
  final shift = offset.inMinutes ~/ 60;
  final columns = 24 ~/ bucketHours;
  final grid = [for (var d = 0; d < 7; d++) List<int>.filled(columns, 0)];
  for (var d = 0; d < 7; d++) {
    for (var h = 0; h < 24; h++) {
      final local = (d * 24 + h + shift) % (7 * 24);
      grid[local ~/ 24][(local % 24) ~/ bucketHours] += hourlyUtc[d][h];
    }
  }
  return grid;
}

/// 0 for no listens, then 1–4 by quarter of the busiest cell.
int heatLevel(int value, int max) {
  if (value <= 0 || max <= 0) return 0;
  return (value * 4 / max).ceil().clamp(1, 4);
}
