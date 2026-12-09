import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';

/// Which songs and artists the user plays close together: songs within a
/// few plays of each other in one listening session (no gap over
/// half an hour) are linked. With a small library this is the most personal
/// sense of "similar".
class ListeningGraph {
  ListeningGraph._(this._songs, this._artists);

  factory ListeningGraph.fromPlays(
    List<PlayRecord> plays,
    LibraryIndex library, {
    Duration sessionGap = const Duration(minutes: 30),
    int reach = 4,
  }) {
    final songs = <String, Map<String, double>>{};
    final artists = <String, Map<String, double>>{};
    void link(
      Map<String, Map<String, double>> graph,
      String a,
      String b,
      double weight,
    ) {
      if (a == b) return;
      final ab = graph[a] ??= {};
      ab[b] = (ab[b] ?? 0) + weight;
      final ba = graph[b] ??= {};
      ba[a] = (ba[a] ?? 0) + weight;
    }

    final sorted = [
      for (final play in plays)
        if (library.byId[play.songId] case final song?)
          (play: play, song: song),
    ]..sort((a, b) => a.play.at.compareTo(b.play.at));

    for (var i = 0; i < sorted.length; i++) {
      for (var j = i + 1; j < sorted.length && j <= i + reach; j++) {
        if (sorted[j].play.at.difference(sorted[j - 1].play.at) > sessionGap) {
          break;
        }
        final weight = 1 / (j - i);
        link(songs, sorted[i].song.id, sorted[j].song.id, weight);
        final a = mainArtistKeyOf(sorted[i].song);
        final b = mainArtistKeyOf(sorted[j].song);
        if (a != null && b != null) link(artists, a, b, weight);
      }
    }
    return ListeningGraph._(songs, artists);
  }

  static final empty = ListeningGraph._(const {}, const {});

  final Map<String, Map<String, double>> _songs;
  final Map<String, Map<String, double>> _artists;

  /// 0–1: saturates after a few sessions together.
  double songLink(String a, String b) {
    final weight = _songs[a]?[b] ?? 0;
    return weight / (weight + 1.5);
  }

  double artistLink(String a, String b) {
    final weight = _artists[a]?[b] ?? 0;
    return weight / (weight + 3);
  }

  /// Songs played close to [id], strongest first.
  Iterable<String> songNeighbours(String id) {
    final links = _songs[id];
    if (links == null) return const [];
    final entries = links.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.map((entry) => entry.key);
  }
}

/// Artists other listeners find similar, by artist name key, 0–1.
class SimilarArtists {
  const SimilarArtists([this._links = const {}]);

  factory SimilarArtists.fromJson(Object? json) {
    if (json is! Map) return const SimilarArtists();
    return SimilarArtists({
      for (final MapEntry(:key, :value) in json.entries)
        if (key is String && value is Map)
          key: {
            for (final MapEntry(key: other, value: score) in value.entries)
              if (other is String && score is num) other: score.toDouble(),
          },
    });
  }
  final Map<String, Map<String, double>> _links;

  bool get isEmpty => _links.isEmpty;

  double of(String a, String b) => _links[a]?[b] ?? _links[b]?[a] ?? 0;

  Map<String, Map<String, double>> toJson() => _links;
}
