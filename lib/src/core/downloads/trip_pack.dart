import 'dart:math' as math;

import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// What a trip is called, by how long it is.
enum TripKind {
  train(Duration(hours: 2)),
  flight(Duration(hours: 9)),
  weekend(Duration(hours: 40)),
  longer(Duration(days: 4));

  const TripKind(this.away);

  /// How long somebody is gone at least: only then "home again" is true.
  final Duration away;

  /// The hours the button sets on the ring.
  int get hours => switch (this) {
    train => 2,
    flight => 9,
    weekend => 16,
    longer => 24,
  };

  static TripKind of(int hours) => switch (hours) {
    <= 4 => train,
    <= 12 => flight,
    < 24 => weekend,
    _ => longer,
  };
}

/// An album for the bag, with what it takes on the phone.
typedef PackedAlbum = ({
  LibraryItem album,
  Duration length,
  int bytes,
  int songs,
});

class PackPlan {
  const PackPlan(this.albums, {required this.enough});

  final List<PackedAlbum> albums;

  /// Whether they last as long as the trip.
  final bool enough;

  int get bytes => albums.fold(0, (sum, album) => sum + album.bytes);

  Duration get length =>
      albums.fold(Duration.zero, (sum, album) => sum + album.length);
}

/// Fills the bag for [need]: first what is half heard, then in turns what is
/// due back and what was never played. Nothing twice, and nothing that is on
/// the phone already ([onPhone]).
PackPlan planPack({
  required Duration need,
  required int Function(LibraryItem song) bytesOf,
  Iterable<HistoryAlbum> middle = const [],
  Iterable<HistoryAlbum> due = const [],
  Iterable<HistoryAlbum> unplayed = const [],
  Set<String> onPhone = const {},
}) {
  final seen = {...onPhone};
  final albums = <PackedAlbum>[];
  var length = Duration.zero;
  final second = due.toList();
  final third = unplayed.toList();
  final order = [
    ...middle,
    for (var i = 0; i < math.max(second.length, third.length); i++) ...[
      if (i < second.length) second[i],
      if (i < third.length) third[i],
    ],
  ];
  for (final album in order) {
    if (length >= need) break;
    final lasts = album.songs.fold(
      Duration.zero,
      (sum, song) => sum + song.duration,
    );
    if (lasts == Duration.zero || !seen.add(album.id)) continue;
    albums.add((
      album: album.item,
      length: lasts,
      bytes: album.songs.fold(0, (sum, song) => sum + bytesOf(song)),
      songs: album.songs.length,
    ));
    length += lasts;
  }
  return PackPlan(albums, enough: length >= need);
}

/// What [song] takes on the phone when saved in at most [maxBitRate] bits per
/// second (null: the file as it is).
int savedBytesOf(LibraryItem song, {int? maxBitRate}) {
  final source = song.audioSources.firstOrNull;
  final seconds = song.duration.inMilliseconds / 1000;
  final rate = source?.bitRate;
  final original =
      source?.size ??
      // A file that says nothing about itself: a usual MP3.
      (seconds * (rate == null || rate == 0 ? 320000 : rate) / 8).round();
  if (maxBitRate == null) return original;
  return math.min(original, (seconds * maxBitRate / 8).round());
}
