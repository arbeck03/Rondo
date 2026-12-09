import 'dart:math' as math;

import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';

/// A play of a library song.
typedef PlayRecord = ({String songId, DateTime at});

/// A skip of a library song.
typedef SkipRecord = ({String songId, DateTime at});

/// Plays from this phone and from ListenBrainz together. ListenBrainz also
/// holds this phone's plays (Rondo scrobbles them), so a local play with a
/// ListenBrainz play of the same song within [window] is the same play.
List<PlayRecord> mergePlays(
  List<PlayRecord> local,
  List<PlayRecord> listenBrainz, {
  Duration window = const Duration(minutes: 5),
}) {
  final remote = <String, List<DateTime>>{};
  for (final play in listenBrainz) {
    (remote[play.songId] ??= []).add(play.at);
  }
  final merged = [...listenBrainz];
  for (final play in local) {
    final times = remote[play.songId];
    final duplicate =
        times != null &&
        times.any((at) => at.difference(play.at).abs() <= window);
    if (!duplicate) merged.add(play);
  }
  merged.sort((a, b) => a.at.compareTo(b.at));
  return merged;
}

/// What the user likes, from plays (recent ones count more), liked songs
/// and skips. Skips only make a song come up less often: they never lower
/// the taste for its artist or genre.
class TasteProfile {
  TasteProfile._({
    required this.songWeights,
    required this.artistWeights,
    required this.familyWeights,
    required this.decadeWeights,
    required this.playCounts,
    required this.lastPlayed,
    required this.skipWeights,
    required this.totalPlays,
    required this.starred,
  }) : _maxSong = _max(songWeights.values),
       _maxArtist = _max(artistWeights.values),
       _maxFamily = _max(familyWeights.values),
       _maxDecade = _max(decadeWeights.values);

  factory TasteProfile.build({
    required LibraryIndex library,
    required List<PlayRecord> plays,
    List<SkipRecord> skips = const [],
    Set<String> starred = const {},
    DateTime? now,
    Duration playHalfLife = const Duration(days: 60),
    Duration skipHalfLife = const Duration(days: 30),
  }) {
    final at = (now ?? DateTime.now()).toUtc();
    double decay(DateTime when, Duration halfLife) {
      final age = at.difference(when).inMinutes / halfLife.inMinutes;
      return math.pow(0.5, math.max(0, age)).toDouble();
    }

    final songWeights = <String, double>{};
    final playCounts = <String, int>{};
    final lastPlayed = <String, DateTime>{};
    final familyWeights = <GenreFamily, double>{};
    final decadeWeights = <int, double>{};
    var total = 0;
    for (final play in plays) {
      final song = library.byId[play.songId];
      if (song == null) continue;
      total++;
      final weight = decay(play.at, playHalfLife);
      songWeights[song.id] = (songWeights[song.id] ?? 0) + weight;
      playCounts[song.id] = (playCounts[song.id] ?? 0) + 1;
      final last = lastPlayed[song.id];
      if (last == null || play.at.isAfter(last)) lastPlayed[song.id] = play.at;
      if (library.familyFor(song) case final family?
          when family != GenreFamily.other) {
        familyWeights[family] = (familyWeights[family] ?? 0) + weight;
      }
      if (decadeOf(song) case final decade?) {
        decadeWeights[decade] = (decadeWeights[decade] ?? 0) + weight;
      }
    }
    for (final id in starred) {
      if (library.byId.containsKey(id)) {
        songWeights[id] = (songWeights[id] ?? 0) + 2;
      }
    }

    // One song on repeat should not crown its artist: each song adds the
    // log of its weight.
    final artistWeights = <String, double>{};
    for (final MapEntry(key: id, value: weight) in songWeights.entries) {
      final song = library.byId[id]!;
      for (final artist in library.artistKeys(song)) {
        artistWeights[artist] =
            (artistWeights[artist] ?? 0) + math.log(1 + weight);
      }
    }

    final skipWeights = <String, double>{};
    for (final skip in skips) {
      skipWeights[skip.songId] =
          (skipWeights[skip.songId] ?? 0) + decay(skip.at, skipHalfLife);
    }

    return TasteProfile._(
      songWeights: songWeights,
      artistWeights: artistWeights,
      familyWeights: familyWeights,
      decadeWeights: decadeWeights,
      playCounts: playCounts,
      lastPlayed: lastPlayed,
      skipWeights: skipWeights,
      totalPlays: total,
      starred: {
        for (final id in starred)
          if (library.byId.containsKey(id)) id,
      },
    );
  }

  final Map<String, double> songWeights;
  final Map<String, double> artistWeights;
  final Map<GenreFamily, double> familyWeights;
  final Map<int, double> decadeWeights;
  final Map<String, int> playCounts;
  final Map<String, DateTime> lastPlayed;

  /// Recent skips per song, fading with a 30-day half-life.
  final Map<String, double> skipWeights;
  final Set<String> starred;

  /// Plays of library songs in the history.
  final int totalPlays;

  final double _maxSong;
  final double _maxArtist;
  final double _maxFamily;
  final double _maxDecade;

  static double _max(Iterable<double> values) => values.fold(0, math.max);

  static double _norm(double? value, double max) =>
      value == null || max <= 0 ? 0 : (value / max).clamp(0, 1);

  /// 0–1, relative to the most played song.
  double song(String id) => _norm(songWeights[id], _maxSong);

  double artist(String key) => _norm(artistWeights[key], _maxArtist);

  double family(GenreFamily? family) =>
      family == null ? 0 : _norm(familyWeights[family], _maxFamily);

  double decade(int? decade) =>
      decade == null ? 0 : _norm(decadeWeights[decade], _maxDecade);

  /// Artists by weight, most liked first.
  List<String> topArtists([int count = 20]) {
    final entries = artistWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [for (final entry in entries.take(count)) entry.key];
  }

  List<GenreFamily> topFamilies() {
    final entries = familyWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [for (final entry in entries) entry.key];
  }
}
