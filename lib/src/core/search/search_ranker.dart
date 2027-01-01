import 'dart:math' as math;
import 'dart:typed_data';

import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/domain/models/models.dart';

// ---------------------------------------------------------------------------
// What was picked from search.

/// One result opened or played from search: what it was, which words found
/// it, and when.
typedef SearchPick = ({String query, String id, ItemKind kind, DateTime at});

/// The results the user picked from earlier searches, newest first. They
/// lift the same item for the same words, a little for any words, and teach
/// which kind of result (artist, song, album) the user usually wants.
class SearchPicks {
  const SearchPicks([this.picks = const []]);

  factory SearchPicks.fromJson(Object? json) {
    if (json is! List) return const SearchPicks();
    final picks = <SearchPick>[];
    for (final entry in json) {
      if (entry is! Map) continue;
      final query = entry['q'];
      final id = entry['id'];
      final kind = ItemKind.values.asNameMap()[entry['k']];
      final at = DateTime.tryParse('${entry['at']}');
      if (query is String && id is String && kind != null && at != null) {
        picks.add((query: query, id: id, kind: kind, at: at));
      }
    }
    return SearchPicks(picks);
  }

  static const maxPicks = 200;
  static const halfLife = Duration(days: 90);

  final List<SearchPick> picks;

  bool get isEmpty => picks.isEmpty;

  SearchPicks add(String query, LibraryItem item, {DateTime? at}) {
    final key = searchKey(query);
    if (key.isEmpty) return this;
    return SearchPicks(
      [
        (query: key, id: item.id, kind: item.kind, at: at ?? DateTime.now()),
        ...picks,
      ].take(maxPicks).toList(),
    );
  }

  List<Map<String, Object?>> toJson() => [
    for (final pick in picks)
      {
        'q': pick.query,
        'id': pick.id,
        'k': pick.kind.name,
        'at': pick.at.toIso8601String(),
      },
  ];
}

// ---------------------------------------------------------------------------
// Matching words.

final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Search words reduced for comparing: lower case, single spaces, Latin
/// look-alikes in Cyrillic words folded, as [nameKey] does.
String searchKey(String text) => text
    .toLowerCase()
    .replaceAll('&', ' and ')
    .split(_separators)
    .where((word) => word.isNotEmpty)
    .map(nameKey)
    .where((word) => word.isNotEmpty)
    .join(' ');

/// Maximum edit distance allowed for fuzzy matching a word of [length]
/// characters: none for short words, 1 for 4–7 chars, 2 for 8–11, 3 for 12+.
int fuzzyAllowedEdits(int length) =>
    length < 4 ? 0 : (length ~/ 4).clamp(1, 3);

/// Damerau-Levenshtein edit distance between [a] and the first [bLength]
/// code units of [b] (transpositions count as one edit), stopping early once
/// the distance reaches [limit].
int fuzzyEditDistancePrefix(String a, String b, int bLength, int limit) {
  final aLength = a.length;
  if ((aLength - bLength).abs() >= limit) return limit;
  if (aLength == 0) return bLength;
  if (bLength == 0) return aLength;

  // Lower bound: every code unit of [a] absent from [b[0..bLength)] must be
  // substituted or deleted, since transpositions preserve the character set.
  var missing = 0;
  for (var i = 0; i < aLength; i++) {
    final ai = a.codeUnitAt(i);
    var present = false;
    for (var j = 0; j < bLength; j++) {
      if (b.codeUnitAt(j) == ai) {
        present = true;
        break;
      }
    }
    if (!present) {
      missing++;
      if (missing >= limit) return limit;
    }
  }

  final width = bLength + 1;
  var before = Int32List(width);
  var previous = Int32List(width);
  var row = Int32List(width);
  for (var j = 0; j < width; j++) {
    previous[j] = j;
  }

  for (var i = 1; i <= aLength; i++) {
    row[0] = i;
    var least = i;
    final ai = a.codeUnitAt(i - 1);
    final aPrev = i > 1 ? a.codeUnitAt(i - 2) : -1;
    for (var j = 1; j <= bLength; j++) {
      final bj = b.codeUnitAt(j - 1);
      final cost = ai == bj ? 0 : 1;
      var value = previous[j - 1] + cost;
      final del = previous[j] + 1;
      if (del < value) value = del;
      final ins = row[j - 1] + 1;
      if (ins < value) value = ins;
      if (i > 1 &&
          j > 1 &&
          ai == b.codeUnitAt(j - 2) &&
          aPrev == bj &&
          before[j - 2] + 1 < value) {
        value = before[j - 2] + 1;
      }
      row[j] = value;
      if (value < least) least = value;
    }
    if (least >= limit) return limit;
    final recycle = before;
    before = previous;
    previous = row;
    row = recycle;
  }
  return previous[bLength];
}

/// Damerau-Levenshtein edit distance between [a] and [b] (transpositions
/// count as one edit), stopping early once the distance reaches [limit].
int fuzzyEditDistance(String a, String b, int limit) =>
    fuzzyEditDistancePrefix(a, b, b.length, limit);

/// How closely a single query word [wanted] matches any word in [words],
/// 0–1: 1 for an exact prefix, lower for a typo within [fuzzyAllowedEdits].
double wordMatch(String wanted, List<String> words) {
  for (final word in words) {
    if (word.startsWith(wanted)) return 1;
  }
  final allowed = fuzzyAllowedEdits(wanted.length);
  if (allowed == 0) return 0;
  var best = 0.0;
  for (final word in words) {
    if ((word.length - wanted.length).abs() <= allowed) {
      final distance = fuzzyEditDistance(wanted, word, allowed + 1);
      if (distance <= allowed) {
        best = math.max(best, 1 - 0.18 * distance);
      }
    }
    if (wanted.length >= 5 && word.length > wanted.length) {
      final distance = fuzzyEditDistancePrefix(
        wanted,
        word,
        wanted.length,
        2,
      );
      if (distance <= 1) best = math.max(best, 0.72);
    }
  }
  return best;
}

/// How well [query] (a [searchKey]) names [text], 0–1: the whole name 1,
/// its start 0.85, the start of a word in it 0.75, anywhere 0.6, every word
/// somewhere 0.5, and fuzzy typo matches below exact matches. Longer names
/// lose a little, so "Eminem" beats "Eminem, Snoop Dogg" for "eminem".
double nameMatch(String query, String text) {
  if (query.isEmpty) return 0;
  final name = searchKey(text);
  if (name.isEmpty) return 0;
  final compactQuery = query.replaceAll(' ', '');
  final compactName = name.replaceAll(' ', '');
  if (compactName == compactQuery) return 1;
  final stripped = titleKey(text);
  if (stripped.isNotEmpty && stripped == compactQuery) return 0.95;

  final closeness = compactQuery.length / math.max(1, compactName.length);
  double scaled(double score) => score * (0.9 + 0.1 * closeness);

  if (compactName.startsWith(compactQuery)) return scaled(0.85);
  if (' $name'.contains(' $query')) return scaled(0.75);
  if (compactName.contains(compactQuery)) return scaled(0.6);
  final words = name.split(' ');
  final wanted = query.split(' ');
  if (wanted.every((w) => words.any((word) => word.startsWith(w)))) {
    return scaled(0.5);
  }
  return _fuzzyNameMatch(wanted, words, compactQuery, compactName, closeness);
}

double _fuzzyNameMatch(
  List<String> wanted,
  List<String> words,
  String compactQuery,
  String compactName,
  double closeness,
) {
  var best = 0.0;
  final wholeAllowed = fuzzyAllowedEdits(compactQuery.length);
  if (wholeAllowed > 0 &&
      (compactName.length - compactQuery.length).abs() <= wholeAllowed) {
    final distance = fuzzyEditDistance(
      compactQuery,
      compactName,
      wholeAllowed + 1,
    );
    if (distance <= wholeAllowed) {
      best = (0.70 - 0.10 * (distance - 1)).clamp(0.45, 0.70);
    }
  }
  var sum = 0.0;
  var matchedAll = true;
  for (final w in wanted) {
    final quality = wordMatch(w, words);
    if (quality <= 0) {
      matchedAll = false;
      break;
    }
    sum += quality;
  }
  if (matchedAll) {
    final avg = sum / wanted.length;
    best = math.max(best, avg * 0.74 * (0.9 + 0.1 * closeness));
  }
  return best;
}

/// Names of the item's artists as written on it.
List<String> _artistNames(LibraryItem item) => [
  for (final artist in item.effectiveArtists) artist.name,
  if (item.effectiveArtists.isEmpty && (item.albumArtist?.isNotEmpty ?? false))
    item.albumArtist!,
];

/// How well [query] (a [searchKey]) matches [item]'s own metadata, 0–1;
/// returns 0 when nothing matches (exact or fuzzy).
double rawSearchRelevance(String query, LibraryItem item) {
  if (query.isEmpty) return 0;
  var best = nameMatch(query, item.name);
  if (best >= 1) return 1;
  if (item.kind == ItemKind.song || item.kind == ItemKind.album) {
    for (final artist in _artistNames(item)) {
      best = math.max(best, 0.6 * nameMatch(query, artist));
    }
    if (item.kind == ItemKind.song && item.albumName != null) {
      best = math.max(best, 0.45 * nameMatch(query, item.albumName!));
    }
    final wanted = query.split(' ');
    if (wanted.length > 1) {
      final title = searchKey(item.name).split(' ');
      final words = [
        ...title,
        for (final artist in _artistNames(item))
          ...searchKey(artist).split(' '),
      ];
      var sum = 0.0;
      var matchedTitle = false;
      var matchedAll = true;
      for (final w in wanted) {
        final inAll = wordMatch(w, words);
        if (inAll <= 0) {
          matchedAll = false;
          break;
        }
        sum += inAll;
        if (wordMatch(w, title) > 0) matchedTitle = true;
      }
      if (matchedAll && matchedTitle) {
        best = math.max(best, 0.7 * (sum / wanted.length));
      }
    }
  }
  return best;
}

/// How well [query] (a [searchKey]) finds [item], 0–1. Its own name counts
/// most; a song or album found by its artist ("eminem" → songs by Eminem)
/// counts about 0.6, by its album 0.45. Words spread over title and artist
/// ("eminem lose yourself") count 0.7. A result the server found by
/// something else (lyrics, tags) still counts 0.15.
double searchRelevance(String query, LibraryItem item) {
  if (query.isEmpty) return 0;
  return math.max(rawSearchRelevance(query, item), 0.15);
}

// ---------------------------------------------------------------------------
// Ranking.

/// A result and how likely the user is to pick it.
typedef RankedItem = ({LibraryItem item, double score});

/// Query-independent taste and popularity aggregates built once per
/// `(library, profile, similarArtists)` snapshot so creating a [SearchRanker]
/// for each typed query does not rescan the entire library.
class SearchRankerStats {
  SearchRankerStats({
    this.library,
    this.profile,
    this.similarArtists = const SimilarArtists(),
  });

  final LibraryIndex? library;
  final TasteProfile? profile;
  final SimilarArtists similarArtists;

  late final Map<String, double> albumWeights = _buildAlbumWeights();
  late final double maxAlbumWeight = albumWeights.values.fold(0, math.max);
  late final Map<String, double> userStyle = _buildUserStyle();
  late final int maxSongPlays = _buildMaxSongPlays();
  late final Map<String, int> albumPlays = _buildAlbumPlays();
  late final int maxAlbumPlays = albumPlays.values.fold(0, math.max);
  late final Map<String, int> artistPlays = _buildArtistPlays();
  late final int maxArtistPlays = artistPlays.values.fold(0, math.max);
  late final Map<String, int> artistIdSongCounts = _buildArtistIdSongCounts();
  late final List<String> topArtists25 =
      profile?.topArtists(25) ?? const [];
  final Map<String, double> artistOwnCache = {};

  Map<String, double> _buildAlbumWeights() {
    final library = this.library;
    final profile = this.profile;
    if (library == null || profile == null) return const {};
    final weights = <String, double>{};
    for (final MapEntry(key: id, value: weight)
        in profile.songWeights.entries) {
      final albumId = library.byId[id]?.albumId;
      if (albumId == null) continue;
      weights[albumId] = (weights[albumId] ?? 0) + math.log(1 + weight);
    }
    return weights;
  }

  Map<String, double> _buildUserStyle() {
    final library = this.library;
    final profile = this.profile;
    if (library == null || profile == null) return const {};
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
  }

  int _buildMaxSongPlays() {
    var best = 0;
    if (library != null) {
      for (final song in library!.songs) {
        if (song.userData.playCount > best) best = song.userData.playCount;
      }
    }
    if (profile != null) {
      for (final count in profile!.keyPlayCounts.values) {
        if (count > best) best = count;
      }
    }
    return best;
  }

  Map<String, int> _buildAlbumPlays() {
    final library = this.library;
    if (library == null) return const {};
    final counts = <String, int>{};
    for (final song in library.songs) {
      final albumId = song.albumId;
      final plays = song.userData.playCount;
      if (albumId == null || plays <= 0) continue;
      counts[albumId] = (counts[albumId] ?? 0) + plays;
    }
    return counts;
  }

  Map<String, int> _buildArtistPlays() {
    final library = this.library;
    if (library == null) return const {};
    final counts = <String, int>{};
    for (final song in library.songs) {
      final plays = song.userData.playCount;
      if (plays <= 0) continue;
      for (final key in library.artistKeys(song)) {
        counts[key] = (counts[key] ?? 0) + plays;
      }
    }
    return counts;
  }

  Map<String, int> _buildArtistIdSongCounts() {
    final library = this.library;
    if (library == null) return const {};
    final counts = <String, int>{};
    for (final song in library.songs) {
      final seen = <String>{};
      for (final artist in song.effectiveArtists) {
        if (artist.id.isNotEmpty && seen.add(artist.id)) {
          counts[artist.id] = (counts[artist.id] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  double artistOwnTaste(String key) => artistOwnCache[key] ??= () {
    final profile = this.profile!;
    final own = math.sqrt(profile.artist(key));
    var similar = 0.0;
    if (!similarArtists.isEmpty) {
      for (final top in topArtists25) {
        similar = math.max(
          similar,
          similarArtists.of(key, top) * profile.artist(top) * 0.7,
        );
      }
    }
    return math.max(own, similar);
  }();
}

/// Sorts search results by how likely the user is to pick them: how well
/// the words match, times how much the user likes the result (plays, liked
/// songs and artists, genre families, skips, ListenBrainz-similar artists)
/// and what they picked from earlier searches. Also orders the result
/// sections, so the kind of result most likely wanted comes first.
class SearchRanker {
  SearchRanker({
    required String query,
    this.library,
    this.profile,
    this.similarArtists = const SimilarArtists(),
    this.picks = const SearchPicks(),
    SearchRankerStats? stats,
    DateTime? now,
  }) : query = searchKey(query),
       _stats =
           stats ??
           SearchRankerStats(
             library: library,
             profile: profile,
             similarArtists: similarArtists,
           ),
       _now = now ?? DateTime.now();

  /// The words searched for, as a [searchKey].
  final String query;
  final LibraryIndex? library;
  final TasteProfile? profile;
  final SimilarArtists similarArtists;
  final SearchPicks picks;
  final SearchRankerStats _stats;
  final DateTime _now;

  /// Section weights before any picks: artists and songs are what people
  /// look for most, then albums, then playlists.
  static const Map<ItemList, double> kindPriors = {
    ItemList.artists: 1.0,
    ItemList.songs: 1.0,
    ItemList.albums: 0.95,
    ItemList.playlists: 0.9,
    ItemList.genres: 0.8,
  };

  bool get hasTaste =>
      library != null && profile != null && profile!.totalPlays > 0;

  // -- picks -----------------------------------------------------------------

  late final Map<String, double> _pickBoost = _buildPickBoost();
  late final Map<ItemKind, double> _kindPicks = _buildKindPicks();

  double _decay(DateTime at) {
    final age = _now.difference(at).inMinutes / SearchPicks.halfLife.inMinutes;
    return math.pow(0.5, math.max(0, age)).toDouble();
  }

  /// 0–1 per item id: picked for these words (or words one types on the way
  /// to the other) counts fully, for any words a third.
  Map<String, double> _buildPickBoost() {
    final boost = <String, double>{};
    for (final pick in picks.picks) {
      final same =
          pick.query == query ||
          (query.length >= 3 &&
              (pick.query.startsWith(query) || query.startsWith(pick.query)));
      final weight = (same ? 1.0 : 0.3) * _decay(pick.at);
      boost[pick.id] = math.min(1, (boost[pick.id] ?? 0) + weight);
    }
    return boost;
  }

  Map<ItemKind, double> _buildKindPicks() {
    final counts = <ItemKind, double>{};
    for (final pick in picks.picks) {
      counts[pick.kind] = (counts[pick.kind] ?? 0) + _decay(pick.at);
    }
    return counts;
  }

  /// How much the user's picks favour [category]: 1 with no picks, up to
  /// 1.35 when nearly every pick was this kind, down to 0.9 when none was.
  double kindWeight(ItemList category) {
    final prior = kindPriors[category] ?? 0.8;
    final kind = _kindOf(category);
    if (kind == null || _kindPicks.isEmpty) return prior;
    final total = _kindPicks.values.fold<double>(0, (a, b) => a + b);
    // Two imagined picks of each kind keep a few taps from deciding.
    final share = ((_kindPicks[kind] ?? 0) + 2) / (total + 8);
    return prior * (0.9 + 1.8 * (share - 0.25)).clamp(0.9, 1.35);
  }

  static ItemKind? _kindOf(ItemList category) => switch (category) {
    ItemList.songs => ItemKind.song,
    ItemList.albums => ItemKind.album,
    ItemList.artists => ItemKind.artist,
    ItemList.playlists => ItemKind.playlist,
    ItemList.genres => null,
  };

  // -- taste -----------------------------------------------------------------

  Map<String, double> get _albumWeights => _stats.albumWeights;
  double get _maxAlbumWeight => _stats.maxAlbumWeight;
  Map<String, double> get _userStyle => _stats.userStyle;
  int get _maxSongPlays => _stats.maxSongPlays;
  Map<String, int> get _albumPlays => _stats.albumPlays;
  int get _maxAlbumPlays => _stats.maxAlbumPlays;
  Map<String, int> get _artistPlays => _stats.artistPlays;
  int get _maxArtistPlays => _stats.maxArtistPlays;

  bool get _hasGenreProfile =>
      hasTaste &&
      (profile!.familyWeights.isNotEmpty || _userStyle.isNotEmpty);

  static double _logNorm(int count, int reference) {
    if (count <= 0) return 0;
    return (math.log(1 + count) / math.log(1 + math.max(20, reference)))
        .clamp(0.0, 1.0);
  }

  /// 0–1: the artist's own listening weight or ListenBrainz similarity to a
  /// favourite artist (excluding genre family, which is scored separately).
  double _artistOwnTaste(String key) => _stats.artistOwnTaste(key);

  /// 0–1 for a credit's artist keys: the main artist fully, guests less.
  double _creditOwnTaste(List<String> keys) {
    var best = 0.0;
    for (final (i, key) in keys.indexed) {
      best = math.max(best, _artistOwnTaste(key) * (i == 0 ? 1 : 0.7));
    }
    return best;
  }

  List<String> _creditKeys(List<String> names) {
    final library = this.library;
    if (library == null) {
      return [
        ...{
          for (final name in names)
            for (final part in name.split(creditSeparators))
              if (nameKey(part) case final key when key.isNotEmpty) key,
        },
      ];
    }
    return [
      ...{
        for (final name in names)
          for (final part in library.splitCredit(name))
            if (nameKey(part) case final key when key.isNotEmpty) key,
      },
    ];
  }

  double _songPopularity(LibraryItem item) {
    final song = library?.byId[item.id] ?? item;
    final key = library?.keyOf(song);
    final serverPlays = math.max(
      item.userData.playCount,
      song.userData.playCount,
    );
    final profilePlays = profile == null
        ? 0
        : (key == null ? profile!.playCounts[item.id] : profile!.keyPlayCounts[key]) ??
              0;
    final playScore = _logNorm(
      math.max(serverPlays, profilePlays),
      _maxSongPlays,
    );
    final weight = profile == null
        ? 0.0
        : (key == null ? profile!.song(item.id) : profile!.songByKey(key));
    final favourite =
        item.userData.isFavorite ||
        song.userData.isFavorite ||
        (profile?.starred.contains(item.id) ?? false);
    final rating = math.max(item.userData.rating, song.userData.rating);
    final ratingBonus = rating >= 4 ? (rating - 3) * 0.08 : 0.0;
    return (math.max(playScore, weight) +
            (favourite ? 0.25 : 0.0) +
            ratingBonus)
        .clamp(0.0, 1.0);
  }

  /// How well [item]'s genre matches the user's listening history, plus
  /// whether the item carries genre metadata at all.
  ({double score, bool known}) _genreMatch(LibraryItem item) {
    if (!_hasGenreProfile) return (score: 0, known: false);
    final profile = this.profile!;
    final library = this.library!;
    GenreFamily? family;
    Map<String, double> style;
    switch (item.kind) {
      case ItemKind.song:
        final song = library.byId[item.id] ?? item;
        family = library.familyFor(song);
        style = library.styleOf(song);
      case ItemKind.artist:
        final keys = _creditKeys([item.name]);
        var bestFamily = 0.0;
        var bestStyle = 0.0;
        var hasInfo = false;
        for (final key in keys) {
          final f = library.familyOfArtist(key);
          final s = library.artistStyle(key);
          if (s.isNotEmpty || (f != null && f != GenreFamily.other)) {
            hasInfo = true;
          }
          if (f != null && f != GenreFamily.other) {
            bestFamily = math.max(bestFamily, profile.family(f));
          }
          if (s.isNotEmpty && _userStyle.isNotEmpty) {
            bestStyle = math.max(bestStyle, tokenCosine(_userStyle, s));
          }
        }
        return (
          score: math.max(0.75 * bestFamily, bestStyle),
          known: hasInfo,
        );
      case ItemKind.album:
        var bestFamily = 0.0;
        for (final genre in item.genres) {
          final f = GenreFamily.of(genre);
          if (f != GenreFamily.other) {
            family ??= f;
            bestFamily = math.max(bestFamily, profile.family(f));
          }
        }
        style = genreTokens(item.genres);
        if (style.isEmpty && family == null) {
          for (final key in _creditKeys(_artistNames(item))) {
            final f = library.familyOfArtist(key);
            if (f != null && f != GenreFamily.other) {
              family ??= f;
              bestFamily = math.max(bestFamily, profile.family(f));
            }
            final artistStyle = library.artistStyle(key);
            if (artistStyle.isNotEmpty && style.isEmpty) style = artistStyle;
          }
        }
        final styleScore = style.isEmpty || _userStyle.isEmpty
            ? 0.0
            : tokenCosine(_userStyle, style);
        final known =
            style.isNotEmpty ||
            (family != null && family != GenreFamily.other);
        return (
          score: math.max(0.75 * bestFamily, styleScore),
          known: known,
        );
      case ItemKind.playlist ||
          ItemKind.genre ||
          ItemKind.library ||
          ItemKind.unknown:
        return (score: 0, known: false);
    }
    final familyScore = (family != null && family != GenreFamily.other)
        ? profile.family(family)
        : 0.0;
    final styleScore = style.isEmpty || _userStyle.isEmpty
        ? 0.0
        : tokenCosine(_userStyle, style);
    final known =
        style.isNotEmpty || (family != null && family != GenreFamily.other);
    return (
      score: math.max(0.75 * familyScore, styleScore),
      known: known,
    );
  }

  /// Whether [item] has a genre the user does not listen to (and has no
  /// personal plays, likes, or artist affinity to override that).
  bool _isUnlistenedGenre(LibraryItem item) {
    if (!_hasGenreProfile) return false;
    if (item.userData.isFavorite) return false;
    if ((_pickBoost[item.id] ?? 0) > 0) return false;
    final genre = _genreMatch(item);
    if (!genre.known || genre.score >= 0.05) return false;
    final library = this.library!;
    switch (item.kind) {
      case ItemKind.song:
        final song = library.byId[item.id] ?? item;
        final keys = library.byId.containsKey(item.id)
            ? library.artistKeys(song)
            : _creditKeys(_artistNames(item));
        return _creditOwnTaste(keys) < 0.05 && _songPopularity(item) < 0.05;
      case ItemKind.artist:
        final keys = _creditKeys([item.name]);
        return _creditOwnTaste(keys) < 0.05 &&
            keys.every((k) => (_artistPlays[k] ?? 0) == 0);
      case ItemKind.album:
        final keys = _creditKeys(_artistNames(item));
        return _creditOwnTaste(keys) < 0.05 &&
            (_albumWeights[item.id] ?? 0) == 0 &&
            (_albumPlays[item.id] ?? 0) == 0 &&
            item.userData.playCount == 0;
      case ItemKind.playlist ||
          ItemKind.genre ||
          ItemKind.library ||
          ItemKind.unknown:
        return false;
    }
  }

  double _artistCatalogRichness(LibraryItem item) {
    final albums = item.albumCount ?? 0;
    final songs = math.max(
      item.songCount ?? 0,
      _stats.artistIdSongCounts[item.id] ?? 0,
    );
    if (albums <= 0 && songs <= 0) return 0;
    return _logNorm(albums * 8 + songs, 120) * 0.20;
  }

  /// 0–1: how much the user likes [item], combining popularity (plays,
  /// favourites, ratings), artist affinity and genre preference.
  double affinity(LibraryItem item) {
    final favourite = item.userData.isFavorite ? 0.35 : 0.0;
    if (!hasTaste) {
      if (item.kind == ItemKind.song) {
        return _songPopularity(item);
      }
      final plays = item.userData.playCount;
      final played = _logNorm(plays, 50) * 0.6;
      final richness = item.kind == ItemKind.artist
          ? _artistCatalogRichness(item)
          : 0.0;
      return math.min(1, favourite + played + richness);
    }
    final profile = this.profile!;
    final library = this.library!;
    final genre = _genreMatch(item).score;
    switch (item.kind) {
      case ItemKind.song:
        final song = library.byId[item.id] ?? item;
        final keys = library.byId.containsKey(item.id)
            ? library.artistKeys(song)
            : _creditKeys(_artistNames(item));
        final skips = profile.skipWeights[item.id] ?? 0;
        final artist = _creditOwnTaste(keys);
        final pop = _songPopularity(item);
        final taste = math.max(
          0.60 * artist + 0.35 * pop + 0.15 * genre,
          0.45 * genre + 0.45 * pop,
        );
        return (taste +
                0.05 * profile.decade(decadeOf(song)) -
                math.min(0.3, 0.1 * skips))
            .clamp(0, 1);
      case ItemKind.artist:
        final keys = _creditKeys([item.name]);
        // A combined credit ("Eminem featuring Dido") is rarely the artist
        // looked for, even when its first name is a favourite.
        final combined = keys.length > 1 ? 0.85 : 1.0;
        final own = _creditOwnTaste(keys);
        final plays = keys.fold<int>(
          0,
          (best, key) => math.max(best, _artistPlays[key] ?? 0),
        );
        final pop = _logNorm(plays, _maxArtistPlays);
        final taste = math.max(
          0.75 * own + 0.25 * pop + 0.15 * genre,
          0.45 * genre + 0.35 * pop,
        );
        return (combined * taste + favourite + _artistCatalogRichness(item))
            .clamp(0, 1);
      case ItemKind.album:
        final played = _maxAlbumWeight <= 0
            ? 0.0
            : (_albumWeights[item.id] ?? 0) / _maxAlbumWeight;
        final pop = math.max(
          played,
          _logNorm(
            math.max(item.userData.playCount, _albumPlays[item.id] ?? 0),
            _maxAlbumPlays,
          ),
        );
        final artist = _creditOwnTaste(_creditKeys(_artistNames(item)));
        final taste = math.max(
          0.60 * artist + 0.35 * pop + 0.15 * genre,
          0.45 * genre + 0.45 * pop,
        );
        return (taste + favourite).clamp(0, 1);
      case ItemKind.playlist ||
          ItemKind.genre ||
          ItemKind.library ||
          ItemKind.unknown:
        return math.min(1, 0.2 + favourite);
    }
  }

  /// How likely the user is to pick [item] for these words: relevance
  /// times liking, where a pick from an earlier search counts as liking.
  /// Items in a genre the user does not listen to are pushed toward the end.
  double score(LibraryItem item) {
    final relevance = searchRelevance(query, item);
    final pick = _pickBoost[item.id] ?? 0;
    final liking = 1 - (1 - affinity(item)) * (1 - pick);
    final floor = 0.3 + 0.35 * relevance * relevance;
    final base = relevance * (floor + (1 - floor) * liking);
    return _isUnlistenedGenre(item) ? base * 0.65 : base;
  }

  /// [items] most likely first; ties keep the server's order.
  List<RankedItem> rank(List<LibraryItem> items) {
    final ranked =
        [
          for (final (i, item) in items.indexed)
            (i: i, item: item, s: score(item)),
        ]..sort((a, b) {
          final byScore = b.s.compareTo(a.s);
          return byScore != 0 ? byScore : a.i.compareTo(b.i);
        });
    return [for (final r in ranked) (item: r.item, score: r.s)];
  }

  /// Whether most or all songs and albums in [sections] belong to [artist].
  bool _isDominantArtist(
    LibraryItem artist,
    Map<ItemList, List<RankedItem>> sections,
  ) {
    final artistKeys = _creditKeys([artist.name]).toSet();
    if (artistKeys.isEmpty) return false;
    var total = 0;
    var matching = 0;
    for (final category in const [ItemList.songs, ItemList.albums]) {
      final list = sections[category];
      if (list == null) continue;
      for (final entry in list.take(10)) {
        final itemKeys = _creditKeys(_artistNames(entry.item));
        if (itemKeys.isEmpty) continue;
        total++;
        if (itemKeys.any(artistKeys.contains)) matching++;
      }
    }
    return total > 0 && matching / total >= 0.75;
  }

  /// How strongly a section of [ranked] results (best first) answers the
  /// search: its best result, a little of the next two, times how often the
  /// user picks that kind.
  double sectionScore(ItemList category, List<RankedItem> ranked) {
    if (ranked.isEmpty) return 0;
    var score = ranked[0].score;
    if (ranked.length > 1) score += 0.2 * ranked[1].score;
    if (ranked.length > 2) score += 0.1 * ranked[2].score;
    // Typing an artist's exact name mostly means that artist, even when a
    // song or album has the same name.
    final namedArtist =
        category == ItemList.artists &&
        nameMatch(query, ranked[0].item.name) >= 1;
    return score * kindWeight(category) * (namedArtist ? 1.15 : 1);
  }

  /// [sections] ordered by [sectionScore], best first; ties keep the given
  /// order. When the top artist matches the query (exact or fuzzy) and owns
  /// most or all of the songs and albums found, artists always come first.
  List<ItemList> orderSections(Map<ItemList, List<RankedItem>> sections) {
    final artists = sections[ItemList.artists];
    final dominant =
        artists != null &&
        artists.isNotEmpty &&
        nameMatch(query, artists.first.item.name) >= 0.45 &&
        _isDominantArtist(artists.first.item, sections);
    final entries =
        [
          for (final (i, entry) in sections.entries.indexed)
            (
              i: i,
              category: entry.key,
              s: sectionScore(entry.key, entry.value),
            ),
        ]..sort((a, b) {
          if (dominant) {
            if (a.category == ItemList.artists &&
                b.category != ItemList.artists) {
              return -1;
            }
            if (b.category == ItemList.artists &&
                a.category != ItemList.artists) {
              return 1;
            }
          }
          final byScore = b.s.compareTo(a.s);
          return byScore != 0 ? byScore : a.i.compareTo(b.i);
        });
    return [for (final e in entries) e.category];
  }
}

/// The server's song results plus songs from the phone's copy of the
/// library ([library]) that the words name by title, artist or album
/// (including fuzzy matches), so favourites and typos still show. At most
/// [maxExtra] are added, best and most popular matches first.
List<LibraryItem> withLibraryMatches(
  List<LibraryItem> found,
  Iterable<LibraryItem>? library,
  String query, {
  int maxExtra = 100,
  double minRelevance = 0.30,
}) {
  final key = searchKey(query);
  if (library == null || key.isEmpty) return found;
  final seen = {for (final song in found) song.id};
  final extra = <({LibraryItem song, double relevance})>[];
  for (final song in library) {
    if (song.kind != ItemKind.song || seen.contains(song.id)) continue;
    final relevance = rawSearchRelevance(key, song);
    if (relevance >= minRelevance) {
      extra.add((song: song, relevance: relevance));
    }
  }
  if (extra.isEmpty) return found;
  extra.sort((a, b) {
    final byRel = b.relevance.compareTo(a.relevance);
    if (byRel != 0) return byRel;
    final byPlays = b.song.userData.playCount.compareTo(
      a.song.userData.playCount,
    );
    if (byPlays != 0) return byPlays;
    final byFav =
        (b.song.userData.isFavorite ? 1 : 0) -
        (a.song.userData.isFavorite ? 1 : 0);
    if (byFav != 0) return byFav;
    return b.song.userData.rating.compareTo(a.song.userData.rating);
  });
  return [...found, for (final e in extra.take(maxExtra)) e.song];
}

/// The server's artist results plus artists from the phone's copy of the
/// library ([library]) whose name matches [query] (exact or fuzzy).
List<LibraryItem> withLibraryArtists(
  List<LibraryItem> found,
  Iterable<LibraryItem>? library,
  String query, {
  int maxExtra = 30,
  double minMatch = 0.45,
}) {
  final key = searchKey(query);
  if (library == null || key.isEmpty) return found;
  final seenNames = {for (final artist in found) nameKey(artist.name)};
  final seenIds = {for (final artist in found) artist.id};
  final candidates =
      <String, ({LibraryItem artist, double match, int plays})>{};
  for (final song in library) {
    if (song.kind != ItemKind.song) continue;
    for (final artist in song.effectiveArtists) {
      if (artist.id.isEmpty || artist.name.isEmpty) continue;
      final artistKey = nameKey(artist.name);
      if (artistKey.isEmpty ||
          seenNames.contains(artistKey) ||
          seenIds.contains(artist.id)) {
        continue;
      }
      final existing = candidates[artistKey];
      if (existing != null) {
        candidates[artistKey] = (
          artist: existing.artist,
          match: existing.match,
          plays: existing.plays + song.userData.playCount,
        );
        continue;
      }
      final match = nameMatch(key, artist.name);
      if (match < minMatch) continue;
      candidates[artistKey] = (
        artist: LibraryItem(
          id: artist.id,
          name: artist.name,
          kind: ItemKind.artist,
          images: song.images,
        ),
        match: match,
        plays: song.userData.playCount,
      );
    }
  }
  if (candidates.isEmpty) return found;
  final extra = candidates.values.toList()
    ..sort((a, b) {
      final byMatch = b.match.compareTo(a.match);
      return byMatch != 0 ? byMatch : b.plays.compareTo(a.plays);
    });
  return [...found, for (final e in extra.take(maxExtra)) e.artist];
}

/// The server's album results plus albums from the phone's copy of the
/// library ([library]) matching [query] by title or artist (exact or fuzzy).
List<LibraryItem> withLibraryAlbums(
  List<LibraryItem> found,
  Iterable<LibraryItem>? library,
  String query, {
  int maxExtra = 40,
  double minRelevance = 0.30,
}) {
  final key = searchKey(query);
  if (library == null || key.isEmpty) return found;
  final seenIds = {for (final album in found) album.id};
  final candidates = <String, ({LibraryItem album, double rel, int plays})>{};
  for (final song in library) {
    if (song.kind != ItemKind.song) continue;
    final albumId = song.albumId;
    final albumName = song.albumName;
    if (albumId == null ||
        albumId.isEmpty ||
        albumName == null ||
        albumName.isEmpty ||
        seenIds.contains(albumId)) {
      continue;
    }
    final existing = candidates[albumId];
    if (existing != null) {
      candidates[albumId] = (
        album: existing.album,
        rel: existing.rel,
        plays: existing.plays + song.userData.playCount,
      );
      continue;
    }
    final album = LibraryItem(
      id: albumId,
      name: albumName,
      kind: ItemKind.album,
      albumArtist: song.albumArtist ?? song.artistLabel,
      albumArtists: song.albumArtists.isNotEmpty
          ? song.albumArtists
          : song.effectiveArtists,
      genres: song.genres,
      productionYear: song.productionYear,
      images: song.images,
    );
    final rel = rawSearchRelevance(key, album);
    if (rel < minRelevance) continue;
    candidates[albumId] = (
      album: album,
      rel: rel,
      plays: song.userData.playCount,
    );
  }
  if (candidates.isEmpty) return found;
  final extra = candidates.values.toList()
    ..sort((a, b) {
      final byRel = b.rel.compareTo(a.rel);
      return byRel != 0 ? byRel : b.plays.compareTo(a.plays);
    });
  return [...found, for (final e in extra.take(maxExtra)) e.album];
}
