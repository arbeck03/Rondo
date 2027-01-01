import 'dart:async';
import 'dart:io' show Platform;
import 'dart:isolate';
import 'dart:math' as math;

import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// Pre-normalised text fields for fast repeated matching without re-running
/// RegExps or splitting strings on every search query.
class _IndexedText {
  const _IndexedText({
    required this.key,
    required this.compact,
    required this.stripped,
    required this.words,
  });

  factory _IndexedText.from(String text) {
    final key = searchKey(text);
    if (key.isEmpty) {
      return const _IndexedText(
        key: '',
        compact: '',
        stripped: '',
        words: [],
      );
    }
    return _IndexedText(
      key: key,
      compact: key.replaceAll(' ', ''),
      stripped: titleKey(text),
      words: key.split(' '),
    );
  }

  final String key;
  final String compact;
  final String stripped;
  final List<String> words;
}

class _IndexedSong {
  const _IndexedSong({
    required this.songIndex,
    required this.id,
    required this.title,
    required this.artistTextIds,
    required this.albumTextId,
    required this.playCount,
    required this.isFavorite,
    required this.rating,
  });

  final int songIndex;
  final String id;
  final _IndexedText title;
  final List<int> artistTextIds;
  final int albumTextId;
  final int playCount;
  final bool isFavorite;
  final int rating;
}

class _IndexedArtist {
  _IndexedArtist({
    required this.id,
    required this.name,
    required this.artistKey,
    required this.songIndex,
    required this.textId,
    required this.plays,
  });

  final String id;
  final String name;
  final String artistKey;
  final int songIndex;
  final int textId;
  int plays;
  int songCount = 1;
}

class _IndexedAlbum {
  _IndexedAlbum({
    required this.id,
    required this.songIndex,
    required this.titleTextId,
    required this.artistTextIds,
    required this.plays,
  });

  final String id;
  final int songIndex;
  final int titleTextId;
  final List<int> artistTextIds;
  int plays;
}

class _IndexedSuggestion {
  const _IndexedSuggestion({
    required this.trimmed,
    required this.lower,
    required this.words,
  });

  final String trimmed;
  final String lower;
  final List<String> words;
}

/// Minimal plain-data projection of a library song so the search index can be
/// transferred to and built inside a background isolate without copying full
/// [LibraryItem] graphs.
class _SongProjection {
  const _SongProjection({
    required this.songIndex,
    required this.id,
    required this.name,
    required this.effectiveArtistIds,
    required this.effectiveArtistNames,
    required this.albumId,
    required this.albumName,
    required this.albumArtist,
    required this.albumArtistNames,
    required this.playCount,
    required this.isFavorite,
    required this.rating,
  });

  final int songIndex;
  final String id;
  final String name;
  final List<String> effectiveArtistIds;
  final List<String> effectiveArtistNames;
  final String? albumId;
  final String? albumName;
  final String? albumArtist;
  final List<String> albumArtistNames;
  final int playCount;
  final bool isFavorite;
  final int rating;
}

typedef ArtistIndexMatch = ({String id, String name, int songIndex});

final _whitespace = RegExp(r'\s+');

bool _containsWordSequence(String name, String query) {
  if (name.startsWith(query)) return true;
  var start = 0;
  while (true) {
    final idx = name.indexOf(query, start);
    if (idx < 0) return false;
    if (idx == 0 || name.codeUnitAt(idx - 1) == 0x20) return true;
    start = idx + 1;
  }
}

bool _allWordsPrefixMatch(List<String> wanted, List<String> words) {
  for (final w in wanted) {
    var found = false;
    for (final word in words) {
      if (word.startsWith(w)) {
        found = true;
        break;
      }
    }
    if (!found) return false;
  }
  return true;
}

double _fuzzyNameMatchIndexed(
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

double _nameMatchIndexed(
  String query,
  String compactQuery,
  List<String> wanted,
  _IndexedText target,
) {
  if (query.isEmpty || target.key.isEmpty) return 0;
  final compactName = target.compact;
  if (compactName == compactQuery) return 1;
  if (target.stripped.isNotEmpty && target.stripped == compactQuery) {
    return 0.95;
  }

  final closeness = compactQuery.length / math.max(1, compactName.length);
  double scaled(double score) => score * (0.9 + 0.1 * closeness);

  if (compactName.startsWith(compactQuery)) return scaled(0.85);
  if (_containsWordSequence(target.key, query)) return scaled(0.75);
  if (compactName.contains(compactQuery)) return scaled(0.6);
  final words = target.words;
  if (_allWordsPrefixMatch(wanted, words)) {
    return scaled(0.5);
  }
  return _fuzzyNameMatchIndexed(
    wanted,
    words,
    compactQuery,
    compactName,
    closeness,
  );
}

List<_SongProjection> _projectSongs(List<LibraryItem> songs) {
  final result = <_SongProjection>[];
  for (var i = 0; i < songs.length; i++) {
    final song = songs[i];
    if (song.kind != ItemKind.song) continue;
    final effective = song.effectiveArtists;
    final albumArtists = song.albumArtists.isNotEmpty
        ? song.albumArtists
        : effective;
    result.add(
      _SongProjection(
        songIndex: i,
        id: song.id,
        name: song.name,
        effectiveArtistIds: [for (final a in effective) a.id],
        effectiveArtistNames: [for (final a in effective) a.name],
        albumId: song.albumId,
        albumName: song.albumName,
        albumArtist: song.albumArtist,
        albumArtistNames: [for (final a in albumArtists) a.name],
        playCount: song.userData.playCount,
        isFavorite: song.userData.isFavorite,
        rating: song.userData.rating,
      ),
    );
  }
  return result;
}

/// Precomputed local search index over the phone's copy of the library.
///
/// Deduplicates artists and albums and pre-normalises every title, artist and
/// album name once so searching does zero RegExp work and evaluates each unique
/// artist and album name at most once per query, producing the exact same
/// matches and order as [withLibraryMatches], [withLibraryArtists],
/// [withLibraryAlbums] and `closestName`.
class LibrarySearchIndex {
  LibrarySearchIndex._({
    required List<_IndexedText> artistTexts,
    required List<_IndexedText> albumTexts,
    required List<_IndexedSong> songs,
    required List<_IndexedArtist> artists,
    required List<_IndexedAlbum> albums,
    required List<_IndexedSuggestion> suggestions,
  }) : _artistTexts = artistTexts,
       _albumTexts = albumTexts,
       _songs = songs,
       _artists = artists,
       _albums = albums,
       _suggestions = suggestions;

  factory LibrarySearchIndex.build(List<LibraryItem> songs) =>
      LibrarySearchIndex._fromProjections(_projectSongs(songs));

  factory LibrarySearchIndex._fromProjections(List<_SongProjection> items) {
    final artistTexts = <_IndexedText>[];
    final artistTextByRaw = <String, int>{};
    int internArtistText(String raw) => artistTextByRaw.putIfAbsent(raw, () {
      final id = artistTexts.length;
      artistTexts.add(_IndexedText.from(raw));
      return id;
    });

    final albumTexts = <_IndexedText>[];
    final albumTextByRaw = <String, int>{};
    int internAlbumText(String raw) => albumTextByRaw.putIfAbsent(raw, () {
      final id = albumTexts.length;
      albumTexts.add(_IndexedText.from(raw));
      return id;
    });

    final indexedSongs = <_IndexedSong>[];
    final artistsByKeyAndId = <String, Map<String, _IndexedArtist>>{};
    final albumsById = <String, _IndexedAlbum>{};
    final suggestionSeen = <String>{};
    final suggestions = <_IndexedSuggestion>[];

    void addSuggestion(String raw) {
      if (!suggestionSeen.add(raw)) return;
      final trimmed = raw.trim();
      final lower = trimmed.toLowerCase();
      final words = lower.contains(' ')
          ? [
              for (final w in lower.split(_whitespace))
                if (w.length >= 4) w,
            ]
          : const <String>[];
      suggestions.add(
        _IndexedSuggestion(trimmed: trimmed, lower: lower, words: words),
      );
    }

    for (final song in items) {
      // Song artist names follow _artistNames(song): effectiveArtists, or
      // albumArtist when effectiveArtists is empty.
      final songArtistTextIds = <int>[];
      if (song.effectiveArtistNames.isNotEmpty) {
        for (final name in song.effectiveArtistNames) {
          songArtistTextIds.add(internArtistText(name));
          addSuggestion(name);
        }
      } else if (song.albumArtist != null && song.albumArtist!.isNotEmpty) {
        songArtistTextIds.add(internArtistText(song.albumArtist!));
      }

      final albumName = song.albumName;
      final albumTextId = albumName != null ? internAlbumText(albumName) : -1;
      if (albumName != null) addSuggestion(albumName);
      addSuggestion(song.name);

      indexedSongs.add(
        _IndexedSong(
          songIndex: song.songIndex,
          id: song.id,
          title: _IndexedText.from(song.name),
          artistTextIds: songArtistTextIds,
          albumTextId: albumTextId,
          playCount: song.playCount,
          isFavorite: song.isFavorite,
          rating: song.rating,
        ),
      );

      // Unique artists: track each artist ID separately per normalised name so
      // when duplicate artist IDs share a name (e.g. a 2-song stub vs the main
      // artist), we pick the ID with the most songs (then plays).
      for (var i = 0; i < song.effectiveArtistNames.length; i++) {
        final artistId = song.effectiveArtistIds[i];
        final artistName = song.effectiveArtistNames[i];
        if (artistId.isEmpty || artistName.isEmpty) continue;
        final artistKey = nameKey(artistName);
        if (artistKey.isEmpty) continue;
        final byId = artistsByKeyAndId.putIfAbsent(artistKey, () => {});
        final existing = byId[artistId];
        if (existing != null) {
          existing.plays += song.playCount;
          existing.songCount++;
        } else {
          byId[artistId] = _IndexedArtist(
            id: artistId,
            name: artistName,
            artistKey: artistKey,
            songIndex: song.songIndex,
            textId: internArtistText(artistName),
            plays: song.playCount,
          );
        }
      }

      // Unique albums (matching withLibraryAlbums semantics).
      final albumId = song.albumId;
      if (albumId != null &&
          albumId.isNotEmpty &&
          albumName != null &&
          albumName.isNotEmpty) {
        final existing = albumsById[albumId];
        if (existing != null) {
          existing.plays += song.playCount;
        } else {
          final albumArtistTextIds = <int>[];
          if (song.albumArtistNames.isNotEmpty) {
            for (final name in song.albumArtistNames) {
              albumArtistTextIds.add(internArtistText(name));
            }
          } else {
            final fallback =
                song.albumArtist ?? song.effectiveArtistNames.join(', ');
            if (fallback.isNotEmpty) {
              albumArtistTextIds.add(internArtistText(fallback));
            }
          }
          albumsById[albumId] = _IndexedAlbum(
            id: albumId,
            songIndex: song.songIndex,
            titleTextId: albumTextId,
            artistTextIds: albumArtistTextIds,
            plays: song.playCount,
          );
        }
      }
    }

    final artists = <_IndexedArtist>[];
    for (final byId in artistsByKeyAndId.values) {
      var best = byId.values.first;
      for (final candidate in byId.values.skip(1)) {
        if (candidate.songCount > best.songCount ||
            (candidate.songCount == best.songCount &&
                candidate.plays > best.plays)) {
          best = candidate;
        }
      }
      artists.add(best);
    }

    return LibrarySearchIndex._(
      artistTexts: artistTexts,
      albumTexts: albumTexts,
      songs: indexedSongs,
      artists: artists,
      albums: albumsById.values.toList(growable: false),
      suggestions: suggestions,
    );
  }

  final List<_IndexedText> _artistTexts;
  final List<_IndexedText> _albumTexts;
  final List<_IndexedSong> _songs;
  final List<_IndexedArtist> _artists;
  final List<_IndexedAlbum> _albums;
  final List<_IndexedSuggestion> _suggestions;

  /// Indices into the original `songs` list for songs matching [query] not
  /// already in [seenIds], sorted identically to [withLibraryMatches].
  List<int> matchSongIndices(
    Set<String> seenIds,
    String query, {
    int maxExtra = 100,
    double minRelevance = 0.30,
  }) {
    final key = searchKey(query);
    if (key.isEmpty || _songs.isEmpty) return const [];
    final compactQuery = key.replaceAll(' ', '');
    final wanted = key.split(' ');
    final multiWord = wanted.length > 1;

    // Score each unique artist and album name at most once.
    final artistScores = List<double>.filled(_artistTexts.length, 0);
    for (var i = 0; i < _artistTexts.length; i++) {
      artistScores[i] = _nameMatchIndexed(
        key,
        compactQuery,
        wanted,
        _artistTexts[i],
      );
    }
    final albumScores = List<double>.filled(_albumTexts.length, 0);
    for (var i = 0; i < _albumTexts.length; i++) {
      albumScores[i] = _nameMatchIndexed(
        key,
        compactQuery,
        wanted,
        _albumTexts[i],
      );
    }

    // For multi-word queries, precompute per-artist word match scores once.
    List<List<double>>? artistWordScores;
    if (multiWord) {
      artistWordScores = List<List<double>>.generate(_artistTexts.length, (i) {
        final words = _artistTexts[i].words;
        return [for (final w in wanted) wordMatch(w, words)];
      });
    }

    final extra = <({_IndexedSong song, double relevance})>[];
    for (final song in _songs) {
      if (seenIds.contains(song.id)) continue;
      var best = _nameMatchIndexed(key, compactQuery, wanted, song.title);
      if (best < 1) {
        for (final ai in song.artistTextIds) {
          final score = 0.6 * artistScores[ai];
          if (score > best) best = score;
        }
        if (song.albumTextId >= 0) {
          final score = 0.45 * albumScores[song.albumTextId];
          if (score > best) best = score;
        }
        if (multiWord) {
          final titleWords = song.title.words;
          var sum = 0.0;
          var matchedTitle = false;
          var matchedAll = true;
          for (var wi = 0; wi < wanted.length; wi++) {
            var qArtist = 0.0;
            for (final ai in song.artistTextIds) {
              final q = artistWordScores![ai][wi];
              if (q > qArtist) qArtist = q;
            }
            final qTitle = wordMatch(wanted[wi], titleWords);
            final inAll = qTitle > qArtist ? qTitle : qArtist;
            if (inAll <= 0) {
              matchedAll = false;
              break;
            }
            sum += inAll;
            if (qTitle > 0) matchedTitle = true;
          }
          if (matchedAll && matchedTitle) {
            final spread = 0.7 * (sum / wanted.length);
            if (spread > best) best = spread;
          }
        }
      }
      if (best >= minRelevance) {
        extra.add((song: song, relevance: best));
      }
    }
    if (extra.isEmpty) return const [];
    extra.sort((a, b) {
      final byRel = b.relevance.compareTo(a.relevance);
      if (byRel != 0) return byRel;
      final byPlays = b.song.playCount.compareTo(a.song.playCount);
      if (byPlays != 0) return byPlays;
      final byFav = (b.song.isFavorite ? 1 : 0) - (a.song.isFavorite ? 1 : 0);
      if (byFav != 0) return byFav;
      return b.song.rating.compareTo(a.song.rating);
    });
    return [for (final e in extra.take(maxExtra)) e.song.songIndex];
  }

  /// Matching artists not already in [seenNames]/[seenIds], sorted identically
  /// to [withLibraryArtists].
  List<ArtistIndexMatch> matchArtistRecords(
    Set<String> seenNames,
    Set<String> seenIds,
    String query, {
    int maxExtra = 30,
    double minMatch = 0.45,
  }) {
    final key = searchKey(query);
    if (key.isEmpty || _artists.isEmpty) return const [];
    final compactQuery = key.replaceAll(' ', '');
    final wanted = key.split(' ');
    final matches = <({_IndexedArtist artist, double match})>[];
    for (final artist in _artists) {
      if (seenNames.contains(artist.artistKey) || seenIds.contains(artist.id)) {
        continue;
      }
      final match = _nameMatchIndexed(
        key,
        compactQuery,
        wanted,
        _artistTexts[artist.textId],
      );
      if (match >= minMatch) {
        matches.add((artist: artist, match: match));
      }
    }
    if (matches.isEmpty) return const [];
    matches.sort((a, b) {
      final byMatch = b.match.compareTo(a.match);
      return byMatch != 0 ? byMatch : b.artist.plays.compareTo(a.artist.plays);
    });
    return [
      for (final e in matches.take(maxExtra))
        (id: e.artist.id, name: e.artist.name, songIndex: e.artist.songIndex),
    ];
  }

  /// First-song indices for matching albums not already in [seenIds], sorted
  /// identically to [withLibraryAlbums].
  List<int> matchAlbumSongIndices(
    Set<String> seenIds,
    String query, {
    int maxExtra = 40,
    double minRelevance = 0.30,
  }) {
    final key = searchKey(query);
    if (key.isEmpty || _albums.isEmpty) return const [];
    final compactQuery = key.replaceAll(' ', '');
    final wanted = key.split(' ');
    final multiWord = wanted.length > 1;

    final artistScores = List<double>.filled(_artistTexts.length, 0);
    for (var i = 0; i < _artistTexts.length; i++) {
      artistScores[i] = _nameMatchIndexed(
        key,
        compactQuery,
        wanted,
        _artistTexts[i],
      );
    }
    List<List<double>>? artistWordScores;
    if (multiWord) {
      artistWordScores = List<List<double>>.generate(_artistTexts.length, (i) {
        final words = _artistTexts[i].words;
        return [for (final w in wanted) wordMatch(w, words)];
      });
    }

    final matches = <({_IndexedAlbum album, double rel})>[];
    for (final album in _albums) {
      if (seenIds.contains(album.id)) continue;
      final titleText = _albumTexts[album.titleTextId];
      var best = _nameMatchIndexed(key, compactQuery, wanted, titleText);
      if (best < 1) {
        for (final ai in album.artistTextIds) {
          final score = 0.6 * artistScores[ai];
          if (score > best) best = score;
        }
        if (multiWord) {
          final titleWords = titleText.words;
          var sum = 0.0;
          var matchedTitle = false;
          var matchedAll = true;
          for (var wi = 0; wi < wanted.length; wi++) {
            var qArtist = 0.0;
            for (final ai in album.artistTextIds) {
              final q = artistWordScores![ai][wi];
              if (q > qArtist) qArtist = q;
            }
            final qTitle = wordMatch(wanted[wi], titleWords);
            final inAll = qTitle > qArtist ? qTitle : qArtist;
            if (inAll <= 0) {
              matchedAll = false;
              break;
            }
            sum += inAll;
            if (qTitle > 0) matchedTitle = true;
          }
          if (matchedAll && matchedTitle) {
            final spread = 0.7 * (sum / wanted.length);
            if (spread > best) best = spread;
          }
        }
      }
      if (best >= minRelevance) {
        matches.add((album: album, rel: best));
      }
    }
    if (matches.isEmpty) return const [];
    matches.sort((a, b) {
      final byRel = b.rel.compareTo(a.rel);
      return byRel != 0 ? byRel : b.album.plays.compareTo(a.album.plays);
    });
    return [for (final e in matches.take(maxExtra)) e.album.songIndex];
  }

  /// Closest library name to [query], identical to `closestName` over all
  /// artist, album and song names in the library.
  String? closestSuggestion(String query) {
    final wanted = query.trim().toLowerCase();
    if (wanted.length < 4 || _suggestions.isEmpty) return null;
    final allowed = (wanted.length / 4).floor().clamp(1, 3);
    String? best;
    var bestDistance = allowed + 1;
    String? wordBest;
    var wordBestDistance = allowed + 1;
    final checkWords = !wanted.contains(' ');
    for (final entry in _suggestions) {
      final candidate = entry.lower;
      if (candidate == wanted) continue;
      if ((candidate.length - wanted.length).abs() < bestDistance) {
        final distance = fuzzyEditDistance(wanted, candidate, bestDistance);
        if (distance < bestDistance) {
          bestDistance = distance;
          best = entry.trimmed;
          if (distance == 1) break;
        }
      }
      if (best == null && checkWords && entry.words.isNotEmpty) {
        for (final word in entry.words) {
          if (word == wanted) continue;
          if ((word.length - wanted.length).abs() >= wordBestDistance) continue;
          final distance = fuzzyEditDistance(wanted, word, wordBestDistance);
          if (distance < wordBestDistance) {
            wordBestDistance = distance;
            wordBest = entry.trimmed;
          }
        }
      }
    }
    return best ?? wordBest;
  }
}

/// Runs [LibrarySearchIndex] queries off the UI thread for large libraries,
/// while keeping small lists synchronous/in-process so tests stay fast and
/// deterministic.
class LibrarySearchEngine {
  LibrarySearchEngine(
    this._songs, {
    int isolateThreshold = 200,
    bool? useIsolate,
  }) : _useIsolate =
           useIsolate ??
           (!Platform.environment.containsKey('FLUTTER_TEST') &&
               _songs.length >= isolateThreshold);

  final List<LibraryItem> _songs;
  final bool _useIsolate;

  LibrarySearchIndex? _localIndex;
  Future<_SearchWorker>? _workerFuture;
  var _disposed = false;

  bool get usesIsolate => _useIsolate;

  Future<_SearchWorker> _worker() =>
      _workerFuture ??= _SearchWorker.spawn(_projectSongs(_songs));

  LibrarySearchIndex _local() =>
      _localIndex ??= LibrarySearchIndex.build(_songs);

  String? closestSuggestionSync(String query) {
    if (_songs.isEmpty || query.trim().length < 4) return null;
    return _local().closestSuggestion(query);
  }

  Future<List<LibraryItem>> matchSongs(
    List<LibraryItem> found,
    String query, {
    int maxExtra = 100,
    double minRelevance = 0.30,
  }) async {
    if (_songs.isEmpty || query.trim().isEmpty) return found;
    final seenIds = {for (final song in found) song.id};
    final List<int> indices;
    if (_useIsolate && !_disposed) {
      try {
        final worker = await _worker();
        if (_disposed) return found;
        indices = await worker.matchSongs(
          seenIds,
          query,
          maxExtra: maxExtra,
          minRelevance: minRelevance,
        );
      } on _WorkerDisposedException {
        return found;
      }
    } else {
      indices = _local().matchSongIndices(
        seenIds,
        query,
        maxExtra: maxExtra,
        minRelevance: minRelevance,
      );
    }
    if (indices.isEmpty) return found;
    return [...found, for (final i in indices) _songs[i]];
  }

  Future<List<LibraryItem>> matchArtists(
    List<LibraryItem> found,
    String query, {
    int maxExtra = 30,
    double minMatch = 0.45,
  }) async {
    if (_songs.isEmpty || query.trim().isEmpty) return found;
    final seenNames = {for (final artist in found) nameKey(artist.name)};
    final seenIds = {for (final artist in found) artist.id};
    final List<ArtistIndexMatch> matches;
    if (_useIsolate && !_disposed) {
      try {
        final worker = await _worker();
        if (_disposed) return found;
        matches = await worker.matchArtists(
          seenNames,
          seenIds,
          query,
          maxExtra: maxExtra,
          minMatch: minMatch,
        );
      } on _WorkerDisposedException {
        return found;
      }
    } else {
      matches = _local().matchArtistRecords(
        seenNames,
        seenIds,
        query,
        maxExtra: maxExtra,
        minMatch: minMatch,
      );
    }
    if (matches.isEmpty) return found;
    return [
      ...found,
      for (final m in matches)
        LibraryItem(
          id: m.id,
          name: m.name,
          kind: ItemKind.artist,
          images: _songs[m.songIndex].images,
        ),
    ];
  }

  Future<List<LibraryItem>> matchAlbums(
    List<LibraryItem> found,
    String query, {
    int maxExtra = 40,
    double minRelevance = 0.30,
  }) async {
    if (_songs.isEmpty || query.trim().isEmpty) return found;
    final seenIds = {for (final album in found) album.id};
    final List<int> indices;
    if (_useIsolate && !_disposed) {
      try {
        final worker = await _worker();
        if (_disposed) return found;
        indices = await worker.matchAlbums(
          seenIds,
          query,
          maxExtra: maxExtra,
          minRelevance: minRelevance,
        );
      } on _WorkerDisposedException {
        return found;
      }
    } else {
      indices = _local().matchAlbumSongIndices(
        seenIds,
        query,
        maxExtra: maxExtra,
        minRelevance: minRelevance,
      );
    }
    if (indices.isEmpty) return found;
    return [
      ...found,
      for (final i in indices) _albumFromSong(_songs[i]),
    ];
  }

  Future<String?> closestSuggestion(String query) async {
    if (_songs.isEmpty || query.trim().length < 4) return null;
    if (_useIsolate && !_disposed) {
      try {
        final worker = await _worker();
        if (_disposed) return null;
        return await worker.closestSuggestion(query);
      } on _WorkerDisposedException {
        return null;
      }
    }
    return _local().closestSuggestion(query);
  }

  static LibraryItem _albumFromSong(LibraryItem song) => LibraryItem(
    id: song.albumId!,
    name: song.albumName!,
    kind: ItemKind.album,
    albumArtist: song.albumArtist ?? song.artistLabel,
    albumArtists: song.albumArtists.isNotEmpty
        ? song.albumArtists
        : song.effectiveArtists,
    genres: song.genres,
    productionYear: song.productionYear,
    images: song.images,
  );

  void dispose() {
    _disposed = true;
    final future = _workerFuture;
    _workerFuture = null;
    if (future != null) {
      unawaited(future.then((worker) => worker.dispose(), onError: (_) {}));
    }
  }
}

class _WorkerDisposedException implements Exception {
  const _WorkerDisposedException();
}

class _SearchWorker {
  _SearchWorker._(this._isolate, this._sendPort, this._receivePort) {
    _receivePort.listen(_onMessage);
  }

  final Isolate _isolate;
  final SendPort _sendPort;
  final ReceivePort _receivePort;
  final Map<int, Completer<Object?>> _pending = {};
  var _nextId = 1;
  var _disposed = false;

  static Future<_SearchWorker> spawn(List<_SongProjection> projections) async {
    final handshake = ReceivePort();
    final isolate = await Isolate.spawn(
      _workerEntry,
      (handshake.sendPort, projections),
      debugName: 'rondo-library-search',
    );
    final sendPort = await handshake.first as SendPort;
    handshake.close();
    final responses = ReceivePort();
    sendPort.send(responses.sendPort);
    return _SearchWorker._(isolate, sendPort, responses);
  }

  void _onMessage(Object? message) {
    if (message is! (int, Object?)) return;
    final (id, payload) = message;
    final completer = _pending.remove(id);
    completer?.complete(payload);
  }

  Future<T> _call<T>(Object request) {
    if (_disposed) {
      return Future<T>.error(const _WorkerDisposedException());
    }
    final id = _nextId++;
    final completer = Completer<Object?>();
    _pending[id] = completer;
    _sendPort.send((id, request));
    return completer.future.then((value) => value as T);
  }

  Future<List<int>> matchSongs(
    Set<String> seenIds,
    String query, {
    required int maxExtra,
    required double minRelevance,
  }) => _call<List<int>>(
    ('songs', seenIds, query, maxExtra, minRelevance),
  );

  Future<List<ArtistIndexMatch>> matchArtists(
    Set<String> seenNames,
    Set<String> seenIds,
    String query, {
    required int maxExtra,
    required double minMatch,
  }) => _call<List<ArtistIndexMatch>>(
    ('artists', seenNames, seenIds, query, maxExtra, minMatch),
  );

  Future<List<int>> matchAlbums(
    Set<String> seenIds,
    String query, {
    required int maxExtra,
    required double minRelevance,
  }) => _call<List<int>>(
    ('albums', seenIds, query, maxExtra, minRelevance),
  );

  Future<String?> closestSuggestion(String query) =>
      _call<String?>(('suggest', query));

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final completer in _pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(const _WorkerDisposedException());
      }
    }
    _pending.clear();
    _sendPort.send(null);
    _receivePort.close();
    _isolate.kill(priority: Isolate.immediate);
  }
}

void _workerEntry((SendPort, List<_SongProjection>) init) {
  final (handshakePort, projections) = init;
  final inbox = ReceivePort();
  handshakePort.send(inbox.sendPort);

  SendPort? replyPort;
  final index = LibrarySearchIndex._fromProjections(projections);

  inbox.listen((message) {
    if (message is SendPort) {
      replyPort = message;
      return;
    }
    if (message == null) {
      inbox.close();
      return;
    }
    if (message is! (int, Object) || replyPort == null) return;
    final (id, request) = message;
    final result = switch (request) {
      (
        'songs',
        final Set<String> seenIds,
        final String query,
        final int maxExtra,
        final double minRelevance,
      ) =>
        index.matchSongIndices(
          seenIds,
          query,
          maxExtra: maxExtra,
          minRelevance: minRelevance,
        ),
      (
        'artists',
        final Set<String> seenNames,
        final Set<String> seenIds,
        final String query,
        final int maxExtra,
        final double minMatch,
      ) =>
        index.matchArtistRecords(
          seenNames,
          seenIds,
          query,
          maxExtra: maxExtra,
          minMatch: minMatch,
        ),
      (
        'albums',
        final Set<String> seenIds,
        final String query,
        final int maxExtra,
        final double minRelevance,
      ) =>
        index.matchAlbumSongIndices(
          seenIds,
          query,
          maxExtra: maxExtra,
          minRelevance: minRelevance,
        ),
      ('suggest', final String query) => index.closestSuggestion(query),
      _ => null,
    };
    replyPort!.send((id, result));
  });
}
