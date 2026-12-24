import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// Why an album is due another listen, the strongest first.
enum ComeBackKind { yearAgo, burst, notSince, season, unfinished, goesWith }

enum Season {
  winter,
  spring,
  summer,
  autumn;

  static Season of(DateTime day, {bool southern = false}) {
    final index = day.month % 12 ~/ 3;
    return values[southern ? (index + 2) % 4 : index];
  }
}

/// An album and the true reason it is due.
@immutable
class ComeBack {
  const ComeBack({
    required this.album,
    required this.kind,
    this.count = 0,
    this.year,
    this.date,
    this.season,
    this.genre,
    this.yearsEarlier,
  });

  factory ComeBack.fromJson(Map<String, dynamic> json) => ComeBack(
    album: LibraryItem.fromJson(
      (json['album'] as Map).cast<String, dynamic>(),
    ),
    kind: ComeBackKind.values.byName(json['kind'] as String),
    count: json['count'] as int? ?? 0,
    year: json['year'] as int?,
    date: DateTime.tryParse(json['date'] as String? ?? ''),
    season: Season.values.asNameMap()[json['season']],
    genre: json['genre'] as String?,
    yearsEarlier: json['yearsEarlier'] as int?,
  );

  final LibraryItem album;
  final ComeBackKind kind;

  /// [ComeBackKind.yearAgo]: how often that day; [ComeBackKind.burst] and
  /// [ComeBackKind.notSince]: how often in all; [ComeBackKind.season]: in how
  /// many years; [ComeBackKind.unfinished]: the last song heard.
  final int count;

  /// [ComeBackKind.yearAgo]: how many years.
  final int? year;

  /// The last time it was played, or the day a year ago.
  final DateTime? date;
  final Season? season;

  /// [ComeBackKind.goesWith]: the genre in common, or with [yearsEarlier]
  /// the same artist, that many years before what plays today (negative
  /// for later).
  final String? genre;
  final int? yearsEarlier;

  Map<String, dynamic> toJson() => {
    'album': album.toJson(),
    'kind': kind.name,
    'count': count,
    'year': ?year,
    'date': ?date?.toIso8601String(),
    'season': ?season?.name,
    'genre': ?genre,
    'yearsEarlier': ?yearsEarlier,
  };
}

/// Plain rules over the play history on this phone: which albums are due
/// another listen. Every reason can be checked in the history.
class ComesBackRules {
  ComesBackRules({
    required this.albums,
    required Iterable<PlayedSong> plays,
    required this.now,
    this.southern = false,
  }) {
    for (final sitting in sittingsOf(plays, albums)) {
      final id = sitting.album?.id;
      if (id == null) continue;
      (_sittings[id] ??= []).add(sitting);
    }
  }

  /// Fewer songs than this are a single, not an album.
  static const minSongs = 4;
  static const _rest = Duration(days: 7);

  final Map<String, HistoryAlbum> albums;
  final DateTime now;

  /// Seasons of the southern half of the world.
  final bool southern;

  final Map<String, List<Sitting>> _sittings = {};

  DateTime get _today => _dayOf(now);

  static DateTime _dayOf(DateTime at) => DateTime(at.year, at.month, at.day);

  /// Whole days between two dates, whatever the clock change.
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  bool _isDue(HistoryAlbum album) =>
      album.length >= minSongs &&
      now.difference(_sittings[album.id]!.last.end) >= _rest;

  /// Every album that is due, under its strongest reason, best first. Without
  /// [goesWith], which depends on what plays today.
  List<ComeBack> due() {
    final found = <(double, ComeBack)>[];
    for (final MapEntry(key: id, value: sittings) in _sittings.entries) {
      final album = albums[id]!;
      if (!_isDue(album)) continue;
      final listens = [
        for (final sitting in sittings)
          if (sitting.isAlbumPlay) sitting,
      ];
      final reason =
          _yearAgo(album, listens) ??
          _burst(album, listens) ??
          _notSince(album, listens) ??
          _season(album, listens) ??
          _unfinished(album, sittings, listens);
      if (reason != null) found.add(reason);
    }
    found.sort((a, b) {
      final byKind = a.$2.kind.index.compareTo(b.$2.kind.index);
      if (byKind != 0) return byKind;
      final byStrength = b.$1.compareTo(a.$1);
      return byStrength != 0
          ? byStrength
          : a.$2.album.id.compareTo(b.$2.album.id);
    });
    return [for (final (_, reason) in found) reason];
  }

  (double, ComeBack)? _yearAgo(HistoryAlbum album, List<Sitting> listens) {
    (double, ComeBack)? best;
    for (final sitting in listens) {
      final day = _dayOf(sitting.start);
      final years = _today.year - day.year;
      for (final ago in [years - 1, years, years + 1]) {
        if (ago < 1) continue;
        final then = DateTime(_today.year - ago, _today.month, _today.day);
        final off = _daysBetween(then, day).abs();
        if (off > 3) continue;
        final strength = 100.0 - 10 * off - ago + sitting.rounds;
        if (best != null && best.$1 >= strength) continue;
        best = (
          strength,
          ComeBack(
            album: album.item,
            kind: ComeBackKind.yearAgo,
            year: ago,
            date: sitting.start,
            count: sitting.rounds,
          ),
        );
      }
    }
    return best;
  }

  /// At least five times in one month, most of all it was ever played, and
  /// not once since.
  (double, ComeBack)? _burst(HistoryAlbum album, List<Sitting> listens) {
    if (listens.length < 5) return null;
    final last = listens.last.start;
    if (_daysBetween(last, _today) < 60) return null;
    final inMonth = listens
        .where(
          (sitting) =>
              sitting.start.year == last.year &&
              sitting.start.month == last.month,
        )
        .length;
    if (inMonth < 5 || inMonth * 2 < listens.length) return null;
    return (
      inMonth.toDouble(),
      ComeBack(
        album: album.item,
        kind: ComeBackKind.burst,
        count: inMonth,
        date: last,
      ),
    );
  }

  (double, ComeBack)? _notSince(HistoryAlbum album, List<Sitting> listens) {
    if (listens.length < 8) return null;
    final last = listens.last.start;
    if (_daysBetween(last, _today) < 120) return null;
    return (
      listens.length.toDouble(),
      ComeBack(
        album: album.item,
        kind: ComeBackKind.notSince,
        count: listens.length,
        date: last,
      ),
    );
  }

  /// The same season in two years or more, and hardly ever outside it.
  (double, ComeBack)? _season(HistoryAlbum album, List<Sitting> listens) {
    final season = Season.of(now, southern: southern);
    final years = <int>{};
    var inSeason = 0;
    for (final sitting in listens) {
      if (Season.of(sitting.start, southern: southern) != season) continue;
      inSeason++;
      // December belongs to the winter that ends in the next year.
      years.add(sitting.start.year + (sitting.start.month == 12 ? 1 : 0));
    }
    if (years.length < 2 || inSeason * 4 < listens.length * 3) return null;
    return (
      years.length.toDouble(),
      ComeBack(
        album: album.item,
        kind: ComeBackKind.season,
        season: season,
        count: years.length,
        date: listens.last.start,
      ),
    );
  }

  /// Started from the front and stopped before the last two songs.
  (double, ComeBack)? _unfinished(
    HistoryAlbum album,
    List<Sitting> sittings,
    List<Sitting> listens,
  ) {
    var furthest = 0;
    var fromFront = false;
    for (final sitting in sittings) {
      for (final play in sitting.plays) {
        final position = album.positionOf(play.song.id);
        if (position > furthest) furthest = position;
        if (position == 1) fromFront = true;
      }
    }
    if (!fromFront || furthest < 2 || furthest > album.length - 2) return null;
    final last = sittings.last.end;
    final days = _daysBetween(last, _today);
    if (days < 14) return null;
    return (
      -days.toDouble(),
      ComeBack(
        album: album.item,
        kind: ComeBackKind.unfinished,
        count: furthest,
        date: last,
      ),
    );
  }

  /// Albums by today's artists, or close in genre, not played for 60 days.
  List<ComeBack> goesWith(Iterable<LibraryItem> today) {
    final artists = <String, int?>{};
    final style = <String, double>{};
    final playing = <String>{};
    for (final song in today) {
      final album = albumOfSong(song);
      if (album.id.isNotEmpty) playing.add(album.id);
      final artist = nameKey(
        firstCredit(album.albumArtist ?? album.artistLabel),
      );
      if (artist.isNotEmpty) {
        artists.putIfAbsent(artist, () => album.productionYear);
      }
      for (final MapEntry(:key, :value) in genreTokens(song.genres).entries) {
        style[key] = (style[key] ?? 0) + value;
      }
    }
    if (playing.isEmpty) return const [];
    final found = <(double, ComeBack)>[];
    for (final MapEntry(key: id, value: sittings) in _sittings.entries) {
      final album = albums[id]!;
      if (playing.contains(id) || !_isDue(album)) continue;
      if (!sittings.any((sitting) => sitting.isAlbumPlay)) continue;
      if (_daysBetween(sittings.last.end, _today) < 60) continue;
      if (artists.containsKey(album.artistKey)) {
        final year = album.year;
        final other = artists[album.artistKey];
        found.add((
          2 + sittings.length / 1000,
          ComeBack(
            album: album.item,
            kind: ComeBackKind.goesWith,
            yearsEarlier: year == null || other == null ? 0 : other - year,
            date: sittings.last.end,
          ),
        ));
        continue;
      }
      final genres = [for (final song in album.songs) ...song.genres];
      final close = tokenCosine(style, genreTokens(genres));
      if (close < 0.8 || genres.isEmpty) continue;
      found.add((
        close,
        ComeBack(
          album: album.item,
          kind: ComeBackKind.goesWith,
          genre: _mostCommon(genres),
          date: sittings.last.end,
        ),
      ));
    }
    found.sort((a, b) {
      final byStrength = b.$1.compareTo(a.$1);
      return byStrength != 0
          ? byStrength
          : a.$2.album.id.compareTo(b.$2.album.id);
    });
    return [for (final (_, reason) in found.take(6)) reason];
  }

  static String _mostCommon(List<String> names) {
    final counts = <String, int>{};
    for (final name in names) {
      counts[name] = (counts[name] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }
}

/// [found] in the order they are shown: each album once, taking turns between
/// the reasons, with at most two of a kind in a row. Fewer when only one kind
/// is left; the row is never filled up.
List<ComeBack> arrangeComeBacks(List<ComeBack> found, {int limit = 12}) {
  final waiting = <ComeBackKind, List<ComeBack>>{};
  final seen = <String>{};
  for (final reason in found) {
    if (seen.add(reason.album.id)) (waiting[reason.kind] ??= []).add(reason);
  }
  final shown = <ComeBack>[];
  while (shown.length < limit) {
    var added = false;
    for (final kind in ComeBackKind.values) {
      final next = waiting[kind];
      if (next == null || next.isEmpty || shown.length >= limit) continue;
      final run = shown.reversed.takeWhile((r) => r.kind == kind).length;
      if (run >= 2) continue;
      shown.add(next.removeAt(0));
      added = true;
    }
    if (!added) break;
  }
  return shown;
}
