import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/session_feedback.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// A candidate song with its score; new songs fill the "new" share.
typedef ScoredSong = ({LibraryItem song, double score, bool isNew});

/// What ties two songs together, each part 0–1.
typedef SongLink = ({
  double sameArtist,
  double together,
  double similarArtist,
  double style,
});

typedef _Traits = ({
  List<String> artists,
  GenreFamily? family,
  int? decade,
  String? key,
});

/// How songs are scored. [v1] is the scoring of Rondo 1.1–1.2, kept to
/// measure [v2] against (see `replay.dart`).
enum ScoringModel { v1, v2 }

/// The parts of [Recommender.similarity] under [ScoringModel.v2], each
/// 0–1, and their weights. Starting points, to be tuned with the replay
/// test.
@immutable
class SimilarityWeights {
  const SimilarityWeights({
    this.sameArtist = 0.25,
    this.colistening = 0.25,
    this.similarArtist = 0.15,
    this.server = 0.15,
    this.style = 0.25,
    this.era = 0.05,
  });

  /// Shares an artist.
  final double sameArtist;

  /// Played close together by the user (songs, else artists).
  final double colistening;

  /// ListenBrainz calls the artists similar.
  final double similarArtist;

  /// The media server (Last.fm) calls the song similar to a seed.
  final double server;

  /// Genre words in common, or at least the genre family.
  final double style;

  /// Released in the same or the next decade.
  final double era;

  double get _songPairs =>
      sameArtist + colistening + similarArtist + style + era;
}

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
    this.model = ScoringModel.v2,
    this.weights = const SimilarityWeights(),
    this.plays = const [],
    this.skips = const [],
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
  final ScoringModel model;
  final SimilarityWeights weights;

  /// What [profile] was built from, for lists that need the hour of a play.
  final List<PlayRecord> plays;
  final List<SkipRecord> skips;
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
    key: library.keyOf(song),
  );

  String? keyOf(LibraryItem song) => _of(song).key;

  /// The song's main artist key and genre family name, for session steering.
  SessionSteer steerFrom(SessionFeedback feedback) => SessionSteer.from(
    feedback,
    artistOf: _mainArtist,
    familyOf: (song) => _of(song).family?.name,
  );

  String? _mainArtist(LibraryItem song) => _of(song).artists.firstOrNull;

  String? mainArtistOf(LibraryItem song) => _mainArtist(song);

  // -------------------------------------------------------------------------
  // Scores.

  /// 0.1–1: how much the user likes this song, its artist, its genre family
  /// and its decade. Unknown songs by unknown artists get 0.1.
  double taste(LibraryItem song) {
    if (model == ScoringModel.v2) return _tasteV2(song);
    final traits = _of(song);
    final artist = traits.artists.fold<double>(
      0,
      (best, key) => math.max(best, profile.artist(key)),
    );
    return 0.1 +
        0.35 * profile.songByKey(traits.key) +
        0.3 * artist +
        0.17 * profile.family(traits.family) +
        0.08 * profile.decade(traits.decade);
  }

  final Map<String, double> _artistAffinity = {};

  /// 0–1: the artist's own weight (flattened, so a well-liked artist who
  /// is not the very top one still counts), else a share of the most liked
  /// artist ListenBrainz calls similar.
  double artistAffinity(String key) => _artistAffinity[key] ??= () {
    final own = math.sqrt(profile.artist(key));
    if (similarArtists.isEmpty) return own;
    var similar = 0.0;
    for (final top in _topArtists) {
      similar = math.max(
        similar,
        similarArtists.of(key, top) * math.sqrt(profile.artist(top)),
      );
    }
    return math.max(own, 0.6 * similar);
  }();

  late final List<String> _topArtists = profile.topArtists(25);

  /// The genre words of what the user plays, weighted like their plays.
  late final Map<String, double> _userStyle = () {
    final style = <String, double>{};
    for (final MapEntry(:key, value: weight) in profile.keyWeights.entries) {
      final song = library.songOfKey(key);
      if (song == null) continue;
      for (final MapEntry(key: token, :value)
          in library.styleOf(song).entries) {
        style[token] = (style[token] ?? 0) + weight * value;
      }
    }
    return style;
  }();

  /// The parts [taste] adds up, for naming the one that weighed most.
  ({double song, double artist, double style}) tasteParts(LibraryItem song) {
    final traits = _of(song);
    var artist = 0.0;
    for (final (i, key) in traits.artists.indexed) {
      artist = math.max(artist, artistAffinity(key) * (i == 0 ? 1 : 0.7));
    }
    return (
      song: 0.3 * math.sqrt(profile.songByKey(traits.key)),
      artist: 0.3 * artist,
      style:
          0.15 * profile.family(traits.family) +
          0.08 * tokenCosine(_userStyle, library.styleOf(song)),
    );
  }

  /// The liked artist whose likeness carries [key], when that says more than
  /// the user's own plays of [key].
  String? likenessOf(String key) {
    final own = math.sqrt(profile.artist(key));
    var best = own;
    String? closest;
    for (final top in _topArtists) {
      if (top == key) continue;
      final similar =
          0.6 * similarArtists.of(key, top) * math.sqrt(profile.artist(top));
      if (similar > best) {
        best = similar;
        closest = top;
      }
    }
    return closest;
  }

  double _tasteV2(LibraryItem song) {
    final traits = _of(song);
    var artist = 0.0;
    for (final (i, key) in traits.artists.indexed) {
      artist = math.max(artist, artistAffinity(key) * (i == 0 ? 1 : 0.7));
    }
    return 0.12 +
        0.3 * math.sqrt(profile.songByKey(traits.key)) +
        0.3 * artist +
        0.15 * profile.family(traits.family) +
        0.05 * profile.decade(traits.decade) +
        0.08 * tokenCosine(_userStyle, library.styleOf(song));
  }

  /// 0.5–1: lower for an artist heard a lot over the last day or two, so
  /// a favourite does not fill every list.
  double rotation(LibraryItem song) {
    if (model == ScoringModel.v1) return 1;
    final artist = _mainArtist(song);
    if (artist == null) return 1;
    final recent = profile.recentArtistPlays[artist] ?? 0;
    return math.max(0.5, 1 / (1 + 0.06 * recent));
  }

  DateTime? lastPlayedOf(LibraryItem song) {
    final key = _of(song).key;
    final local = key == null
        ? profile.lastPlayed[song.id]
        : profile.keyLastPlayed[key];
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
    final key = _of(song).key;
    final skips =
        (key == null ? null : profile.keySkipWeights[key]) ??
        profile.skipWeights[song.id] ??
        0;
    return factor / (1 + 1.2 * skips);
  }

  /// Never played (here, on ListenBrainz or on the server), or not for half
  /// a year.
  bool isNew(LibraryItem song) {
    final key = _of(song).key;
    if (profile.starred.contains(song.id) ||
        (key != null && profile.starredKeys.contains(key))) {
      return false;
    }
    final last = lastPlayedOf(song);
    if (last == null) {
      final plays = key == null
          ? profile.playCounts[song.id]
          : profile.keyPlayCounts[key];
      return (plays ?? 0) == 0 && song.userData.playCount == 0;
    }
    return _clock().toUtc().difference(last) > const Duration(days: 180);
  }

  /// 0–1: how well [b] follows [a].
  double similarity(LibraryItem a, LibraryItem b) {
    if (a.id == b.id) return 0;
    final aTraits = _of(a);
    final bTraits = _of(b);
    if (aTraits.key != null && aTraits.key == bTraits.key) return 0;
    if (model == ScoringModel.v2) return _similarityV2(a, b, aTraits, bTraits);
    var score = 0.0;
    final aArtists = aTraits.artists;
    final bArtists = bTraits.artists;
    if (aArtists.any(bArtists.contains)) score += 0.55;
    final aKey = aTraits.key;
    final bKey = bTraits.key;
    if (aKey != null && bKey != null) score += 0.6 * graph.songLink(aKey, bKey);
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

  double _similarityV2(
    LibraryItem a,
    LibraryItem b,
    _Traits aTraits,
    _Traits bTraits,
  ) {
    final w = weights;
    final link = _linkOf(a, b, aTraits, bTraits);
    var era = 0.0;
    final aDecade = aTraits.decade;
    final bDecade = bTraits.decade;
    if (aDecade != null && bDecade != null) {
      final gap = (aDecade - bDecade).abs();
      era = gap == 0 ? 1 : (gap == 10 ? 0.5 : 0);
    }
    return (w.sameArtist * link.sameArtist +
            w.colistening * link.together +
            w.similarArtist * link.similarArtist +
            w.style * link.style +
            w.era * era) /
        w._songPairs;
  }

  /// What ties [a] and [b] together, each part 0–1; null for the same song.
  SongLink? linkOf(LibraryItem a, LibraryItem b) {
    if (a.id == b.id) return null;
    final aTraits = _of(a);
    final bTraits = _of(b);
    if (aTraits.key != null && aTraits.key == bTraits.key) return null;
    return _linkOf(a, b, aTraits, bTraits);
  }

  SongLink _linkOf(
    LibraryItem a,
    LibraryItem b,
    _Traits aTraits,
    _Traits bTraits,
  ) {
    final aArtists = aTraits.artists;
    final bArtists = bTraits.artists;
    final sameArtist = aArtists.any(bArtists.contains) ? 1.0 : 0.0;

    var together = 0.0;
    if (aTraits.key case final aKey?) {
      if (bTraits.key case final bKey?) {
        together = graph.songLink(aKey, bKey);
      }
    }
    var similarArtist = 0.0;
    final aMain = aArtists.firstOrNull;
    final bMain = bArtists.firstOrNull;
    if (aMain != null && bMain != null && aMain != bMain) {
      together = math.max(together, 0.6 * graph.artistLink(aMain, bMain));
      similarArtist = similarArtists.of(aMain, bMain);
    }

    var style = tokenCosine(library.styleOf(a), library.styleOf(b));
    final aFamily = aTraits.family;
    if (aFamily != null &&
        aFamily != GenreFamily.other &&
        aFamily == bTraits.family) {
      style = math.max(style, 0.6);
    }

    return (
      sameArtist: sameArtist,
      together: together,
      similarArtist: similarArtist,
      style: style,
    );
  }

  // -------------------------------------------------------------------------
  // Infinite Play.

  /// Every song of [pool] that could follow [seeds], best first: the
  /// ranking [continueFrom] draws from. One entry per track key.
  List<ScoredSong> rank({
    required List<LibraryItem> seeds,
    required Iterable<LibraryItem> pool,
    Set<String> exclude = const {},
    Set<String> excludeKeys = const {},
    Set<String> serverSimilar = const {},
    SessionSteer steer = SessionSteer.none,
  }) {
    if (seeds.isEmpty) return const [];
    const seedWeights = [1.0, 0.75, 0.55, 0.4, 0.3];
    final weighted = [
      for (final (i, seed) in seeds.take(seedWeights.length).indexed)
        (seed: seed, weight: seedWeights[i]),
    ];
    final skip = {...exclude, for (final seed in seeds) seed.id};
    final skipKeys = {
      ...excludeKeys,
      for (final seed in seeds) ?_of(seed).key,
    };
    final scored = <ScoredSong>[];
    final seen = <String>{};
    final v2 = model == ScoringModel.v2;
    final serverShare = weights.server;
    for (final song in pool) {
      if (song.kind != ItemKind.song || song.isRadioStream) continue;
      if (skip.contains(song.id) || !seen.add(song.id)) continue;
      final key = _of(song).key;
      if (key != null && (skipKeys.contains(key) || !seen.add('k:$key'))) {
        continue;
      }
      var fit = 0.0;
      for (final (:seed, :weight) in weighted) {
        fit = math.max(fit, weight * similarity(seed, song));
      }
      final double score;
      if (v2) {
        if (serverSimilar.contains(song.id)) {
          fit = (1 - serverShare) * fit + serverShare;
        } else {
          fit = (1 - serverShare) * fit;
        }
        final traits = _of(song);
        score =
            math.pow(0.05 + fit, 1.5).toDouble() *
            taste(song) *
            frequency(song) *
            rotation(song) *
            steer.of(
              artist: traits.artists.firstOrNull,
              family: traits.family?.name,
            );
      } else {
        if (serverSimilar.contains(song.id)) fit += 0.35;
        score =
            math.pow(0.05 + fit, 1.5).toDouble() *
            taste(song) *
            frequency(song);
      }
      if (score <= 0) continue;
      scored.add((song: song, score: score, isNew: isNew(song)));
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored;
  }

  /// Up to [count] songs to follow [seeds] (the songs just played, newest
  /// first), chosen from [pool]. [serverSimilar] are ids the server called
  /// similar to the newest seeds; they get a bonus. [excludeKeys] are
  /// track keys already queued, so no second copy of a song is added.
  List<LibraryItem> continueFrom({
    required List<LibraryItem> seeds,
    required Iterable<LibraryItem> pool,
    Set<String> exclude = const {},
    Set<String> excludeKeys = const {},
    Set<String> serverSimilar = const {},
    SessionSteer steer = SessionSteer.none,
    int count = 20,
  }) {
    if (seeds.isEmpty) return const [];
    final scored = rank(
      seeds: seeds,
      pool: pool,
      exclude: exclude,
      excludeKeys: excludeKeys,
      serverSimilar: serverSimilar,
      steer: steer,
    );
    return pickNext(scored, seeds: seeds, count: count);
  }

  /// Up to [count] of [ranked] (from [rank]) under Infinite Play's
  /// diversity rules.
  List<LibraryItem> pickNext(
    List<ScoredSong> ranked, {
    required List<LibraryItem> seeds,
    int count = 20,
  }) => pickDiverse(
    ranked,
    count: count,
    newShare: newShare,
    maxPerArtist: math.max(2, (count * 0.25).floor()),
    maxRun: 2,
    lead: [for (final seed in seeds.reversed) ?_mainArtist(seed)],
  );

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
              isNew: profile.songByKey(_of(song).key) < 0.05,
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
    for (final MapEntry(:key, value: plays) in profile.keyPlayCounts.entries) {
      final song = library.songOfKey(key);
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
