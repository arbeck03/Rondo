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
      if (keyOf(song) case final key?) (_idsByKey[key] ??= []).add(song.id);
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
  final Map<String, List<String>> _idsByKey = {};
  final Map<String, String?> _keys = {};
  final Map<String, Map<String, double>> _artistStyles = {};
  final Map<String, Map<String, double>> _styles = {};
  final Map<String, String> _byMbid = {};
  final Map<String, Map<GenreFamily, int>> _familyCounts = {};
  final Map<String, GenreFamily> _artistFamily = {};

  static RegExp get _combined => creditSeparators;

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

  // -------------------------------------------------------------------------
  // Track keys.

  /// The song's [trackKey]; works for songs outside the library too.
  String? keyOf(LibraryItem song) => _keys.putIfAbsent(song.id, () {
    final names = _artistNamesOf(song);
    return trackKey(names.isEmpty ? '' : names.first, song.name);
  });

  /// The library songs with [key]: usually one, more for copies of a song
  /// on several albums.
  List<String> idsOfKey(String key) => _idsByKey[key] ?? const [];

  LibraryItem? songOfKey(String key) {
    final ids = _idsByKey[key];
    return ids == null ? null : byId[ids.first];
  }

  /// Keys of songs in the library.
  Iterable<String> get keys => _idsByKey.keys;

  /// The key a ListenBrainz listen counts under: the library song's when
  /// it matches one, else the listen's own.
  String? keyForListen(HistoryListen listen) {
    if (matchListen(listen) case final id?) return keyOf(byId[id]!);
    final title = listen.trackName;
    if (title == null) return null;
    final artist =
        listen.artistCredit ?? listen.artists.firstOrNull?.name ?? '';
    return trackKey(artist, title);
  }

  /// The key a track named elsewhere counts under.
  String? keyForNamed(NamedTrack track) {
    if (match(track) case final id?) return keyOf(byId[id]!);
    return trackKey(track.artist, track.title);
  }

  /// The song with [key]: the library's copy, else a stand-in that carries
  /// only the (reduced) artist and title, enough to compare it with others.
  LibraryItem itemForKey(String key) =>
      songOfKey(key) ??
      LibraryItem(
        id: 'key:$key',
        name: titleOfKey(key),
        kind: ItemKind.song,
        artists: [ArtistRef(id: '', name: artistOfKey(key))],
      );

  /// The artist keys a song counted under [key] belongs to.
  List<String> artistKeysOfKey(String key) {
    final song = songOfKey(key);
    return song == null ? [artistOfKey(key)] : artistKeys(song);
  }

  // -------------------------------------------------------------------------
  // Style: genre words, for songs and artists.

  /// The genre words of an artist's library songs, as shares of them.
  Map<String, double> artistStyle(String artistKey) =>
      _artistStyles.putIfAbsent(artistKey, () {
        final songs = byArtist[artistKey];
        if (songs == null || songs.isEmpty) return const {};
        final sum = <String, double>{};
        for (final song in songs) {
          for (final MapEntry(:key, :value) in genreTokens(
            song.genres,
          ).entries) {
            sum[key] = (sum[key] ?? 0) + value;
          }
        }
        return {
          for (final MapEntry(:key, :value) in sum.entries)
            key: value / songs.length,
        };
      });

  /// The song's own genre words, with half the weight of its main artist's
  /// usual ones, so an untagged song still has a style.
  Map<String, double> styleOf(LibraryItem song) =>
      _styles.putIfAbsent(song.id, () {
        final style = {...genreTokens(song.genres)};
        final artist = mainArtistKey(song);
        if (artist != null) {
          for (final MapEntry(:key, :value) in artistStyle(artist).entries) {
            style[key] = (style[key] ?? 0) + 0.5 * value;
          }
        }
        return style;
      });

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
