import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/offline/kept_song.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/media_server_exception.dart';
import 'package:jplayer/src/data/storages/kept_library_file.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// Songs of a playlist whose files were replaced on the server, by their old
/// ID, with the copies that took their place.
typedef PlaylistRepair = ({
  String playlistId,
  Map<String, LibraryItem> replacements,
});

/// Keeps likes and playlists whole when the server's files are replaced.
///
/// Lidarr swaps a file for a better one and deletes the old; to Navidrome the
/// new file is a new song, without the like and in no playlist, while the old
/// one is hidden. Asked for by its ID, the hidden song still tells whether it
/// is liked, which sets it apart from a song unliked on another device.
class LibraryKeeper {
  LibraryKeeper({
    required this.client,
    required this.store,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const retryAfter = Duration(hours: 12);

  /// A like without a new copy is remembered this long.
  static const giveUpAfter = Duration(days: 180);

  /// Songs looked up in one run, so a server that lost its disk isn't
  /// flooded; the next runs do the rest.
  static const lookupsPerRun = 40;

  static const _everything = 1 << 20;

  final MediaServerClient client;
  final KeptLibraryFile store;
  final DateTime Function() _now;
  KeptLibrary? _library;

  Future<KeptLibrary> _load() async => _library ??= await store.load();

  bool _due(KeptSong song) {
    final tried = song.triedAt;
    return tried == null || _now().difference(tried) >= retryAfter;
  }

  /// Records the liked songs, and moves the like of each one whose file was
  /// replaced to the new copy. Returns the new copies.
  Future<List<LibraryItem>> checkLikes() async {
    final library = await _load();
    final page = await client.getAllSongs(
      const LibraryQuery(
        sort: ItemSort.dateLiked,
        direction: SortDirection.ascending,
        filters: {ItemFilterFlag.favorite},
        limit: _everything,
      ),
    );
    final listed = {for (final song in page.items) song.id: song};
    final before = library.likes;
    final kept = <String, KeptSong>{};
    final moved = <LibraryItem>[];
    if (before != null) {
      var lookups = 0;
      for (final song in before.values) {
        if (listed.containsKey(song.id)) continue;
        if (!_due(song) || lookups >= lookupsPerRun) {
          kept[song.id] = song.lost(at: _now());
          continue;
        }
        lookups++;
        final outcome = await _moveLike(song);
        if (outcome.copy case final copy?) {
          moved.add(copy);
        } else if (outcome.keep) {
          final lost = song.lost(at: _now(), triedAt: _now());
          if (_now().difference(lost.lostAt!) < giveUpAfter) {
            kept[song.id] = lost;
          }
        }
      }
    }
    for (final song in [...listed.values, ...moved]) {
      kept[song.id] = KeptSong.of(song);
    }
    library.likes = kept;
    await store.save(library);
    return moved;
  }

  Future<({LibraryItem? copy, bool keep})> _moveLike(KeptSong song) async {
    final old = await _songOrNull(song.id);
    if (old != null && !old.userData.isFavorite) {
      return (copy: null, keep: false); // Unliked, here or elsewhere.
    }
    final candidates = await _candidates(song);
    if (candidates.any((candidate) => candidate.id == song.id)) {
      return (copy: null, keep: true); // Still there after all.
    }
    final copy = song.replacementIn(candidates);
    if (copy == null) return (copy: null, keep: true);

    debugPrint('[Keeper] "${song.title}" was replaced; moving its like');
    if (!copy.userData.isFavorite) {
      await client.setFavorite(copy.id, favorite: true);
    }
    final rating = old?.userData.rating ?? song.rating;
    if (rating > 0 && copy.userData.rating == 0) {
      await client.setRating(copy.id, rating);
    }
    // Otherwise another device, still knowing the old one as liked, would
    // like the copy again after it was unliked here.
    if (old != null) await client.setFavorite(old.id, favorite: false);
    return (
      copy: copy.copyWith(userData: copy.userData.copyWith(isFavorite: true)),
      keep: false,
    );
  }

  Future<LibraryItem?> _songOrNull(String id) async {
    try {
      return await client.getItem(id, kind: ItemKind.song);
    } on Object catch (error) {
      if (_isNotFound(error)) return null;
      rethrow;
    }
  }

  static bool _isNotFound(Object error) => switch (error) {
    MediaServerException() => error.isNotFound,
    DioException() => MediaServerException.fromDio(error).isNotFound,
    _ => false,
  };

  /// Songs that may be the new copy: by title first, then everything by the
  /// artist, for a title that is now spelled differently ("ё" for "е").
  Future<List<LibraryItem>> _candidates(KeptSong song) async {
    final byTitle = (await client.searchSongs(
      SearchQuery(term: song.title, limit: 100),
    )).items;
    if (byTitle.any((other) => other.id == song.id) ||
        song.replacementIn(byTitle) != null ||
        song.artists.isEmpty) {
      return byTitle;
    }
    final byArtist = (await client.searchSongs(
      SearchQuery(term: firstCredit(song.artists.first), limit: 500),
    )).items;
    return [...byTitle, ...byArtist];
  }

  // ---- playlists ------------------------------------------------------------

  /// When the contents of [playlistId] were last recorded.
  Future<DateTime?> playlistCheckedAt(String playlistId) async =>
      (await _load()).playlists[playlistId]?.checkedAt;

  /// Records the [current] songs of a playlist. Songs it held before whose
  /// files were replaced since are returned with their new copies.
  Future<PlaylistRepair?> checkPlaylist(
    String playlistId,
    List<LibraryItem> current,
  ) async {
    final library = await _load();
    final before = library.playlists[playlistId]?.songs ?? const [];
    final listed = {for (final song in current) song.id};
    final gone = <String, KeptSong>{};
    final replacements = <String, LibraryItem>{};
    final albums = <String, Set<String>>{};
    var lookups = 0;
    for (final song in before) {
      if (listed.contains(song.id) || gone.containsKey(song.id)) continue;
      if (lookups >= lookupsPerRun) {
        gone[song.id] = song.lost(at: _now());
        continue;
      }
      lookups++;
      if (await _stillInLibrary(song, albums)) continue; // Taken out.
      final copy = song.replacementIn(await _candidates(song));
      if (copy != null && listed.contains(copy.id)) continue;
      final lost = song.lost(at: _now());
      if (_now().difference(lost.lostAt!) >= giveUpAfter) continue;
      gone[song.id] = lost;
      if (copy != null) replacements[song.id] = copy;
    }
    library.playlists[playlistId] = (
      songs: _merged(before, current.map(KeptSong.of).toList(), gone),
      checkedAt: _now(),
    );
    await store.save(library);
    return replacements.isEmpty
        ? null
        : (playlistId: playlistId, replacements: replacements);
  }

  /// A hidden song still answers by its ID, but its album no longer lists it.
  Future<bool> _stillInLibrary(
    KeptSong song,
    Map<String, Set<String>> albums,
  ) async {
    final item = await _songOrNull(song.id);
    if (item == null) return false;
    final albumId = item.albumId;
    if (albumId == null) return true;
    if (!albums.containsKey(albumId)) {
      try {
        final page = await client.getSongs(albumId);
        albums[albumId] = {for (final other in page.items) other.id};
      } on Object catch (error) {
        if (!_isNotFound(error)) rethrow;
        albums[albumId] = const {};
      }
    }
    return albums[albumId]!.contains(song.id);
  }

  /// [current] with the [gone] songs back where they stood [before]: each
  /// after the song it used to follow.
  static List<KeptSong> _merged(
    List<KeptSong> before,
    List<KeptSong> current,
    Map<String, KeptSong> gone,
  ) {
    final merged = [...current];
    for (final (index, song) in before.indexed) {
      final lost = gone[song.id];
      if (lost == null) continue;
      var place = 0;
      for (var i = index - 1; i >= 0; i--) {
        final at = merged.indexWhere((other) => other.id == before[i].id);
        if (at >= 0) {
          place = at + 1;
          break;
        }
      }
      merged.insert(place, lost);
    }
    return merged;
  }

  /// Puts the new copies in the places of the songs they replaced. Songs
  /// still without a copy stay in the server's list, hidden, and show again
  /// should their files return.
  Future<void> repairPlaylist(PlaylistRepair repair) async {
    final library = await _load();
    final before = library.playlists[repair.playlistId]?.songs ?? const [];
    final current = (await client.getPlaylistSongs(repair.playlistId)).items;
    final listed = {for (final song in current) song.id};
    final gone = {
      for (final song in before)
        if (!listed.contains(song.id) && song.lostAt != null) song.id: song,
    };
    final songs = <KeptSong>[];
    for (final song in _merged(
      before,
      current.map(KeptSong.of).toList(),
      gone,
    )) {
      final copy = repair.replacements[song.id];
      if (copy != null) {
        songs.add(KeptSong.of(copy));
      } else if (listed.contains(song.id) ||
          await _songOrNull(song.id) != null) {
        songs.add(song);
      }
    }
    await client.replacePlaylistItems(
      playlistId: repair.playlistId,
      itemIds: [for (final song in songs) song.id],
    );
    library.playlists[repair.playlistId] = (songs: songs, checkedAt: _now());
    await store.save(library);
  }

  /// Leaves the playlist as it is and forgets the replaced songs.
  Future<void> dismiss(PlaylistRepair repair) async {
    final library = await _load();
    final kept = library.playlists[repair.playlistId];
    if (kept == null) return;
    library.playlists[repair.playlistId] = (
      songs: [
        for (final song in kept.songs)
          if (!repair.replacements.containsKey(song.id)) song,
      ],
      checkedAt: kept.checkedAt,
    );
    await store.save(library);
  }
}
