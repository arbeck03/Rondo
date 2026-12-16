import 'dart:math' as math;

import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';

/// A play of a song, by its [trackKey]: library songs and songs from
/// elsewhere (Octo, other ListenBrainz clients) alike.
typedef PlayRecord = ({String key, DateTime at});

/// A skip of a song, by its [trackKey].
typedef SkipRecord = ({String key, DateTime at});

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
    (remote[play.key] ??= []).add(play.at);
  }
  final merged = [...listenBrainz];
  for (final play in local) {
    final times = remote[play.key];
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
///
/// Everything is counted per [trackKey]; the maps by library song id
/// ([songWeights], [playCounts], [lastPlayed], [skipWeights], [starred])
/// are read from those, so every copy of a song shares its history.
class TasteProfile {
  TasteProfile._({
    required this.keyWeights,
    required this.keyPlayCounts,
    required this.keyLastPlayed,
    required this.keySkipWeights,
    required this.starredKeys,
    required this.songWeights,
    required this.artistWeights,
    required this.familyWeights,
    required this.decadeWeights,
    required this.playCounts,
    required this.lastPlayed,
    required this.skipWeights,
    required this.totalPlays,
    required this.outsidePlays,
    required this.starred,
    required this.recentArtistPlays,
  }) : _maxSong = _max(keyWeights.values),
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

    final keyWeights = <String, double>{};
    final keyPlayCounts = <String, int>{};
    final keyLastPlayed = <String, DateTime>{};
    final familyWeights = <GenreFamily, double>{};
    final decadeWeights = <int, double>{};
    final recentArtistPlays = <String, double>{};
    var total = 0;
    var outside = 0;
    for (final play in plays) {
      if (play.at.isAfter(at)) continue;
      final key = play.key;
      final song = library.songOfKey(key);
      if (song == null) {
        outside++;
      } else {
        total++;
      }
      final weight = decay(play.at, playHalfLife);
      keyWeights[key] = (keyWeights[key] ?? 0) + weight;
      keyPlayCounts[key] = (keyPlayCounts[key] ?? 0) + 1;
      final last = keyLastPlayed[key];
      if (last == null || play.at.isAfter(last)) keyLastPlayed[key] = play.at;
      final family = song == null
          ? library.familyOfArtist(artistOfKey(key))
          : library.familyFor(song);
      if (family != null && family != GenreFamily.other) {
        familyWeights[family] = (familyWeights[family] ?? 0) + weight;
      }
      if (song != null) {
        if (decadeOf(song) case final decade?) {
          decadeWeights[decade] = (decadeWeights[decade] ?? 0) + weight;
        }
      }
      // Heavy rotation over the last few days, per main artist.
      final recent = decay(play.at, const Duration(hours: 36));
      if (recent > 0.1) {
        final artist = library.artistKeysOfKey(key).firstOrNull;
        if (artist != null) {
          recentArtistPlays[artist] = (recentArtistPlays[artist] ?? 0) + recent;
        }
      }
    }
    final starredKeys = <String>{};
    for (final id in starred) {
      final song = library.byId[id];
      final key = song == null ? null : library.keyOf(song);
      if (key == null || !starredKeys.add(key)) continue;
      keyWeights[key] = (keyWeights[key] ?? 0) + 2;
    }

    // One song on repeat should not crown its artist: each song adds the
    // log of its weight.
    final artistWeights = <String, double>{};
    for (final MapEntry(:key, value: weight) in keyWeights.entries) {
      for (final artist in library.artistKeysOfKey(key)) {
        artistWeights[artist] =
            (artistWeights[artist] ?? 0) + math.log(1 + weight);
      }
    }

    final keySkipWeights = <String, double>{};
    for (final skip in skips) {
      keySkipWeights[skip.key] =
          (keySkipWeights[skip.key] ?? 0) + decay(skip.at, skipHalfLife);
    }

    Map<String, T> byId<T>(Map<String, T> perKey) => {
      for (final MapEntry(:key, :value) in perKey.entries)
        for (final id in library.idsOfKey(key)) id: value,
    };

    return TasteProfile._(
      keyWeights: keyWeights,
      keyPlayCounts: keyPlayCounts,
      keyLastPlayed: keyLastPlayed,
      keySkipWeights: keySkipWeights,
      starredKeys: starredKeys,
      songWeights: byId(keyWeights),
      artistWeights: artistWeights,
      familyWeights: familyWeights,
      decadeWeights: decadeWeights,
      playCounts: byId(keyPlayCounts),
      lastPlayed: byId(keyLastPlayed),
      skipWeights: byId(keySkipWeights),
      totalPlays: total,
      outsidePlays: outside,
      starred: {
        for (final key in starredKeys) ...library.idsOfKey(key),
      },
      recentArtistPlays: recentArtistPlays,
    );
  }

  /// Per [trackKey], library songs and others.
  final Map<String, double> keyWeights;
  final Map<String, int> keyPlayCounts;
  final Map<String, DateTime> keyLastPlayed;
  final Map<String, double> keySkipWeights;
  final Set<String> starredKeys;

  /// Per library song id.
  final Map<String, double> songWeights;
  final Map<String, double> artistWeights;
  final Map<GenreFamily, double> familyWeights;
  final Map<int, double> decadeWeights;
  final Map<String, int> playCounts;
  final Map<String, DateTime> lastPlayed;

  /// Recent skips per song, fading with a 30-day half-life.
  final Map<String, double> skipWeights;
  final Set<String> starred;

  /// Plays per main artist key, fading with a 36-hour half-life: how much
  /// of an artist the user has heard lately.
  final Map<String, double> recentArtistPlays;

  /// Plays of library songs in the history.
  final int totalPlays;

  /// Plays of songs the library does not have (streamed from Octo, or
  /// heard elsewhere and scrobbled to ListenBrainz).
  final int outsidePlays;

  final double _maxSong;
  final double _maxArtist;
  final double _maxFamily;
  final double _maxDecade;

  static double _max(Iterable<double> values) => values.fold(0, math.max);

  static double _norm(double? value, double max) =>
      value == null || max <= 0 ? 0 : (value / max).clamp(0, 1);

  /// 0–1, relative to the most played song.
  double song(String id) => _norm(songWeights[id], _maxSong);

  /// 0–1 for a [trackKey], relative to the most played song.
  double songByKey(String? key) =>
      key == null ? 0 : _norm(keyWeights[key], _maxSong);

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
