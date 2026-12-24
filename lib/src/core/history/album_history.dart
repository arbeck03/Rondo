import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// One song played, with the time in the device's time zone. [elsewhere] when
/// only ListenBrainz knows about it, not the history on this device.
typedef PlayedSong = ({LibraryItem song, DateTime at, bool elsewhere});

/// An album of the library with its songs in album order.
@immutable
class HistoryAlbum {
  const HistoryAlbum({required this.item, required this.songs});

  final LibraryItem item;
  final List<LibraryItem> songs;

  String get id => item.id;
  int get length => songs.length;
  int? get year => item.productionYear;
  String get artist => item.albumArtist ?? item.artistLabel;
  String get artistKey => nameKey(firstCredit(artist));

  /// How far into the album [songId] is, from 1; 0 when it isn't on it.
  int positionOf(String songId) =>
      songs.indexWhere((song) => song.id == songId) + 1;
}

/// The songs of one album played without a long break.
@immutable
class Sitting {
  const Sitting({required this.album, required this.plays});

  /// Null when the album is no longer in the library.
  final HistoryAlbum? album;

  /// Oldest first, never empty.
  final List<PlayedSong> plays;

  DateTime get start => plays.first.at;
  DateTime get end => plays.last.at;
  int get different => {for (final play in plays) play.song.id}.length;

  Duration get length =>
      plays.fold(Duration.zero, (sum, play) => sum + play.song.duration);

  /// At least half of the album in one sitting counts as playing it.
  bool get isAlbumPlay {
    final songs = album?.length ?? 0;
    return songs > 0 && different * 2 >= songs;
  }

  /// All of it came in through ListenBrainz.
  bool get isElsewhere => plays.every((play) => play.elsewhere);

  bool get isWhole => album != null && different >= album!.length;

  /// How often the album went round: 2 when it was started over.
  int get rounds {
    final songs = album?.length ?? 0;
    if (songs == 0) return 1;
    final times = plays.length ~/ songs;
    return times < 1 ? 1 : times;
  }
}

/// A break this long starts a new sitting.
const sittingBreak = Duration(minutes: 60);

/// The albums of [songs], by id.
Map<String, HistoryAlbum> albumsOf(Iterable<LibraryItem> songs) {
  final byAlbum = <String, List<LibraryItem>>{};
  for (final song in songs) {
    final id = song.albumId;
    if (song.kind != ItemKind.song || song.isRadioStream) continue;
    if (id == null || id.isEmpty) continue;
    (byAlbum[id] ??= []).add(song);
  }
  return {
    for (final MapEntry(key: id, value: songs) in byAlbum.entries)
      id: HistoryAlbum(
        item: albumOfSong(songs.first),
        songs: songs..sort(LibraryItem.compareAlbumOrder),
      ),
  };
}

/// The album [song] is from, as much of it as the song knows.
LibraryItem albumOfSong(LibraryItem song) => LibraryItem(
  id: song.albumId ?? '',
  name: song.albumName ?? '',
  kind: ItemKind.album,
  albumArtist: song.albumArtist ?? song.artistLabel,
  albumArtists: song.albumArtists.isNotEmpty ? song.albumArtists : song.artists,
  genres: song.genres,
  productionYear: song.productionYear,
  images: song.images,
);

/// [plays] in sittings per album, by when they started. Songs without an
/// album stand on their own.
List<Sitting> sittingsOf(
  Iterable<PlayedSong> plays,
  Map<String, HistoryAlbum> albums,
) {
  final sorted = [...plays]..sort((a, b) => a.at.compareTo(b.at));
  final done = <Sitting>[];
  final open = <String, List<PlayedSong>>{};
  void close(String key) {
    final songs = open.remove(key)!;
    done.add(
      Sitting(album: albums[songs.first.song.albumId ?? ''], plays: songs),
    );
  }

  for (final play in sorted) {
    final albumId = play.song.albumId ?? '';
    final key = albumId.isEmpty ? 'song:${play.song.id}' : albumId;
    if (open[key] case final songs?
        when play.at.difference(songs.last.at) > sittingBreak) {
      close(key);
    }
    (open[key] ??= []).add(play);
  }
  open.keys.toList().forEach(close);
  return done..sort((a, b) => a.start.compareTo(b.start));
}
