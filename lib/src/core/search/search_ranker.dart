import 'dart:math' as math;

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

/// How well [query] (a [searchKey]) names [text], 0–1: the whole name 1,
/// its start 0.85, the start of a word in it 0.75, anywhere 0.6, every word
/// somewhere 0.5. Longer names lose a little, so "Eminem" beats "Eminem,
/// Snoop Dogg" for "eminem".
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
  return 0;
}

/// Names of the item's artists as written on it.
List<String> _artistNames(LibraryItem item) => [
  for (final artist in item.effectiveArtists) artist.name,
  if (item.effectiveArtists.isEmpty && (item.albumArtist?.isNotEmpty ?? false))
    item.albumArtist!,
];

/// How well [query] (a [searchKey]) finds [item], 0–1. Its own name counts
/// most; a song or album found by its artist ("eminem" → songs by Eminem)
/// counts about 0.6, by its album 0.45. Words spread over title and artist
/// ("eminem lose yourself") count 0.7. A result the server found by
/// something else (lyrics, tags) still counts 0.15.
double searchRelevance(String query, LibraryItem item) {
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
      bool has(List<String> pool, String w) =>
          pool.any((word) => word.startsWith(w));
      if (wanted.every((w) => has(words, w)) &&
          wanted.any((w) => has(title, w))) {
        best = math.max(best, 0.7);
      }
    }
  }
  return math.max(best, 0.15);
}

// ---------------------------------------------------------------------------
// Ranking.

/// A result and how likely the user is to pick it.
typedef RankedItem = ({LibraryItem item, double score});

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
    DateTime? now,
  }) : query = searchKey(query),
       _now = now ?? DateTime.now();

  /// The words searched for, as a [searchKey].
  final String query;
  final LibraryIndex? library;
  final TasteProfile? profile;
  final SimilarArtists similarArtists;
  final SearchPicks picks;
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

  late final Map<String, double> _albumWeights = _buildAlbumWeights();
  late final double _maxAlbumWeight = _albumWeights.values.fold(0, math.max);
  final Map<String, double> _artistCache = {};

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

  /// 0–1: the artist's own weight, else a share of the most liked artist
  /// ListenBrainz calls similar, else a share of their genre family.
  double _artistTaste(String key) => _artistCache[key] ??= () {
    final profile = this.profile!;
    // Flattened, so a well-liked artist who is not the very top one still
    // counts as liked.
    final own = math.sqrt(profile.artist(key));
    var similar = 0.0;
    if (!similarArtists.isEmpty) {
      for (final top in profile.topArtists(25)) {
        similar = math.max(
          similar,
          similarArtists.of(key, top) * profile.artist(top) * 0.7,
        );
      }
    }
    final family = profile.family(library!.familyOfArtist(key)) * 0.45;
    return [own, similar, family].reduce(math.max);
  }();

  /// 0–1 for a credit's artist keys: the main artist fully, guests less.
  double _creditTaste(List<String> keys) {
    var best = 0.0;
    for (final (i, key) in keys.indexed) {
      best = math.max(best, _artistTaste(key) * (i == 0 ? 1 : 0.7));
    }
    return best;
  }

  List<String> _creditKeys(List<String> names) {
    final library = this.library!;
    return [
      ...{
        for (final name in names)
          for (final part in library.splitCredit(name))
            if (nameKey(part) case final key when key.isNotEmpty) key,
      },
    ];
  }

  /// 0–1: how much the user likes [item], from their listening alone.
  double affinity(LibraryItem item) {
    final favourite = item.userData.isFavorite ? 0.35 : 0.0;
    if (!hasTaste) {
      final plays = item.userData.playCount;
      final played = plays <= 0
          ? 0.0
          : math.min(1, math.log(1 + plays) / math.log(50)) * 0.5;
      return math.min(1, favourite + played);
    }
    final profile = this.profile!;
    final library = this.library!;
    switch (item.kind) {
      case ItemKind.song:
        final song = library.byId[item.id] ?? item;
        final keys = library.byId.containsKey(item.id)
            ? library.artistKeys(song)
            : _creditKeys(_artistNames(item));
        final skips = profile.skipWeights[item.id] ?? 0;
        final taste = [
          profile.song(item.id),
          0.8 * _creditTaste(keys),
          0.5 * profile.family(library.familyFor(song)),
        ].reduce(math.max);
        return (taste +
                0.1 * profile.decade(decadeOf(song)) +
                (profile.starred.contains(item.id) ? 0 : favourite) -
                math.min(0.3, 0.1 * skips))
            .clamp(0, 1);
      case ItemKind.artist:
        final keys = _creditKeys([item.name]);
        // A combined credit ("Eminem featuring Dido") is rarely the artist
        // looked for, even when its first name is a favourite.
        final combined = keys.length > 1 ? 0.85 : 1.0;
        return (combined * _creditTaste(keys) + favourite).clamp(0, 1);
      case ItemKind.album:
        final played = _maxAlbumWeight <= 0
            ? 0.0
            : (_albumWeights[item.id] ?? 0) / _maxAlbumWeight;
        double family() {
          var best = 0.0;
          for (final genre in item.genres) {
            best = math.max(best, profile.family(GenreFamily.of(genre)));
          }
          return best;
        }

        final taste = [
          played,
          0.8 * _creditTaste(_creditKeys(_artistNames(item))),
          0.5 * family(),
        ].reduce(math.max);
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
  /// The better the words match, the less liking matters: an exact name
  /// keeps at least 0.65, a song found only by its artist about 0.43, so a
  /// stranger named exactly still beats a favourite named in passing, and
  /// a favourite still beats a stranger named just as well.
  double score(LibraryItem item) {
    final relevance = searchRelevance(query, item);
    final pick = _pickBoost[item.id] ?? 0;
    final liking = 1 - (1 - affinity(item)) * (1 - pick);
    final floor = 0.3 + 0.35 * relevance * relevance;
    return relevance * (floor + (1 - floor) * liking);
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
  /// order.
  List<ItemList> orderSections(Map<ItemList, List<RankedItem>> sections) {
    final entries =
        [
          for (final (i, entry) in sections.entries.indexed)
            (
              i: i,
              category: entry.key,
              s: sectionScore(entry.key, entry.value),
            ),
        ]..sort((a, b) {
          final byScore = b.s.compareTo(a.s);
          return byScore != 0 ? byScore : a.i.compareTo(b.i);
        });
    return [for (final e in entries) e.category];
  }
}

/// The server's song results plus songs from the phone's copy of the
/// library ([library]) that the words name by title, artist or album, so a
/// favourite past the server's first page still shows. At most [maxExtra]
/// are added, best matches first.
List<LibraryItem> withLibraryMatches(
  List<LibraryItem> found,
  Iterable<LibraryItem>? library,
  String query, {
  int maxExtra = 100,
  double minRelevance = 0.45,
}) {
  final key = searchKey(query);
  if (library == null || key.isEmpty) return found;
  final seen = {for (final song in found) song.id};
  final extra = <({LibraryItem song, double relevance})>[];
  for (final song in library) {
    if (song.kind != ItemKind.song || seen.contains(song.id)) continue;
    final relevance = searchRelevance(key, song);
    if (relevance >= minRelevance) {
      extra.add((song: song, relevance: relevance));
    }
  }
  if (extra.isEmpty) return found;
  extra.sort((a, b) => b.relevance.compareTo(a.relevance));
  return [...found, for (final e in extra.take(maxExtra)) e.song];
}
