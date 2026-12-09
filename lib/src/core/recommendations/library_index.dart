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
    for (final song in songs) {
      if (song.kind != ItemKind.song || song.isRadioStream) continue;
      if (byId.containsKey(song.id)) continue;
      byId[song.id] = song;
      final keys = artistKeysOf(song);
      if (keys.isNotEmpty) {
        (byArtist[keys.first] ??= []).add(song);
        artistNames.putIfAbsent(keys.first, () => mainArtistNameOf(song));
      }
      final title = titleKey(song.name);
      if (title.isNotEmpty) {
        for (final key in {...keys, nameKey(song.artistLabel)}) {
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

  int get length => byId.length;
  Iterable<LibraryItem> get songs => byId.values;

  /// The song's own genre family, else the one most of its artist's songs
  /// have.
  GenreFamily? familyFor(LibraryItem song) {
    final own = familyOf(song);
    if (own != null && own != GenreFamily.other) return own;
    final artist = mainArtistKeyOf(song);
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
