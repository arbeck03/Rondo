import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// A candidate song with its score; new songs fill the "new" share.
typedef ScoredSong = ({LibraryItem song, double score, bool isNew});

typedef _Traits = ({List<String> artists, GenreFamily? family, int? decade});

/// One generated playlist.
@immutable
class MixPlan {
  const MixPlan({
    required this.slug,
    required this.name,
    required this.songs,
    this.description,
  });

  /// Stable within a day: `daily-1`, `discover`, `rediscover`,
  /// `listenbrainz`.
  final String slug;
  final String name;
  final String? description;
  final List<LibraryItem> songs;
}

/// Scores library songs for the user and builds Infinite Play top-ups and
/// the daily playlists. Pure: everything it needs is passed in.
class Recommender {
  Recommender({
    required this.library,
    required this.profile,
    ListeningGraph? graph,
    this.similarArtists = const SimilarArtists(),
    math.Random? random,
    DateTime Function()? clock,
  }) : graph = graph ?? ListeningGraph.empty,
       _random = random ?? math.Random(),
       _clock = clock ?? DateTime.now;

  /// Below this many plays the daily playlists stay genre mixes.
  static const minPlaysForMixes = 50;

  /// Share of new or long-unplayed songs in Infinite Play and Daily Mixes.
  static const newShare = 0.3;

  final LibraryIndex library;
  final TasteProfile profile;
  final ListeningGraph graph;
  final SimilarArtists similarArtists;
  final math.Random _random;
  final DateTime Function() _clock;

  bool get hasEnoughHistory => profile.totalPlays >= minPlaysForMixes;

  /// Artist keys, family and decade per song id, worked out once: name
  /// normalisation is the costly part of scoring a whole library.
  final Map<String, _Traits> _traits = {};

  _Traits _of(LibraryItem song) => _traits[song.id] ??= (
    artists: library.artistKeys(song),
    family: library.familyFor(song),
    decade: decadeOf(song),
  );

  String? _mainArtist(LibraryItem song) => _of(song).artists.firstOrNull;

  // -------------------------------------------------------------------------
  // Scores.

  /// 0.1–1: how much the user likes this song, its artist, its genre family
  /// and its decade. Unknown songs by unknown artists get 0.1.
  double taste(LibraryItem song) {
    final traits = _of(song);
    final artist = traits.artists.fold<double>(
      0,
      (best, key) => math.max(best, profile.artist(key)),
    );
    return 0.1 +
        0.35 * profile.song(song.id) +
        0.3 * artist +
        0.17 * profile.family(traits.family) +
        0.08 * profile.decade(traits.decade);
  }

  DateTime? lastPlayedOf(LibraryItem song) {
    final local = profile.lastPlayed[song.id];
    final server = song.userData.lastPlayed?.toUtc();
    if (local == null) return server;
    if (server == null) return local;
    return local.isAfter(server) ? local : server;
  }

  /// 0–1: low right after a play, back to full over three days; recent
  /// skips lower it further. A skip only makes the song itself rarer.
  double frequency(
    LibraryItem song, {
    Duration cooldown = const Duration(hours: 4),
  }) {
    var factor = 1.0;
    if (lastPlayedOf(song) case final last?) {
      final since = _clock().toUtc().difference(last);
      if (since < cooldown) return 0.02;
      factor = 0.35 + 0.65 * math.min(1, since.inMinutes / (72 * 60));
    }
    final skips = profile.skipWeights[song.id] ?? 0;
    return factor / (1 + 1.2 * skips);
  }

  /// Never played (here, on ListenBrainz or on the server), or not for half
  /// a year.
  bool isNew(LibraryItem song) {
    if (profile.starred.contains(song.id)) return false;
    final last = lastPlayedOf(song);
    if (last == null) {
      return (profile.playCounts[song.id] ?? 0) == 0 &&
          song.userData.playCount == 0;
    }
    return _clock().toUtc().difference(last) > const Duration(days: 180);
  }

  /// 0–1: how well [b] follows [a].
  double similarity(LibraryItem a, LibraryItem b) {
    if (a.id == b.id) return 0;
    var score = 0.0;
    final aTraits = _of(a);
    final bTraits = _of(b);
    final aArtists = aTraits.artists;
    final bArtists = bTraits.artists;
    if (aArtists.any(bArtists.contains)) score += 0.55;
    score += 0.6 * graph.songLink(a.id, b.id);
    final aMain = aArtists.firstOrNull;
    final bMain = bArtists.firstOrNull;
    if (aMain != null && bMain != null && aMain != bMain) {
      score += 0.35 * graph.artistLink(aMain, bMain);
      score += 0.45 * similarArtists.of(aMain, bMain);
    }
    final aFamily = aTraits.family;
    if (aFamily != null &&
        aFamily != GenreFamily.other &&
        aFamily == bTraits.family) {
      score += 0.22;
    }
    final aDecade = aTraits.decade;
    final bDecade = bTraits.decade;
    if (aDecade != null && bDecade != null) {
      final gap = (aDecade - bDecade).abs();
      if (gap == 0) {
        score += 0.08;
      } else if (gap == 10) {
        score += 0.04;
      }
    }
    return math.min(1, score);
  }

  // -------------------------------------------------------------------------
  // Infinite Play.

  /// Up to [count] songs to follow [seeds] (the songs just played, newest
  /// first), chosen from [pool]. [serverSimilar] are ids the server called
  /// similar to the newest seed; they get a bonus.
  List<LibraryItem> continueFrom({
    required List<LibraryItem> seeds,
    required Iterable<LibraryItem> pool,
    Set<String> exclude = const {},
    Set<String> serverSimilar = const {},
    int count = 20,
  }) {
    if (seeds.isEmpty) return const [];
    const seedWeights = [1.0, 0.75, 0.55, 0.4, 0.3];
    final weighted = [
      for (final (i, seed) in seeds.take(seedWeights.length).indexed)
        (seed: seed, weight: seedWeights[i]),
    ];
    final skip = {...exclude, for (final seed in seeds) seed.id};
    final scored = <ScoredSong>[];
    final seen = <String>{};
    for (final song in pool) {
      if (song.kind != ItemKind.song || song.isRadioStream) continue;
      if (skip.contains(song.id) || !seen.add(song.id)) continue;
      var fit = 0.0;
      for (final (:seed, :weight) in weighted) {
        fit = math.max(fit, weight * similarity(seed, song));
      }
      if (serverSimilar.contains(song.id)) fit += 0.35;
      final score =
          math.pow(0.05 + fit, 1.5).toDouble() * taste(song) * frequency(song);
      if (score <= 0) continue;
      scored.add((song: song, score: score, isNew: isNew(song)));
    }
    return pickDiverse(
      scored,
      count: count,
      newShare: newShare,
      maxPerArtist: math.max(2, (count * 0.25).floor()),
      maxRun: 2,
      lead: [for (final seed in seeds.reversed) ?_mainArtist(seed)],
    );
  }

  // -------------------------------------------------------------------------
  // Daily playlists.

  /// Daily Mix 1…[mixes] by taste group, then Discover and Rediscover.
  /// Empty while the history is too short.
  List<MixPlan> dailyMixes({
    int mixes = 3,
    int mixSize = 25,
    int discoverSize = 20,
    int rediscoverSize = 20,
  }) {
    if (!hasEnoughHistory) return const [];
    final plans = <MixPlan>[];
    final used = <String>{};

    for (final (i, family) in tasteGroups(mixes).indexed) {
      final scored = <ScoredSong>[
        for (final song in library.songs)
          if (_of(song).family == family)
            (
              song: song,
              score:
                  taste(song) *
                  frequency(song, cooldown: const Duration(hours: 12)),
              isNew: profile.song(song.id) < 0.05,
            ),
      ];
      final songs = pickDiverse(
        scored,
        count: mixSize,
        newShare: 0.4,
        maxPerArtist: math.max(2, (mixSize * 0.2).floor()),
        maxRun: 1,
        exclude: used,
      );
      if (songs.length < 8) continue;
      used.addAll(songs.map((song) => song.id));
      plans.add(
        MixPlan(
          slug: 'daily-${plans.length + 1}',
          name: 'Daily Mix ${plans.length + 1}',
          description: describeArtists(songs),
          songs: songs,
        ),
      );
      if (i >= mixes) break;
    }

    final discover = pickDiverse(
      [
        for (final song in library.songs)
          if (isNew(song) && lastPlayedOf(song) == null)
            (song: song, score: taste(song) * frequency(song), isNew: true),
      ],
      count: discoverSize,
      newShare: 1,
      maxPerArtist: 2,
      maxRun: 1,
    );
    if (discover.length >= 8) {
      plans.add(
        MixPlan(
          slug: 'discover',
          name: 'Discover',
          description: 'Songs in your library you have never played',
          songs: discover,
        ),
      );
    }

    final now = _clock().toUtc();
    final faded = <ScoredSong>[];
    for (final MapEntry(key: id, value: plays) in profile.playCounts.entries) {
      final song = library.byId[id];
      final last = song == null ? null : lastPlayedOf(song);
      if (song == null || last == null || plays < 2) continue;
      if (now.difference(last) <= const Duration(days: 90)) continue;
      faded.add((
        song: song,
        score: math.log(1 + plays) * taste(song) * frequency(song),
        isNew: false,
      ));
    }
    final rediscover = pickDiverse(
      faded,
      count: rediscoverSize,
      newShare: 0,
      maxPerArtist: 3,
      maxRun: 1,
    );
    if (rediscover.length >= 8) {
      plans.add(
        MixPlan(
          slug: 'rediscover',
          name: 'Rediscover',
          description: 'Songs you loved a while ago',
          songs: rediscover,
        ),
      );
    }
    return plans;
  }

  /// The genre families the user listens to most, each at least an eighth
  /// as much as the top one.
  List<GenreFamily> tasteGroups(int count) {
    final families = profile.topFamilies();
    if (families.isEmpty) return const [];
    final top = profile.familyWeights[families.first]!;
    return [
      for (final family in families)
        if (profile.familyWeights[family]! >= top / 8) family,
    ].take(count).toList();
  }

  /// "A, B, C and more" by the artists with most songs in [songs].
  String describeArtists(List<LibraryItem> songs, {int shown = 3}) {
    final counts = <String, int>{};
    final names = <String, String>{};
    for (final song in songs) {
      final key = _mainArtist(song);
      if (key == null) continue;
      counts[key] = (counts[key] ?? 0) + 1;
      names.putIfAbsent(
        key,
        () => library.artistNames[key] ?? song.artistLabel,
      );
    }
    final ranked =
        (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .map((entry) => names[entry.key]!)
            .toList();
    if (ranked.length <= shown) return ranked.join(', ');
    return '${ranked.take(shown).join(', ')} and more';
  }

  // -------------------------------------------------------------------------
  // Picking.

  /// Up to [count] songs from [scored], drawn at random weighted by score²
  /// among the best, so two runs differ: [newShare] of them from new
  /// songs where there are any, at most [maxPerArtist] per artist, never more
  /// than [maxRun] in a row by one artist (counting [lead], the artists just
  /// before, oldest first).
  List<LibraryItem> pickDiverse(
    List<ScoredSong> scored, {
    required int count,
    required double newShare,
    required int maxPerArtist,
    required int maxRun,
    List<String> lead = const [],
    Set<String> exclude = const {},
  }) {
    final ranked = [
      for (final entry in scored)
        if (entry.score > 0 && !exclude.contains(entry.song.id)) entry,
    ]..sort((a, b) => b.score.compareTo(a.score));
    final shortlist = ranked.take(math.max(count * 12, 200));
    final fresh = [
      for (final entry in shortlist)
        if (entry.isNew) entry,
    ];
    final known = [
      for (final entry in shortlist)
        if (!entry.isNew) entry,
    ];

    final result = <LibraryItem>[];
    final recent = [...lead];
    final perArtist = <String, int>{};
    var newCount = 0;

    bool allowed(ScoredSong entry, {required bool strict}) {
      final artist = _mainArtist(entry.song);
      if (artist == null) return true;
      if ((perArtist[artist] ?? 0) >= maxPerArtist && strict) return false;
      if (recent.length >= maxRun &&
          recent.reversed.take(maxRun).every((a) => a == artist)) {
        return false;
      }
      return true;
    }

    ScoredSong? draw(List<ScoredSong> bucket, {required bool strict}) {
      final eligible = [
        for (final entry in bucket)
          if (allowed(entry, strict: strict)) entry,
      ].take(40).toList();
      if (eligible.isEmpty) return null;
      final weights = [for (final e in eligible) e.score * e.score];
      final total = weights.fold<double>(0, (a, b) => a + b);
      var target = _random.nextDouble() * total;
      for (final (i, entry) in eligible.indexed) {
        target -= weights[i];
        if (target <= 0) return entry;
      }
      return eligible.last;
    }

    while (result.length < count && (fresh.isNotEmpty || known.isNotEmpty)) {
      final wantNew = newCount < ((result.length + 1) * newShare).round();
      final first = wantNew ? fresh : known;
      final second = wantNew ? known : fresh;
      // The per-artist cap gives way only when neither bucket has another
      // artist left; the share of new songs gives way before it.
      ScoredSong? picked;
      List<ScoredSong>? bucket;
      for (final (candidates, strict) in [
        (first, true),
        (second, true),
        (first, false),
        (second, false),
      ]) {
        picked = draw(candidates, strict: strict);
        if (picked != null) {
          bucket = candidates;
          break;
        }
      }
      if (picked == null || bucket == null) break;
      bucket.remove(picked);
      result.add(picked.song);
      if (picked.isNew) newCount++;
      final artist = _mainArtist(picked.song);
      if (artist != null) {
        perArtist[artist] = (perArtist[artist] ?? 0) + 1;
        recent.add(artist);
      } else {
        recent.add('');
      }
    }
    return result;
  }
}
