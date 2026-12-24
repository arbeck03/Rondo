import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/drift/sound_data.dart';
import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/session_feedback.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// The part of the day a song is played in.
enum DayPart {
  morning,
  afternoon,
  evening,
  night;

  static DayPart of(DateTime at) => switch (at.hour) {
    >= 5 && < 12 => morning,
    >= 12 && < 18 => afternoon,
    >= 18 && < 23 => evening,
    _ => night,
  };
}

/// Where Drift starts.
enum DriftStart {
  everything,
  song,
  calm,
  loud,
  forgotten,
  neverPlayed,
  artist;

  /// Can only be told apart with the sound of the songs.
  bool get needsSound => this == calm || this == loud;
}

/// Where the ring stands on the Tune pad: both 0–1, the middle is as usual.
@immutable
class DriftTune {
  const DriftTune({this.loud = 0.5, this.fresh = 0.5, this.savedOnly = false});

  factory DriftTune.fromJson(Map<String, dynamic> json) => DriftTune(
    loud: (json['loud'] as num? ?? 0.5).toDouble().clamp(0, 1),
    fresh: (json['fresh'] as num? ?? 0.5).toDouble().clamp(0, 1),
    savedOnly: json['saved'] == true,
  );

  /// 0 calm, 1 loud.
  final double loud;

  /// 0 known, 1 new.
  final double fresh;

  /// Only what is on this phone.
  final bool savedOnly;

  bool get isUsual => loud == 0.5 && fresh == 0.5 && !savedOnly;

  /// The share of new songs: 5% at one end, 80% at the other and, as
  /// everywhere in Rondo, 30% in the middle.
  double get newShare => fresh <= 0.5
      ? 0.05 + (Recommender.newShare - 0.05) * fresh * 2
      : Recommender.newShare + (0.8 - Recommender.newShare) * (fresh * 2 - 1);

  DriftTune copyWith({double? loud, double? fresh, bool? savedOnly}) =>
      DriftTune(
        loud: loud ?? this.loud,
        fresh: fresh ?? this.fresh,
        savedOnly: savedOnly ?? this.savedOnly,
      );

  Map<String, dynamic> toJson() => {
    'loud': loud,
    'fresh': fresh,
    'saved': savedOnly,
  };

  @override
  bool operator ==(Object other) =>
      other is DriftTune &&
      other.loud == loud &&
      other.fresh == fresh &&
      other.savedOnly == savedOnly;

  @override
  int get hashCode => Object.hash(loud, fresh, savedOnly);
}

/// The weights of the parts of a song's fit; a song whose sound isn't known
/// is measured by the other four, scaled up to 1.
@immutable
class DriftWeights {
  const DriftWeights({
    this.sound = 0.35,
    this.together = 0.25,
    this.similarArtist = 0.2,
    this.sameArtist = 0.1,
    this.genre = 0.1,
  });

  final double sound;
  final double together;
  final double similarArtist;
  final double sameArtist;
  final double genre;

  double get withoutSound => together + similarArtist + sameArtist + genre;
  double get all => sound + withoutSound;
}

enum DriftReasonKind {
  /// Sounds like the song [DriftReason.name].
  sound,

  /// Played close to [DriftReason.name] before; [DriftReason.other] is null.
  together,

  /// The artist [DriftReason.name] is often played along with
  /// [DriftReason.other].
  artistTogether,

  /// The artist [DriftReason.name] is similar to [DriftReason.other].
  similarArtist,

  /// By the artist of the song [DriftReason.name].
  sameArtist,

  /// Of the same genre ([DriftReason.other]) as the song [DriftReason.name].
  genre,

  loved,

  /// Played [DriftReason.count] times.
  played,

  /// [DriftReason.count] skips of [DriftReason.name] in
  /// [DriftReason.total] plays.
  rarelySkipped,

  /// The artist [DriftReason.name], played [DriftReason.count] times.
  artistPlayed,

  /// Sounds like much of what the user likes.
  soundTaste,

  /// Last played at [DriftReason.at].
  notHeardSince,
  neverPlayed,

  /// Among the calmest, or the loudest, songs of the library.
  calm,
  loud,

  /// The user started here.
  startSong,
}

/// Why a song was chosen, with its facts. Only things that are so.
@immutable
class DriftReason {
  const DriftReason(
    this.kind, {
    this.name,
    this.other,
    this.count = 0,
    this.total = 0,
    this.at,
  });

  static DriftReason? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = DriftReasonKind.values.asNameMap()[json['kind']];
    if (kind == null) return null;
    return DriftReason(
      kind,
      name: json['name'] as String?,
      other: json['other'] as String?,
      count: json['count'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
      at: DateTime.tryParse(json['at'] as String? ?? ''),
    );
  }

  final DriftReasonKind kind;
  final String? name;
  final String? other;
  final int count;
  final int total;
  final DateTime? at;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'name': ?name,
    'other': ?other,
    if (count != 0) 'count': count,
    if (total != 0) 'total': total,
    'at': ?at?.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is DriftReason &&
      other.kind == kind &&
      other.name == name &&
      other.other == this.other &&
      other.count == count &&
      other.total == total &&
      other.at == at;

  @override
  int get hashCode => Object.hash(kind, name, other, count, total, at);

  @override
  String toString() =>
      'DriftReason(${kind.name}, $name, $other, $count, $total, $at)';
}

/// A song Drift chose and why, the strongest reason first.
typedef DriftPick = ({LibraryItem song, List<DriftReason> why});

/// What the user asked of Drift for a while.
@immutable
class DriftWishes {
  const DriftWishes({
    this.moreLike = const [],
    this.lessArtists = const {},
    this.never = const {},
  });

  /// Songs to stay close to for the rest of the session.
  final List<LibraryItem> moreLike;

  /// Artists by name key to hear less of today.
  final Set<String> lessArtists;

  /// Track keys never to play in Drift.
  final Set<String> never;
}

/// The songs so far: the newest first, with how much each counts.
class _Seeds {
  _Seeds(Iterable<LibraryItem> songs, SoundData? sound)
    : songs = [
        for (final (i, song) in songs.take(_weights.length).indexed)
          (song: song, weight: _weights[i]),
      ] {
    vector = sound?.mean({
      for (final (:song, :weight) in this.songs) song.id: weight,
    });
  }

  static const _weights = [1.0, 0.75, 0.55, 0.4, 0.3];

  final List<({LibraryItem song, double weight})> songs;
  late final Float32List? vector;
}

typedef _Fit = ({
  double value,

  /// The parts that make up [value], each with the song it comes from.
  List<({DriftReasonKind kind, double share, LibraryItem? seed})> parts,
});

/// Chooses what Drift plays, on the phone: how well a song fits those just
/// played, how much the user likes it, the mood asked for, how long ago it
/// was heard, and what was skipped in this session.
class DriftEngine {
  DriftEngine({
    required this.recommender,
    this.sound,
    this.weights = const DriftWeights(),
    math.Random? random,
    DateTime Function()? clock,
  }) : _random = random ?? math.Random(),
       _clock = clock ?? DateTime.now;

  /// Not heard for this long counts as forgotten.
  static const forgottenAfter = Duration(days: 90);

  /// How much the closeness to the middles of the user's taste adds.
  static const _centreWeight = 0.15;

  /// Milliseconds of work before the screen gets its turn.
  static const _slice = 6;
  static const _artistCap = 2;
  static const _artistReach = 8;

  final Recommender recommender;
  final SoundData? sound;
  final DriftWeights weights;
  final math.Random _random;
  final DateTime Function() _clock;

  bool get hasSound => !(sound?.isEmpty ?? true);

  /// The middles of what the user likes, from the vectors on this phone.
  late final List<Float32List> _centres =
      sound?.centres(recommender.profile.songWeights) ?? const [];

  // -------------------------------------------------------------------------
  // Scores.

  _Fit _fitOf(LibraryItem song, _Seeds seeds) {
    var together = 0.0;
    var similar = 0.0;
    var same = 0.0;
    var genre = 0.0;
    LibraryItem? togetherSeed;
    LibraryItem? similarSeed;
    LibraryItem? sameSeed;
    LibraryItem? genreSeed;
    for (final (song: seed, :weight) in seeds.songs) {
      final link = recommender.linkOf(seed, song);
      if (link == null) continue;
      if (weight * link.together > together) {
        together = weight * link.together;
        togetherSeed = seed;
      }
      if (weight * link.similarArtist > similar) {
        similar = weight * link.similarArtist;
        similarSeed = seed;
      }
      if (weight * link.sameArtist > same) {
        same = weight * link.sameArtist;
        sameSeed = seed;
      }
      if (weight * link.style > genre) {
        genre = weight * link.style;
        genreSeed = seed;
      }
    }
    final vector = seeds.vector;
    final likeness = vector == null ? null : sound?.likeness(song.id, vector);
    final total = likeness == null ? weights.withoutSound : weights.all;
    final parts = [
      if (likeness != null)
        (
          kind: DriftReasonKind.sound,
          share: weights.sound * likeness / total,
          seed: null,
        ),
      (
        kind: DriftReasonKind.together,
        share: weights.together * together / total,
        seed: togetherSeed,
      ),
      (
        kind: DriftReasonKind.similarArtist,
        share: weights.similarArtist * similar / total,
        seed: similarSeed,
      ),
      (
        kind: DriftReasonKind.sameArtist,
        share: weights.sameArtist * same / total,
        seed: sameSeed,
      ),
      (
        kind: DriftReasonKind.genre,
        share: weights.genre * genre / total,
        seed: genreSeed,
      ),
    ];
    return (
      value: parts.fold(0, (sum, part) => sum + part.share),
      parts: parts,
    );
  }

  /// 0–1: how close [song] sounds to the middles of the user's taste.
  double _centreLikeness(LibraryItem song) {
    var best = 0.0;
    for (final centre in _centres) {
      best = math.max(best, sound?.likeness(song.id, centre) ?? 0);
    }
    return best;
  }

  final Map<String, double> _tastes = {};

  double _taste(LibraryItem song) => _tastes[song.id] ??=
      recommender.taste(song) + _centreWeight * _centreLikeness(song);

  /// 1 in the middle of the pad; the further from it, the less a song far
  /// from the asked loudness counts. A song whose sound isn't known stands
  /// in the middle.
  double mood(LibraryItem song, double loud) {
    if (!hasSound || loud == 0.5) return 1;
    final distance = ((sound!.loudnessOf(song.id) ?? 0.5) - loud).abs();
    final strength = (loud - 0.5).abs() * 2;
    return math.pow(math.max(0.02, 1 - distance), 5 * strength).toDouble();
  }

  /// Every song of [pool] that could follow [seeds] (newest first), the best
  /// first; one entry per track key.
  List<ScoredSong> rank({
    required List<LibraryItem> seeds,
    required Iterable<LibraryItem> pool,
    Set<String> exclude = const {},
    Set<String> excludeKeys = const {},
    SessionSteer steer = SessionSteer.none,
    DriftTune tune = const DriftTune(),
    DriftWishes wishes = const DriftWishes(),
  }) {
    final ranking = _Ranking(
      this,
      seeds: seeds,
      exclude: exclude,
      excludeKeys: excludeKeys,
      steer: steer,
      tune: tune,
      wishes: wishes,
    );
    pool.forEach(ranking.add);
    return ranking.sorted;
  }

  // -------------------------------------------------------------------------
  // Starting.

  /// Whether [song] may come up in a mix that starts at [start].
  bool belongs(LibraryItem song, DriftStart start) => switch (start) {
    DriftStart.forgotten => switch (recommender.lastPlayedOf(song)) {
      final last? => _clock().toUtc().difference(last) > forgottenAfter,
      null => false,
    },
    DriftStart.neverPlayed => neverPlayed(song),
    _ => true,
  };

  bool neverPlayed(LibraryItem song) {
    final key = recommender.keyOf(song);
    final plays = key == null
        ? recommender.profile.playCounts[song.id]
        : recommender.profile.keyPlayCounts[key];
    return recommender.lastPlayedOf(song) == null &&
        (plays ?? 0) == 0 &&
        song.userData.playCount == 0;
  }

  /// Up to three liked songs that suit this time of day and sound different
  /// from each other; without any, the best of [pool].
  List<LibraryItem> usualStart(
    Iterable<LibraryItem> pool, {
    DriftTune tune = const DriftTune(),
    DriftWishes wishes = const DriftWishes(),
  }) {
    final part = DayPart.of(_clock());
    final all = <String, int>{};
    final here = <String, int>{};
    var inPart = 0;
    for (final play in recommender.plays) {
      all[play.key] = (all[play.key] ?? 0) + 1;
      if (DayPart.of(play.at.toLocal()) != part) continue;
      here[play.key] = (here[play.key] ?? 0) + 1;
      inPart++;
    }
    final usual = math.max(
      0.05,
      inPart / math.max(1, recommender.plays.length),
    );
    final scored = _score(pool, wishes, (song) {
      final key = recommender.keyOf(song);
      final liked =
          recommender.profile.starred.contains(song.id) ||
          recommender.profile.songByKey(key) > 0;
      final plays = all[key] ?? 0;
      // How much more often than music in general at this time; 1 is as often.
      final suits = ((here[key] ?? 0) + 3 * usual) / (plays + 3) / usual;
      return _taste(song) *
          math.sqrt(math.max(0.2, suits)) *
          mood(song, tune.loud) *
          recommender.frequency(song) *
          (liked ? 1 : 0.05);
    });
    final chosen = <LibraryItem>[];
    for (final song in _draw(scored, 12)) {
      if (chosen.length == 3) break;
      if (chosen.every((other) => !_alike(other, song))) chosen.add(song);
    }
    return chosen;
  }

  /// The best to start a mix of [pool] with: forgotten, never played, or
  /// what an artist has the user likes most.
  List<LibraryItem> bestOf(
    Iterable<LibraryItem> pool, {
    int count = 3,
    DriftTune tune = const DriftTune(),
    DriftWishes wishes = const DriftWishes(),
  }) => _draw(
    _score(
      pool,
      wishes,
      (song) =>
          _taste(song) * mood(song, tune.loud) * recommender.frequency(song),
    ),
    count,
  );

  /// One song to stand for each mix, with a different album for each where it
  /// can; a mix without any song has none.
  Map<DriftStart, LibraryItem> faces() {
    final library = recommender.library;
    final byWeight = recommender.profile.keyWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final liked = [
      for (final entry in byWeight) ?library.songOfKey(entry.key),
    ];
    final others = library.songs.toList()..shuffle(_random);
    final albums = <String>{};
    final found = <DriftStart, LibraryItem>{};
    for (final start in DriftStart.values) {
      if (start == DriftStart.song || start == DriftStart.artist) continue;
      if (start.needsSound && !hasSound) continue;
      final from = switch (start) {
        DriftStart.calm || DriftStart.loud =>
          (liked.length < 20 ? [...liked, ...others] : liked)
              .where((song) => sound!.contains(song.id))
              .take(300)
              .toList()
            ..sort((a, b) {
              final order = sound!
                  .loudnessOf(a.id)!
                  .compareTo(sound!.loudnessOf(b.id)!);
              return start == DriftStart.calm ? order : -order;
            }),
        DriftStart.neverPlayed => others,
        DriftStart.forgotten => liked,
        _ => [...liked, ...others],
      };
      LibraryItem? first;
      for (final song in from) {
        if (!belongs(song, start)) continue;
        first ??= song;
        if (!albums.add(song.albumId ?? song.id)) continue;
        found[start] = song;
        break;
      }
      if (first != null) found.putIfAbsent(start, () => first!);
    }
    return found;
  }

  /// The user's songs by the artist with this [key], the best liked first.
  List<LibraryItem> songsByArtist(
    String key, {
    required Iterable<LibraryItem> pool,
  }) => [
    for (final song in pool)
      if (recommender.library.artistKeys(song).contains(key)) song,
  ];

  bool _alike(LibraryItem a, LibraryItem b) {
    final link = recommender.linkOf(a, b);
    if (link == null || link.sameArtist > 0) return true;
    final likeness = sound?.likenessOfSongs(a.id, b.id);
    return likeness == null ? link.style > 0.8 : likeness > 0.7;
  }

  List<ScoredSong> _score(
    Iterable<LibraryItem> pool,
    DriftWishes wishes,
    double Function(LibraryItem song) scoreOf,
  ) {
    final seen = <String>{};
    return [
      for (final song in pool)
        if (song.kind == ItemKind.song && !song.isRadioStream)
          if (recommender.keyOf(song) ?? song.id case final key
              when !wishes.never.contains(key) && seen.add(key))
            (song: song, score: scoreOf(song), isNew: false),
    ]..sort((a, b) => b.score.compareTo(a.score));
  }

  /// [count] of the best forty, by chance weighted by score.
  List<LibraryItem> _draw(List<ScoredSong> scored, int count) {
    final left = scored.take(40).toList();
    final result = <LibraryItem>[];
    while (result.length < count && left.isNotEmpty) {
      final total = left.fold<double>(0, (a, e) => a + e.score * e.score);
      var target = _random.nextDouble() * total;
      var index = left.length - 1;
      for (final (i, entry) in left.indexed) {
        target -= entry.score * entry.score;
        if (target <= 0) {
          index = i;
          break;
        }
      }
      result.add(left.removeAt(index).song);
    }
    return result;
  }

  // -------------------------------------------------------------------------
  // Going on.

  /// Up to [count] songs to follow [seeds] (newest first): a weighted draw
  /// from the best, with the share of new songs [tune] asks for and at most
  /// [_artistCap] songs by one artist among any [_artistReach]. [before] are
  /// the songs before them in the queue, newest first.
  ///
  /// Works through [pool] in small parts, so a large library does not hold
  /// up the screen.
  Future<List<DriftPick>> next({
    required List<LibraryItem> seeds,
    required Iterable<LibraryItem> pool,
    required int count,
    List<LibraryItem>? before,
    Set<String> exclude = const {},
    Set<String> excludeKeys = const {},
    SessionSteer steer = SessionSteer.none,
    DriftTune tune = const DriftTune(),
    DriftWishes wishes = const DriftWishes(),
  }) async {
    final from = [...wishes.moreLike.reversed.take(2), ...seeds];
    if (from.isEmpty || count <= 0) return const [];
    final ranking = _Ranking(
      this,
      seeds: from,
      exclude: exclude,
      excludeKeys: excludeKeys,
      steer: steer,
      tune: tune,
      wishes: wishes,
    );
    final watch = Stopwatch()..start();
    for (final song in pool) {
      ranking.add(song);
      if (watch.elapsedMilliseconds < _slice) continue;
      await Future<void>.delayed(Duration.zero);
      watch.reset();
    }
    final ranked = ranking.sorted;
    final songs = _pick(
      ranked,
      count: count,
      newShare: tune.newShare,
      before: before ?? seeds,
    );
    return [
      for (final song in songs)
        (song: song, why: reasonsFor(song, seeds: from, tune: tune)),
    ];
  }

  List<LibraryItem> _pick(
    List<ScoredSong> ranked, {
    required int count,
    required double newShare,
    required List<LibraryItem> before,
  }) {
    final shortlist = ranked.take(400);
    final fresh = [...shortlist.where((entry) => entry.isNew)];
    final known = [...shortlist.where((entry) => !entry.isNew)];
    final artists = [
      for (final song in before.take(_artistReach - 1).toList().reversed)
        recommender.mainArtistOf(song),
    ];

    bool allowed(ScoredSong entry, {required bool strict}) {
      final artist = recommender.mainArtistOf(entry.song);
      if (artist == null) return true;
      final near = artists.reversed.take(strict ? _artistReach - 1 : 2);
      return near.where((other) => other == artist).length < _artistCap;
    }

    final result = <LibraryItem>[];
    while (result.length < count) {
      final wantNew = _random.nextDouble() < newShare;
      final first = wantNew ? fresh : known;
      final second = wantNew ? known : fresh;
      LibraryItem? picked;
      // The share of new songs gives way before the limit per artist does;
      // three in a row by one artist never happens.
      for (final (bucket, strict) in [
        (first, true),
        (second, true),
        (first, false),
        (second, false),
      ]) {
        picked = _draw([
          for (final entry in bucket)
            if (allowed(entry, strict: strict)) entry,
        ], 1).firstOrNull;
        if (picked != null) break;
      }
      if (picked == null) break;
      final id = picked.id;
      fresh.removeWhere((entry) => entry.song.id == id);
      known.removeWhere((entry) => entry.song.id == id);
      artists.add(recommender.mainArtistOf(picked));
      result.add(picked);
    }
    return result;
  }

  // -------------------------------------------------------------------------
  // Reasons.

  /// Songs whose artist was skipped at most this often are "rarely skipped".
  static const _rareSkips = 0.1;
  static const _enoughPlays = 10;

  late final ({Map<String, int> plays, Map<String, int> skips}) _artistCounts =
      () {
        final since = _clock().toUtc().subtract(const Duration(days: 180));
        Map<String, int> count(Iterable<({String key, DateTime at})> records) {
          final counts = <String, int>{};
          for (final record in records) {
            if (record.at.isBefore(since)) continue;
            final artist = recommender.library
                .artistKeysOfKey(record.key)
                .firstOrNull;
            if (artist != null) counts[artist] = (counts[artist] ?? 0) + 1;
          }
          return counts;
        }

        return (
          plays: count(recommender.plays),
          skips: count(recommender.skips),
        );
      }();

  /// Why [song] follows [seeds]: up to [count] of the parts that added most
  /// to its score. A part's weight here is how much the score moves with it,
  /// so the parts of the fit and of the taste can be compared.
  List<DriftReason> reasonsFor(
    LibraryItem song, {
    required List<LibraryItem> seeds,
    DriftTune tune = const DriftTune(),
    int count = 3,
  }) {
    final found = <({double weight, DriftReason reason})>[];
    void add(double weight, DriftReason? reason) {
      if (reason != null && weight >= 0.12) {
        found.add((weight: weight, reason: reason));
      }
    }

    final library = recommender.library;
    final key = recommender.keyOf(song);
    final artistKey = recommender.mainArtistOf(song);
    final artist = artistKey == null ? null : library.artistNames[artistKey];

    final fit = _fitOf(song, _Seeds(seeds, sound));
    for (final part in fit.parts) {
      add(
        1.5 * part.share / (0.05 + fit.value),
        _fitReason(part.kind, song, part.seed, seeds, artist),
      );
    }

    final profile = recommender.profile;
    final parts = recommender.tasteParts(song);
    final taste = _taste(song);
    final plays = key == null ? 0 : profile.keyPlayCounts[key] ?? 0;
    final starred =
        song.userData.isFavorite || profile.starred.contains(song.id);
    add(
      parts.song / taste,
      starred
          ? const DriftReason(DriftReasonKind.loved)
          : plays >= 3
          ? DriftReason(DriftReasonKind.played, count: plays)
          : null,
    );
    if (artist != null) {
      final artistPlays = _artistCounts.plays[artistKey] ?? 0;
      final skips = _artistCounts.skips[artistKey] ?? 0;
      add(
        parts.artist / taste,
        artistPlays < _enoughPlays
            ? null
            : recommender.skips.isNotEmpty && skips / artistPlays <= _rareSkips
            ? DriftReason(
                DriftReasonKind.rarelySkipped,
                name: artist,
                count: skips,
                total: artistPlays,
              )
            : DriftReason(
                DriftReasonKind.artistPlayed,
                name: artist,
                count: artistPlays,
              ),
      );
    }
    final centre = _centreLikeness(song);
    add(
      centre < 0.6 ? 0 : _centreWeight * centre / taste,
      const DriftReason(DriftReasonKind.soundTaste),
    );

    if (neverPlayed(song)) {
      add(0.5, const DriftReason(DriftReasonKind.neverPlayed));
    } else if (recommender.lastPlayedOf(song) case final last?
        when _clock().toUtc().difference(last) > const Duration(days: 60)) {
      add(0.5, DriftReason(DriftReasonKind.notHeardSince, at: last.toLocal()));
    }

    final loudness = sound?.loudnessOf(song.id);
    if (loudness != null) {
      if (tune.loud < 0.38 && loudness < 0.35) {
        add(1.2 - 2 * tune.loud, const DriftReason(DriftReasonKind.calm));
      } else if (tune.loud > 0.62 && loudness > 0.65) {
        add(2 * tune.loud - 0.8, const DriftReason(DriftReasonKind.loud));
      }
    }

    found.sort((a, b) => b.weight.compareTo(a.weight));
    return [for (final entry in found.take(count)) entry.reason];
  }

  DriftReason? _fitReason(
    DriftReasonKind kind,
    LibraryItem song,
    LibraryItem? seed,
    List<LibraryItem> seeds,
    String? artist,
  ) {
    switch (kind) {
      case DriftReasonKind.sound:
        // The song among those just played it sounds most like, if it does.
        LibraryItem? closest;
        var best = 0.6;
        for (final other in seeds.take(5)) {
          final likeness = sound?.likenessOfSongs(other.id, song.id) ?? 0;
          if (likeness > best) {
            best = likeness;
            closest = other;
          }
        }
        return closest == null
            ? null
            : DriftReason(kind, name: closest.name, other: closest.artistLabel);
      case DriftReasonKind.together:
        if (seed == null) return null;
        final a = recommender.keyOf(seed);
        final b = recommender.keyOf(song);
        if (a != null && b != null && recommender.graph.songLink(a, b) >= 0.4) {
          return DriftReason(kind, name: seed.name, other: seed.artistLabel);
        }
        final to = recommender.mainArtistOf(seed);
        final from = recommender.mainArtistOf(song);
        if (to == null ||
            from == null ||
            to == from ||
            recommender.graph.artistLink(to, from) < 0.4) {
          return null;
        }
        final other = recommender.library.artistNames[to];
        return artist == null || other == null
            ? null
            : DriftReason(
                DriftReasonKind.artistTogether,
                name: artist,
                other: other,
              );
      case DriftReasonKind.similarArtist:
        final to = seed == null ? null : recommender.mainArtistOf(seed);
        final other = to == null ? null : recommender.library.artistNames[to];
        return artist == null || other == null
            ? null
            : DriftReason(kind, name: artist, other: other);
      case DriftReasonKind.sameArtist:
        return seed == null ? null : DriftReason(kind, name: seed.name);
      case DriftReasonKind.genre:
        if (seed == null) return null;
        final shared = _sharedGenre(seed, song);
        return shared == null
            ? null
            : DriftReason(kind, name: seed.name, other: shared);
      case _:
        return null;
    }
  }

  /// A genre both songs are tagged with, as the song writes it.
  String? _sharedGenre(LibraryItem a, LibraryItem b) {
    final known = {for (final genre in a.genres) nameKey(genre)};
    for (final genre in b.genres) {
      if (known.contains(nameKey(genre)) &&
          recommender.library.familyFor(b) != GenreFamily.other) {
        return genre;
      }
    }
    return null;
  }
}

/// Scores songs one by one; see [DriftEngine.rank].
class _Ranking {
  _Ranking(
    this.engine, {
    required List<LibraryItem> seeds,
    required Set<String> exclude,
    required Set<String> excludeKeys,
    required this.steer,
    required this.tune,
    required this.wishes,
  }) : _from = _Seeds(seeds, engine.sound),
       _keys = {
         ...excludeKeys,
         ...wishes.never,
         for (final seed in seeds) ?engine.recommender.keyOf(seed),
       },
       _ids = {...exclude, for (final seed in seeds) seed.id};

  final DriftEngine engine;
  final SessionSteer steer;
  final DriftTune tune;
  final DriftWishes wishes;
  final _Seeds _from;
  final Set<String> _keys;
  final Set<String> _ids;
  final _seen = <String>{};
  final _scored = <ScoredSong>[];

  List<ScoredSong> get sorted =>
      _scored..sort((a, b) => b.score.compareTo(a.score));

  void add(LibraryItem song) {
    if (song.kind != ItemKind.song || song.isRadioStream) return;
    if (_ids.contains(song.id) || !_seen.add(song.id)) return;
    final recommender = engine.recommender;
    final key = recommender.keyOf(song);
    if (key != null && (_keys.contains(key) || !_seen.add('k:$key'))) return;
    final artist = recommender.mainArtistOf(song);
    final score =
        math.pow(0.05 + engine._fitOf(song, _from).value, 1.5) *
        engine._taste(song) *
        engine.mood(song, tune.loud) *
        recommender.frequency(song) *
        recommender.rotation(song) *
        steer.of(
          artist: artist,
          family: recommender.library.familyFor(song)?.name,
        ) *
        (wishes.lessArtists.contains(artist) ? 0.1 : 1);
    if (score <= 0) return;
    _scored.add((song: song, score: score, isNew: recommender.isNew(song)));
  }
}
