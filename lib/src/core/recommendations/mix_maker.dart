import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/domain/models/models.dart';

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

enum MixReasonKind {
  neverPlayed,
  lovedLongAgo,
  notForLong,
  partOfDay,
  loved,
  played,
  artist,
  likeArtist,
  family,
}

/// The part of the score that weighed most for a song, with its facts.
@immutable
class MixReason {
  const MixReason(this.kind, {this.count = 0, this.name, this.part});

  final MixReasonKind kind;

  /// Plays, or months since the last one.
  final int count;

  /// The artist or genre meant.
  final String? name;
  final DayPart? part;

  @override
  bool operator ==(Object other) =>
      other is MixReason &&
      other.kind == kind &&
      other.count == count &&
      other.name == name &&
      other.part == part;

  @override
  int get hashCode => Object.hash(kind, count, name, part);

  @override
  String toString() => 'MixReason($kind, $count, $name, $part)';
}

/// Where the two sliders of a mix stand, 0–1; the middle changes nothing.
@immutable
class MixTuning {
  const MixTuning({this.forgotten = 0.5, this.loud = 0.5});

  final double forgotten;
  final double loud;

  bool get isNeutral => forgotten == 0.5 && loud == 0.5;
}

/// The mixes of the Home page, on top of the [Recommender]: what plays at
/// this time of day, the genre skipped least, and what was never played.
class MixMaker {
  MixMaker(this.recommender, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const partPrefix = 'part-';
  static const steadyPrefix = 'steady-';
  static const waiting = 'waiting';
  static const _minPartPlays = 30;
  static const _size = 40;

  final Recommender recommender;
  final DateTime Function() _clock;

  static bool isTunable(String? slug) =>
      slug != null &&
      (slug == waiting ||
          slug.startsWith(partPrefix) ||
          slug.startsWith(steadyPrefix));

  static DayPart? partOf(String? slug) => slug == null
      ? null
      : DayPart.values.asNameMap()[slug.replaceFirst(partPrefix, '')];

  static GenreFamily? _familyIn(String slug) =>
      GenreFamily.values.asNameMap()[slug.replaceFirst(steadyPrefix, '')];

  /// Plays per song and artist, in all and in each part of the day.
  late final ({
    Map<String, int> all,
    Map<(String, DayPart), int> inPart,
    Map<DayPart, int> perPart,
  })
  _hours = () {
    final all = <String, int>{};
    final inPart = <(String, DayPart), int>{};
    final perPart = <DayPart, int>{};
    void add(String name, DayPart part) {
      all[name] = (all[name] ?? 0) + 1;
      inPart[(name, part)] = (inPart[(name, part)] ?? 0) + 1;
    }

    for (final play in recommender.plays) {
      final part = DayPart.of(play.at.toLocal());
      perPart[part] = (perPart[part] ?? 0) + 1;
      add('song:${play.key}', part);
      final artist = recommender.library.artistKeysOfKey(play.key).firstOrNull;
      if (artist != null) add('artist:$artist', part);
    }
    return (all: all, inPart: inPart, perPart: perPart);
  }();

  /// 0–1: how much more [song] or its artist is played in [part] than music
  /// is in general; a third is no more than usual.
  double _partShare(LibraryItem song, DayPart part) {
    final total = recommender.plays.length;
    final usual = (_hours.perPart[part] ?? 0) / math.max(1, total);
    double lift(String name) {
      final all = _hours.all[name] ?? 0;
      final here = _hours.inPart[(name, part)] ?? 0;
      return math.min(1, (here + 3 * usual) / (all + 3) / usual / 3);
    }

    final key = recommender.keyOf(song);
    final artist = recommender.mainArtistOf(song);
    return math.max(
      key == null ? 0 : lift('song:$key'),
      artist == null ? 0 : 0.9 * lift('artist:$artist'),
    );
  }

  /// The genre family with clearly fewer skips than the rest.
  GenreFamily? steadyFamily() {
    final plays = <GenreFamily, int>{};
    final skips = <GenreFamily, int>{};
    void count(Map<GenreFamily, int> into, String key) {
      final song = recommender.library.songOfKey(key);
      final family = song == null ? null : recommender.library.familyFor(song);
      if (family == null || family == GenreFamily.other) return;
      into[family] = (into[family] ?? 0) + 1;
    }

    // Skips are kept for half a year.
    final since = _clock().toUtc().subtract(const Duration(days: 180));
    for (final play in recommender.plays) {
      if (play.at.isAfter(since)) count(plays, play.key);
    }
    for (final skip in recommender.skips) {
      count(skips, skip.key);
    }
    final allPlays = plays.values.fold(0, (a, b) => a + b);
    final allSkips = skips.values.fold(0, (a, b) => a + b);
    if (allSkips < 10) return null;
    final usual = allSkips / (allPlays + allSkips);
    GenreFamily? best;
    var bestRate = 0.75 * usual;
    for (final MapEntry(key: family, value: played) in plays.entries) {
      if (played < 30) continue;
      final skipped = skips[family] ?? 0;
      final rate = skipped / (played + skipped);
      if (rate < bestRate) {
        best = family;
        bestRate = rate;
      }
    }
    return best;
  }

  /// Library songs never played here, on ListenBrainz or on the server.
  List<LibraryItem> neverPlayed() => [
    for (final song in recommender.library.songs)
      if (recommender.isNew(song) && recommender.lastPlayedOf(song) == null)
        song,
  ];

  List<ScoredSong> _candidates(String slug) {
    final r = recommender;
    double base(LibraryItem song) =>
        r.taste(song) *
        r.frequency(song, cooldown: const Duration(hours: 12)) *
        r.rotation(song);
    if (slug == waiting) {
      return [
        for (final song in neverPlayed())
          (song: song, score: base(song), isNew: true),
      ];
    }
    if (partOf(slug) case final part?) {
      return [
        for (final song in r.library.songs)
          (
            song: song,
            score: base(song) * math.pow(_partShare(song, part), 1.5),
            isNew: r.isNew(song),
          ),
      ];
    }
    final family = _familyIn(slug);
    if (family == null) return const [];
    return [
      for (final song in r.library.songs)
        if (r.library.familyFor(song) == family)
          (song: song, score: base(song), isNew: r.isNew(song)),
    ];
  }

  late final List<double> _gains = [
    for (final song in recommender.library.songs) ?song.gain,
  ]..sort();

  /// 0 quiet – 1 loud beside the rest of the library; null without
  /// ReplayGain in the file. The louder the song, the lower its gain.
  double? loudnessOf(LibraryItem song) {
    final gain = song.gain;
    if (gain == null || _gains.length < 2) return null;
    var low = 0;
    var high = _gains.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      _gains[middle] < gain ? low = middle + 1 : high = middle;
    }
    return 1 - low / (_gains.length - 1);
  }

  /// 0 played this week – 1 not for a year, or never.
  double forgottenOf(LibraryItem song) {
    final last = recommender.lastPlayedOf(song);
    if (last == null) return 1;
    final days = _clock().toUtc().difference(last).inHours / 24;
    if (days <= 7) return 0;
    return math.min(1, math.log(days / 7) / math.log(365 / 7));
  }

  static double _pull(double slider, double value) {
    final off = value - slider;
    return math.exp(-10 * 2 * (slider - 0.5).abs() * off * off);
  }

  /// The songs of the mix [slug], drawn anew for [tuning].
  List<LibraryItem> songs(
    String slug, {
    MixTuning tuning = const MixTuning(),
    Set<String> exclude = const {},
    int count = _size,
  }) {
    final scored = [
      for (final entry in _candidates(slug))
        (
          song: entry.song,
          score:
              entry.score *
              (slug == waiting
                  ? 1
                  : _pull(tuning.forgotten, forgottenOf(entry.song))) *
              _pull(tuning.loud, loudnessOf(entry.song) ?? 0.5),
          isNew: entry.isNew,
        ),
    ];
    return recommender.pickDiverse(
      scored,
      count: count,
      newShare: switch (slug) {
        waiting => 1,
        _ => (0.4 * tuning.forgotten).clamp(0, 0.4),
      },
      maxPerArtist: slug == waiting ? 3 : math.max(2, count ~/ 6),
      maxRun: 1,
      exclude: exclude,
    );
  }

  /// Up to three mixes for one time of day; those for the other parts of the
  /// day come along, to be shown when it is that time.
  List<MixPlan> mixes() {
    if (!recommender.hasEnoughHistory) return const [];
    final plans = <MixPlan>[];
    void add(String slug, String name, String reason, {int count = _size}) {
      final list = songs(slug, count: count);
      if (list.length < 8) return;
      plans.add(
        MixPlan(slug: slug, name: name, description: reason, songs: list),
      );
    }

    for (final part in DayPart.values) {
      if ((_hours.perPart[part] ?? 0) < _minPartPlays) continue;
      final (name, reason) = switch (part) {
        DayPart.morning => ('Morning hours', 'Because it’s morning'),
        DayPart.afternoon => ('Afternoon hours', 'Because it’s afternoon'),
        DayPart.evening => ('Evening hours', 'Because it’s evening'),
        DayPart.night => ('Late hours', 'Because it’s late'),
      };
      add('$partPrefix${part.name}', name, reason);
    }
    if (steadyFamily() case final family?) {
      add(
        '$steadyPrefix${family.name}',
        familyLabel(family),
        'You skip less here',
      );
    }
    final unheard = neverPlayed().length;
    add(waiting, 'Never played', '${_thousands(unheard)} songs waiting');
    return plans;
  }

  static String _thousands(int number) => '$number'.replaceAllMapped(
    RegExp(r'\d(?=(?:\d{3})+$)'),
    (match) => '${match[0]},',
  );

  /// Why [song] is in the mix [slug]: the largest part of its score.
  MixReason? reasonOf(LibraryItem song, String slug) {
    final r = recommender;
    final parts = r.tasteParts(song);
    final last = r.lastPlayedOf(song);
    final key = r.keyOf(song);
    final artist = r.mainArtistOf(song);
    final played = key == null ? 0 : r.profile.keyPlayCounts[key] ?? 0;
    final starred =
        r.profile.starred.contains(song.id) ||
        (key != null && r.profile.starredKeys.contains(key));
    if (slug != waiting && last == null && r.isNew(song)) {
      return const MixReason(MixReasonKind.neverPlayed);
    }
    if (last != null) {
      final months = _clock().toUtc().difference(last).inDays ~/ 30;
      if (months >= 3) {
        return MixReason(
          starred ? MixReasonKind.lovedLongAgo : MixReasonKind.notForLong,
          count: months,
        );
      }
    }
    if (partOf(slug) case final part? when key != null) {
      final here = _hours.inPart[('song:$key', part)] ?? 0;
      if (here >= 3 && here * 2 > (_hours.all['song:$key'] ?? 0)) {
        return MixReason(MixReasonKind.partOfDay, count: here, part: part);
      }
    }
    final family = r.library.familyFor(song);
    final artistName = artist == null
        ? null
        : r.library.artistNames[artist] ?? song.artistLabel;
    final best = [
      parts.song,
      parts.artist,
      parts.style,
    ].reduce(math.max);
    if (best <= 0) return null;
    if (best == parts.song) {
      if (starred) return const MixReason(MixReasonKind.loved);
      if (played >= 2) return MixReason(MixReasonKind.played, count: played);
    }
    if (artist != null && parts.artist > 0 && parts.artist >= parts.style) {
      final like = r.likenessOf(artist);
      if (like != null) {
        final name = r.library.artistNames[like];
        if (name != null)
          return MixReason(MixReasonKind.likeArtist, name: name);
      }
      return MixReason(MixReasonKind.artist, name: artistName);
    }
    if (family != null && family != GenreFamily.other) {
      return MixReason(MixReasonKind.family, name: familyLabel(family));
    }
    return null;
  }
}

String familyLabel(GenreFamily family) => switch (family) {
  GenreFamily.hipHop => 'Hip-hop',
  _ => '${family.name[0].toUpperCase()}${family.name.substring(1)}',
};
