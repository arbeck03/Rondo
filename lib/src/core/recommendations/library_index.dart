import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// A song named by another service: ListenBrainz listens and playlists.
typedef NamedTrack = ({String artist, String title, String? recordingMbid});

/// The library's songs, indexed for recommendations: by id, by artist, and
/// by artist + title so listens from ListenBrainz can be matched to songs.
class LibraryIndex {
  LibraryIndex(Iterable<LibraryItem> songs) {
    final kept = <LibraryItem>[];
    for (final song in songs) {
      if (song.kind != ItemKind.song || song.isRadioStream) continue;
      if (byId.containsKey(song.id)) continue;
      byId[song.id] = song;
      kept.add(song);
      for (final artist in _artistNamesOf(song)) {
        if (!_combined.hasMatch(artist)) _soloArtists.add(nameKey(artist));
      }
    }
    for (final song in kept) {
      final keys = artistKeys(song);
      if (keys.isNotEmpty) {
        (byArtist[keys.first] ??= []).add(song);
        artistNames.putIfAbsent(keys.first, () => _mainName(song));
      }
      final title = titleKey(song.name);
      if (title.isNotEmpty) {
        for (final key in {
          ...keys,
          nameKey(song.artistLabel),
          for (final raw in _artistNamesOf(song)) nameKey(raw),
        }) {
          if (key.isEmpty) continue;
          _byArtistTitle.putIfAbsent('$key|$title', () => song.id);
        }
      }
      if (recordingMbidOf(song) case final mbid?) {
        _byMbid.putIfAbsent(mbid, () => song.id);
      }
      if (familyOf(song) case final family? when family != GenreFamily.other) {
        final counts = _familyCounts[keys.firstOrNull ?? ''] ??= {};
        counts[family] = (counts[family] ?? 0) + 1;
      }
    }
    for (final MapEntry(key: artist, value: counts) in _familyCounts.entries) {
      final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
      _artistFamily[artist] = top.key;
    }
  }

  final Map<String, LibraryItem> byId = {};

  /// Songs by their main artist's name key.
  final Map<String, List<LibraryItem>> byArtist = {};

  /// Display names by artist name key.
  final Map<String, String> artistNames = {};

  final Map<String, String> _byArtistTitle = {};
  final Map<String, String> _byMbid = {};
  final Map<String, Map<GenreFamily, int>> _familyCounts = {};
  final Map<String, GenreFamily> _artistFamily = {};

  /// Separators of credits tagged as one artist: "A, B", "A & B",
  /// "A feat. B", "A x B".
  static final _combined = RegExp(
    r'\s*(?:,|&|;|/|\bfeat\.?|\bft\.?|\bfeaturing|\bx\b|\bvs\.?|\bwith)\s+',
    caseSensitive: false,
  );

  /// Artist names (keys) that appear on their own somewhere in the library.
  final Set<String> _soloArtists = {};
  final Map<String, List<String>> _artistKeys = {};

  static List<String> _artistNamesOf(LibraryItem song) {
    final artists = song.effectiveArtists;
    if (artists.isNotEmpty) return [for (final a in artists) a.name];
    final album = song.albumArtist;
    return album == null || album.isEmpty ? const [] : [album];
  }

  /// The parts of a credit tagged as one artist, when it starts with an
  /// artist the library also has on their own ("Слава КПСС, Aux" →
  /// "Слава КПСС", "Aux"); otherwise the name as it is, so "Earth, Wind &
  /// Fire" stays one band.
  List<String> splitCredit(String name) {
    if (!_combined.hasMatch(name)) return [name];
    final parts = [
      for (final part in name.split(_combined))
        if (part.trim().isNotEmpty) part.trim(),
    ];
    if (parts.length < 2 || !_soloArtists.contains(nameKey(parts.first))) {
      return [name];
    }
    return parts;
  }

  /// The song's artists as name keys, main artist first, with combined
  /// credits split.
  List<String> artistKeys(LibraryItem song) => _artistKeys[song.id] ??= [
    ...{
      for (final name in _artistNamesOf(song))
        for (final part in splitCredit(name))
          if (nameKey(part) case final key when key.isNotEmpty) key,
    },
  ];

  String? mainArtistKey(LibraryItem song) => artistKeys(song).firstOrNull;

  String _mainName(LibraryItem song) {
    final names = _artistNamesOf(song);
    return names.isEmpty ? '' : splitCredit(names.first).first;
  }

  int get length => byId.length;
  Iterable<LibraryItem> get songs => byId.values;

  /// The song's own genre family, else the one most of its artist's songs
  /// have.
  GenreFamily? familyFor(LibraryItem song) {
    final own = familyOf(song);
    if (own != null && own != GenreFamily.other) return own;
    final artist = mainArtistKey(song);
    return (artist == null ? null : _artistFamily[artist]) ?? own;
  }

  GenreFamily? familyOfArtist(String artistKey) => _artistFamily[artistKey];

  /// The library song a track named elsewhere is, if any.
  String? match(NamedTrack track) {
    if (track.recordingMbid case final mbid?) {
      if (_byMbid[mbid.toLowerCase()] case final id?) return id;
    }
    final title = titleKey(track.title);
    if (title.isEmpty) return null;
    return _byArtistTitle['${nameKey(track.artist)}|$title'];
  }

  /// The library song a ListenBrainz listen was, if any.
  String? matchListen(HistoryListen listen) {
    final title = listen.trackName;
    if (title == null) return null;
    final names = [
      ?listen.artistCredit,
      for (final a in listen.artists) a.name,
    ];
    for (final (i, name) in names.indexed) {
      final id = match((
        artist: name,
        title: title,
        recordingMbid: i == 0 ? listen.recordingMbid : null,
      ));
      if (id != null) return id;
    }
    return null;
  }
}
