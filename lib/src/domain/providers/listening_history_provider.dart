import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Everything known to be played, with the albums of the library.
@immutable
class ListeningHistory {
  const ListeningHistory({this.plays = const [], this.albums = const {}});

  /// Oldest first, in the device's time zone.
  final List<PlayedSong> plays;
  final Map<String, HistoryAlbum> albums;

  DateTime? get since => plays.firstOrNull?.at;

  ListeningJournal journal(DateTime from, DateTime to) => ListeningJournal(
    from: from,
    to: to,
    plays: plays,
    albums: albums,
  );
}

/// The songs of the library: by album, and by artist and title.
@immutable
class _Library {
  const _Library(this.albums, this.index);

  final Map<String, HistoryAlbum> albums;
  final LibraryIndex index;
}

final _libraryProvider = FutureProvider<_Library>((ref) async {
  var songs = const <LibraryItem>[];
  try {
    songs = await ref.watch(librarySongsProvider.future);
  } on Object catch (error) {
    debugPrint('[History] library unavailable: $error');
  }
  return _Library(albumsOf(songs), LibraryIndex(songs));
});

/// The albums of the library with their songs, by id.
final libraryAlbumsProvider = FutureProvider<Map<String, HistoryAlbum>>(
  (ref) async => (await ref.watch(_libraryProvider.future)).albums,
);

class ListeningHistoryNotifier extends AsyncNotifier<ListeningHistory> {
  /// Copies of played songs that are no longer in the library, read once.
  final Map<String, LibraryItem> _gone = {};

  @override
  Future<ListeningHistory> build() async {
    ref.watch(playHistoryChangedProvider);
    final database = ref.watch(playHistoryDatabaseProvider);
    final library = await ref.watch(_libraryProvider.future);
    final byId = library.index.byId;
    final rows = await database.playsSince(
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
    final missing = {
      for (final row in rows)
        if (!byId.containsKey(row.songId) && !_gone.containsKey(row.songId))
          row.songId,
    }.toList();
    for (var start = 0; start < missing.length; start += 400) {
      final found = await database.playedSongsByIds(
        missing.sublist(start, math.min(missing.length, start + 400)),
      );
      // A replaced file gets a new id: its plays belong to the song that is
      // there now.
      for (final MapEntry(key: id, value: song) in found.entries) {
        final key = library.index.keyOf(song);
        _gone[id] = (key == null ? null : library.index.songOfKey(key)) ?? song;
      }
    }
    return ListeningHistory(
      albums: library.albums,
      plays: [
        for (final row in rows)
          if (byId[row.songId] ?? _gone[row.songId] case final song?)
            (song: song, at: row.playedAt.toLocal(), elsewhere: false),
      ]..sort((a, b) => a.at.compareTo(b.at)),
    );
  }
}

/// What was played on this device.
final listeningHistoryProvider =
    AsyncNotifierProvider<ListeningHistoryNotifier, ListeningHistory>(
      ListeningHistoryNotifier.new,
    );

/// What ListenBrainz knows since the start of a year; empty without an
/// account.
final AutoDisposeFutureProviderFamily<List<PlayedSong>, int>
listenBrainzPlaysProvider = FutureProvider.autoDispose
    .family<List<PlayedSong>, int>((ref, year) async {
      final history = ref.watch(listenHistoryProvider);
      if (history == null || ref.watch(isOfflineProvider)) return const [];
      final library = await ref.watch(_libraryProvider.future);
      final listens = await history.since(DateTime(year).toUtc());
      final link = ref.keepAlive();
      final timer = Timer(const Duration(minutes: 10), link.close);
      ref.onDispose(timer.cancel);
      return playedElsewhere(library.index, listens);
    });

/// [listens] as plays: of the library's song where there is one, else of a
/// stand-in with what ListenBrainz knows about it.
List<PlayedSong> playedElsewhere(
  LibraryIndex library,
  List<HistoryListen> listens,
) {
  final lengths = [for (final listen in listens) ?listen.duration]..sort();
  final usual = lengths.isEmpty
      ? typicalTrackLength
      : lengths[lengths.length ~/ 2];
  return [
    for (final listen in listens)
      if (library.keyForListen(listen) case final key?)
        (
          song: library.songOfKey(key) ?? _standIn(key, listen, usual),
          at: DateTime.fromMillisecondsSinceEpoch(listen.listenedAt * 1000),
          elsewhere: true,
        ),
  ];
}

LibraryItem _standIn(String key, HistoryListen listen, Duration usual) {
  final artist = listen.artistCredit ?? listen.artists.first.name;
  final album = listen.albumName;
  return LibraryItem(
    id: 'listen:$key',
    name: listen.trackName ?? '',
    kind: ItemKind.song,
    artists: [
      for (final artist in listen.artists) ArtistRef(id: '', name: artist.name),
    ],
    albumId: album == null ? null : 'listen:${artist.toLowerCase()}|$album',
    albumName: album,
    albumArtist: artist,
    duration: listen.duration ?? usual,
  );
}

/// [local] and [elsewhere] together, oldest first. A song played here also
/// comes back from ListenBrainz: it counts once.
List<PlayedSong> mergePlayed(
  List<PlayedSong> local,
  List<PlayedSong> elsewhere, {
  Duration window = const Duration(minutes: 5),
}) {
  if (elsewhere.isEmpty) return local;
  // By name: a library may have a song more than once.
  String keyOf(LibraryItem song) =>
      '${nameKey(firstCredit(song.artistLabel))}|${nameKey(song.name)}';
  final here = <String, List<DateTime>>{};
  for (final play in local) {
    (here[keyOf(play.song)] ??= []).add(play.at);
  }
  return [
    ...local,
    for (final play in elsewhere)
      if (!(here[keyOf(play.song)]?.any(
            (at) => at.difference(play.at).abs() <= window,
          ) ??
          false))
        play,
  ]..sort((a, b) => a.at.compareTo(b.at));
}

/// Both histories since the start of a year. This device's comes first;
/// ListenBrainz's joins when it is there.
final AutoDisposeProviderFamily<AsyncValue<ListeningHistory>, int>
journalHistoryProvider = Provider.autoDispose
    .family<AsyncValue<ListeningHistory>, int>((ref, year) {
      final elsewhere =
          ref.watch(listenBrainzPlaysProvider(year)).valueOrNull ?? const [];
      return ref
          .watch(listeningHistoryProvider)
          .whenData(
            (history) => ListeningHistory(
              albums: history.albums,
              plays: mergePlayed(history.plays, elsewhere),
            ),
          );
    });
