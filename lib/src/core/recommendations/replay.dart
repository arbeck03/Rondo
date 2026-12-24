import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// How well a recommender guessed what the user played next.
@immutable
class ReplayScore {
  const ReplayScore({
    required this.sessions,
    required this.transitions,
    required this.outsideTargets,
    required this.hits,
    required this.sampledHits,
    required this.artistHits,
    required this.hits50,
    required this.reciprocalRanks,
  });

  /// Listening sessions replayed.
  final int sessions;

  /// Song-to-song steps scored: the next song was in the library, was not
  /// the same song again and had not been played earlier in the session.
  final int transitions;

  /// Steps skipped because the next song is not in the library.
  final int outsideTargets;

  final int hits;
  final int sampledHits;
  final int artistHits;
  final int hits50;
  final double reciprocalRanks;

  double _share(num value) => transitions == 0 ? 0 : value / transitions;

  /// The song played next was among the [Replay.count] best ranked.
  double get hitRate => _share(hits);

  /// The song played next was in what Infinite Play would really have
  /// added (ranking, then the diversity rules and the random draw).
  double get sampledHitRate => _share(sampledHits);

  /// The artist played next was among the artists of the best ranked.
  double get artistHitRate => _share(artistHits);

  /// The song played next was among the 50 best ranked.
  double get recall50 => _share(hits50);

  /// Mean reciprocal rank (0 beyond the first 200).
  double get mrr => _share(reciprocalRanks);

  @override
  String toString() =>
      'sessions $sessions, steps $transitions '
      '(+$outsideTargets outside the library): '
      'hit@20 ${_pct(hitRate)}, Infinite Play ${_pct(sampledHitRate)}, '
      'artist@20 ${_pct(artistHitRate)}, hit@50 ${_pct(recall50)}, '
      'MRR ${mrr.toStringAsFixed(3)}';

  static String _pct(double value) => '${(value * 100).toStringAsFixed(1)} %';
}

/// Replays listening history: for each listening session that started after
/// [holdoutStart], a recommender is built from the plays before it, and at
/// every step of the session it is asked what should follow the songs just
/// played. The song the user really played next is looked up in its answer.
///
/// [build] makes the recommender for a history as it stood at a time.
class Replay {
  Replay({
    required this.library,
    required this.plays,
    required this.build,
    required this.holdoutStart,
    this.count = 20,
    this.sessionGap = const Duration(minutes: 30),
    this.maxTransitions = 1500,
    this.rank,
  });

  final LibraryIndex library;
  final List<PlayRecord> plays;
  final Recommender Function(List<PlayRecord> history, DateTime now) build;
  final DateTime holdoutStart;
  final int count;
  final Duration sessionGap;
  final int maxTransitions;

  /// Ranks for another scoring than the recommender's own (Drift's).
  final List<ScoredSong> Function(
    Recommender recommender,
    List<LibraryItem> seeds,
    Set<String> excludeKeys,
  )?
  rank;

  /// The plays split into sessions, oldest first.
  static List<List<PlayRecord>> sessionsOf(
    List<PlayRecord> plays, {
    Duration gap = const Duration(minutes: 30),
  }) {
    final sorted = [...plays]..sort((a, b) => a.at.compareTo(b.at));
    final sessions = <List<PlayRecord>>[];
    for (final play in sorted) {
      final current = sessions.lastOrNull;
      if (current != null && play.at.difference(current.last.at) <= gap) {
        current.add(play);
      } else {
        sessions.add([play]);
      }
    }
    return sessions;
  }

  ReplayScore run() {
    final sorted = [...plays]..sort((a, b) => a.at.compareTo(b.at));
    final sessions = [
      for (final session in sessionsOf(sorted, gap: sessionGap))
        if (!session.first.at.isBefore(holdoutStart) && session.length > 1)
          session,
    ];
    var sessionCount = 0;
    var transitions = 0;
    var outside = 0;
    var hits = 0;
    var sampled = 0;
    var artistHits = 0;
    var hits50 = 0;
    var reciprocal = 0.0;

    for (final session in sessions) {
      if (transitions >= maxTransitions) break;
      final start = session.first.at;
      final history = [
        for (final play in sorted)
          if (play.at.isBefore(start)) play,
      ];
      final recommender = build(history, start);
      sessionCount++;
      for (var i = 1; i < session.length; i++) {
        if (transitions >= maxTransitions) break;
        final target = session[i].key;
        final earlier = {for (final play in session.take(i)) play.key};
        if (earlier.contains(target)) continue;
        if (library.songOfKey(target) == null) {
          outside++;
          continue;
        }
        final seeds = [
          for (final play in session.take(i).toList().reversed.take(5))
            library.itemForKey(play.key),
        ];
        final ranked =
            rank?.call(recommender, seeds, earlier) ??
            recommender.rank(
              seeds: seeds,
              pool: library.songs,
              excludeKeys: earlier,
            );
        transitions++;
        final position = ranked.indexWhere(
          (entry) => recommender.keyOf(entry.song) == target,
        );
        if (position >= 0 && position < count) hits++;
        if (position >= 0 && position < 50) hits50++;
        if (position >= 0 && position < 200) reciprocal += 1 / (position + 1);

        final targetArtist = library.artistKeysOfKey(target).firstOrNull;
        if (targetArtist != null &&
            ranked
                .take(count)
                .any(
                  (entry) => library.mainArtistKey(entry.song) == targetArtist,
                )) {
          artistHits++;
        }

        final picked = recommender.pickNext(
          ranked,
          seeds: seeds,
          count: count,
        );
        if (picked.any((song) => recommender.keyOf(song) == target)) {
          sampled++;
        }
      }
    }
    return ReplayScore(
      sessions: sessionCount,
      transitions: transitions,
      outsideTargets: outside,
      hits: hits,
      sampledHits: sampled,
      artistHits: artistHits,
      hits50: hits50,
      reciprocalRanks: reciprocal,
    );
  }
}
