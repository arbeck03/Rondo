import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// A part of the ring: when it starts and how long the music was.
typedef RingPart = ({DateTime start, Duration length, LibraryItem song});

/// An album and how often it was played.
typedef AlbumCount = ({
  LibraryItem album,
  int listens,
  int songs,
  bool alwaysEvening,
});

/// What was played in a stretch of time, from the play history on this
/// phone. Hours are the lengths of the played songs added up.
@immutable
class ListeningJournal {
  ListeningJournal({
    required this.from,
    required this.to,
    required Iterable<PlayedSong> plays,
    required this.albums,
  }) : plays = [
         for (final play in plays)
           if (!play.at.isBefore(from) && play.at.isBefore(to)) play,
       ]..sort((a, b) => a.at.compareTo(b.at));

  final DateTime from;
  final DateTime to;
  final List<PlayedSong> plays;
  final Map<String, HistoryAlbum> albums;

  late final List<Sitting> sittings = sittingsOf(plays, albums);

  Duration get length =>
      plays.fold(Duration.zero, (sum, play) => sum + play.song.duration);

  int get albumCount => {
    for (final play in plays)
      if (play.song.albumId case final id? when id.isNotEmpty) id,
  }.length;

  /// The songs after each other, for a day's ring; neighbours of one album
  /// become one part.
  List<RingPart> get parts {
    final result = <RingPart>[];
    for (final play in plays) {
      if (result.lastOrNull case final last?
          when last.song.albumId == play.song.albumId &&
              play.at.difference(last.start.add(last.length)) <
                  const Duration(minutes: 10)) {
        final until = play.at.add(play.song.duration).difference(last.start);
        result.last = (
          start: last.start,
          length: until > last.length ? until : last.length,
          song: last.song,
        );
        continue;
      }
      result.add((start: play.at, length: play.song.duration, song: play.song));
    }
    return result;
  }

  /// The albums by how often they were played, then by songs.
  late final List<AlbumCount> topAlbums = () {
    final listens = <String, List<Sitting>>{};
    final songs = <String, int>{};
    for (final sitting in sittings) {
      final id = sitting.plays.first.song.albumId ?? '';
      if (id.isEmpty) continue;
      songs[id] = (songs[id] ?? 0) + sitting.plays.length;
      if (sitting.isAlbumPlay) (listens[id] ??= []).add(sitting);
    }
    final ids = songs.keys.toList()
      ..sort((a, b) {
        final byListens = (listens[b]?.length ?? 0).compareTo(
          listens[a]?.length ?? 0,
        );
        return byListens != 0 ? byListens : songs[b]!.compareTo(songs[a]!);
      });
    return [
      for (final id in ids)
        (
          album:
              albums[id]?.item ??
              albumOfSong(plays.firstWhere((p) => p.song.albumId == id).song),
          listens: listens[id]?.length ?? 0,
          songs: songs[id]!,
          alwaysEvening:
              (listens[id]?.length ?? 0) >= 3 &&
              listens[id]!.every((s) => s.start.hour >= 18),
        ),
    ];
  }();

  /// The same for a shorter time inside this one.
  ListeningJournal between(DateTime from, DateTime to) => ListeningJournal(
    from: from,
    to: to,
    plays: plays,
    albums: albums,
  );

  /// One journal per day or, for a year, per month.
  List<ListeningJournal> get days => [
    for (
      var day = from;
      day.isBefore(to);
      day = DateTime(day.year, day.month, day.day + 1)
    )
      between(day, DateTime(day.year, day.month, day.day + 1)),
  ];

  List<ListeningJournal> get months => [
    for (var month = 1; month <= 12; month++)
      between(DateTime(from.year, month), DateTime(from.year, month + 1)),
  ];
}

enum JournalSpan {
  day,
  week,
  month;

  /// The stretch around [day]; weeks start on [firstWeekday] (1 = Monday).
  (DateTime, DateTime) around(DateTime day, {int firstWeekday = 1}) {
    switch (this) {
      case JournalSpan.day:
        return (
          DateTime(day.year, day.month, day.day),
          DateTime(day.year, day.month, day.day + 1),
        );
      case JournalSpan.week:
        final back = (day.weekday - firstWeekday + 7) % 7;
        return (
          DateTime(day.year, day.month, day.day - back),
          DateTime(day.year, day.month, day.day - back + 7),
        );
      case JournalSpan.month:
        return (
          DateTime(day.year, day.month),
          DateTime(day.year, day.month + 1),
        );
    }
  }
}
