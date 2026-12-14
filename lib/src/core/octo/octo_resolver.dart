import 'dart:convert';

import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Octo IDs already found, kept per account under a metadata key. Misses are
/// remembered only for a short while and only in memory.
class OctoIdCache {
  OctoIdCache({
    required String scope,
    DateTime Function()? now,
    this.missMemory = const Duration(minutes: 10),
    this.capacity = 3000,
  }) : _storageKey = 'octo_ids.$scope',
       _now = now ?? DateTime.now;

  final String _storageKey;
  final DateTime Function() _now;
  final Duration missMemory;
  final int capacity;
  final _misses = <String, DateTime>{};
  Map<String, String>? _found;

  Future<Map<String, String>> _load() async {
    if (_found case final found?) return found;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      return _found ??= saved == null
          ? {}
          : (jsonDecode(saved) as Map<String, dynamic>).cast<String, String>();
    } on Object {
      return _found ??= {};
    }
  }

  Future<String?> read(String key) async => (await _load())[key];

  Future<void> write(String key, String id) async {
    final found = await _load();
    _misses.remove(key);
    found
      ..remove(key)
      ..[key] = id;
    while (found.length > capacity) {
      found.remove(found.keys.first);
    }
    await _save(found);
  }

  Future<void> forget(String key) async {
    _misses.remove(key);
    final found = await _load();
    if (found.remove(key) != null) await _save(found);
  }

  bool missed(String key) {
    final at = _misses[key];
    return at != null && _now().difference(at) < missMemory;
  }

  void miss(String key) => _misses[key] = _now();

  void forgetMisses() => _misses.clear();

  Future<void> _save(Map<String, String> found) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(found));
    } on Object {
      return;
    }
  }
}

/// Finds the Octo ID of tracks known only by their metadata: the whole album
/// first, then track by track. Searches run one at a time.
class OctoResolver {
  OctoResolver({required OctoClient client, required OctoIdCache cache})
    : _client = client,
      _cache = cache;

  static const _albumCandidates = 20;
  static const _songCandidates = 30;

  final OctoClient _client;
  final OctoIdCache _cache;
  Future<void> _turn = Future<void>.value();

  /// The ID for each query of [tracks] that could be found, by query key.
  /// [album] and [albumArtist] name the album they are on. Only the keys in
  /// [search] are looked for one by one when the album listing lacks them;
  /// all of them when it is null.
  Future<Map<String, String>> resolveAlbum({
    required String album,
    required String albumArtist,
    required List<TrackQuery> tracks,
    Set<String>? search,
  }) async {
    final ids = <String, String>{};
    final missing = <TrackQuery>[];
    await _inTurn(() async {
      for (final track in tracks) {
        if (await _cache.read(track.key) case final id?) {
          ids[track.key] = id;
        } else if (!_cache.missed(track.key)) {
          missing.add(track);
        }
      }
      // Nothing that is wanted now is unknown.
      if (!missing.any((track) => search?.contains(track.key) ?? true) &&
          (search?.isNotEmpty ?? false)) {
        return;
      }
      if (missing.isEmpty) return;
      final found = await _findAlbum(album, albumArtist, tracks.length);
      if (found == null) return;
      final candidates = [
        for (final song in found.songs) _candidate(song, album: found),
      ];
      for (final track in [...missing]) {
        final match = matchTrack(track, candidates, byPosition: true);
        if (match == null) continue;
        ids[track.key] = match.value;
        await _cache.write(track.key, match.value);
        missing.remove(track);
      }
    });
    // A turn each, so that a track someone just tapped need not wait for the
    // whole album.
    for (final track in missing) {
      if (!(search?.contains(track.key) ?? true)) continue;
      try {
        final id = await _inTurn(
          () async => await _cache.read(track.key) ?? await _searchTrack(track),
        );
        if (id != null) ids[track.key] = id;
      } on OctoException catch (error) {
        // Filling a whole album carries on without the one that failed.
        if (search != null || error.error == OctoError.auth) rethrow;
      }
    }
    return ids;
  }

  /// Looks [track] up again, after the server called its ID stale.
  Future<String?> refresh(TrackQuery track) => _inTurn(() async {
    await _cache.forget(track.key);
    await _cache.forget(_albumKey(track.album, track.artist));
    return _searchTrack(track);
  });

  Future<String?> cached(TrackQuery track) => _cache.read(track.key);

  /// The Octo ID of the album, when one was found for it.
  Future<String?> albumId(String album, String artist) =>
      _cache.read(_albumKey(album, artist));

  /// Lets a retry look again for what was just not found.
  void forgetMisses() => _cache.forgetMisses();

  Future<String?> _searchTrack(TrackQuery track) async {
    for (final query in [
      '${track.artist} ${track.title}',
      '${track.album} ${track.title}',
    ]) {
      if (query.trim().isEmpty) continue;
      final result = await _client.search(query, songs: _songCandidates);
      final match = matchTrack(track, [
        for (final song in result.songs) _candidate(song),
      ]);
      if (match == null) continue;
      await _cache.write(track.key, match.value);
      return match.value;
    }
    _cache.miss(track.key);
    return null;
  }

  Future<OctoAlbum?> _findAlbum(
    String album,
    String artist,
    int trackCount,
  ) async {
    if (album.isEmpty) return null;
    final key = _albumKey(album, artist);
    if (await _cache.read(key) case final id?) {
      try {
        return await _client.getAlbum(id);
      } on OctoException catch (error) {
        if (error.error != OctoError.notFound) rethrow;
        await _cache.forget(key);
      }
    }
    if (_cache.missed(key)) return null;
    final result = await _client.search(
      '$artist $album',
      albums: _albumCandidates,
    );
    final matches = [
      for (final candidate in result.albums)
        if (sameAlbum(candidate.name, album) &&
            sameArtist(candidate.artist, artist))
          candidate,
    ];
    if (matches.isEmpty) {
      _cache.miss(key);
      return null;
    }
    // Of several editions, the same name first, then the nearest size.
    int rank(OctoAlbum candidate) =>
        (foldText(candidate.name) == foldText(album) ? 0 : 1000) +
        (candidate.songCount - trackCount).abs();
    final best = matches.reduce((a, b) => rank(b) < rank(a) ? b : a);
    try {
      final full = await _client.getAlbum(best.id);
      await _cache.write(key, best.id);
      return full;
    } on OctoException catch (error) {
      if (error.error != OctoError.notFound) rethrow;
      return null;
    }
  }

  static String _albumKey(String album, String artist) =>
      'album|${foldText(artist)}|${foldText(album)}';

  static Candidate<String> _candidate(OctoSong song, {OctoAlbum? album}) => (
    value: song.id,
    title: song.title,
    artist: song.artist.isNotEmpty ? song.artist : album?.artist ?? '',
    album: album?.name ?? song.album,
    discNumber: song.discNumber,
    trackNumber: song.track,
    duration: song.duration,
  );

  Future<T> _inTurn<T>(Future<T> Function() action) {
    final result = _turn.then((_) => action());
    _turn = result.then((_) {}, onError: (Object _) {});
    return result;
  }
}
