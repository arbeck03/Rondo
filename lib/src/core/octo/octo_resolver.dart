import 'dart:convert';
import 'dart:math';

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

  /// Keeps a whole album's IDs in one write.
  Future<void> writeAll(Map<String, String> ids) async {
    final found = await _load();
    for (final MapEntry(:key, :value) in ids.entries) {
      _misses.remove(key);
      found
        ..remove(key)
        ..[key] = value;
    }
    while (found.length > capacity) {
      found.remove(found.keys.first);
    }
    await _save(found);
  }

  Future<void> _save(Map<String, String> found) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(found));
    } on Object {
      return;
    }
  }
}

/// Finds the Octo ID of tracks known only by their metadata, a whole album at a
/// time: one search for the album and one listing of it, with every track
/// matched against that. Only a track the listing lacks is searched for.
///
/// The server's catalogue lookups are rate limited, so requests go one at a
/// time, [gap] apart, and nothing already known is asked again.
class OctoResolver {
  OctoResolver({
    required OctoClient client,
    required OctoIdCache cache,
    this.gap = const Duration(milliseconds: 350),
    this.retryWait = const Duration(seconds: 2),
  }) : _client = client,
       _cache = cache;

  static const _albumCandidates = 20;
  static const _songCandidates = 30;
  static const maxRetryWait = Duration(seconds: 10);

  final OctoClient _client;
  final OctoIdCache _cache;

  /// The pause between one request and the next.
  final Duration gap;

  /// The wait before the one retry of a request the server was too busy for,
  /// when it names none itself.
  final Duration retryWait;

  Future<void> _turn = Future<void>.value();
  Stopwatch? _sinceRequest;

  /// Album passes in progress, by album key, shared by everyone who asks.
  final _passes = <String, Future<bool>>{};

  /// The track list of each album asked about, for resolving it afresh.
  final _albums = <String, List<TrackQuery>>{};

  /// The ID for each of [tracks] that is known or could be found, by query key.
  /// [album] and [albumArtist] name the album they are on.
  ///
  /// Only the [pressed] track and those of [fill] are worth asking the server
  /// about. A track of [fill] is searched for only when the album was found,
  /// so a failed album lookup never turns into a search per track.
  ///
  /// [octoId] is the album's ID on Octo when it is known beforehand
  /// ([deezerAlbumId]): the album is then listed without being searched for,
  /// which is what takes the server long.
  Future<Map<String, String>> resolveAlbum({
    required String album,
    required String albumArtist,
    required List<TrackQuery> tracks,
    String? pressed,
    Set<String> fill = const {},
    String? octoId,
  }) async {
    final key = _albumKey(album, albumArtist);
    _albums[key] = tracks;
    final ids = await known(tracks);
    bool unknown(String track) =>
        !ids.containsKey(track) && !_cache.missed(track);
    final wanted = [?pressed, ...fill];
    if (!wanted.any(unknown)) return ids;

    var mapped = await _cache.read(key) != null;
    OctoException? failure;
    if (!mapped) {
      try {
        mapped = await _pass(key, album, albumArtist, tracks, octoId: octoId);
      } on OctoException catch (error) {
        if (error.error == OctoError.auth) rethrow;
        failure = error;
      }
      ids.addAll(await known(tracks));
    }

    if (pressed != null && unknown(pressed)) {
      final track = tracks.firstWhere((track) => track.key == pressed);
      final id = await _searchTrack(track, bothWordings: true);
      if (id != null) ids[pressed] = id;
    }
    // Nothing was pressed, so the failure is the answer.
    if (failure != null && pressed == null) throw failure;
    if (!mapped) return ids;
    for (final track in tracks) {
      if (!fill.contains(track.key) ||
          track.key == pressed ||
          !unknown(track.key)) {
        continue;
      }
      try {
        final id = await _searchTrack(track, bothWordings: false);
        if (id != null) ids[track.key] = id;
      } on OctoException catch (error) {
        if (error.error == OctoError.auth) rethrow;
        // Still refusing after a wait: leave the rest for another time.
        break;
      }
    }
    return ids;
  }

  /// The ID Octo has for an album of Deezer's.
  static String deezerAlbumId(String id) => 'ext-deezer-album-$id';

  /// Looks the album up ahead of any tap, without searching for single tracks.
  /// Without [search] only by its [octoId], so that a tap never waits behind
  /// a search nobody asked for.
  Future<void> prepare({
    required String album,
    required String albumArtist,
    required List<TrackQuery> tracks,
    String? octoId,
    bool search = true,
  }) async {
    final key = _albumKey(album, albumArtist);
    _albums[key] = tracks;
    if (await _cache.read(key) != null) return;
    if ((await known(tracks)).length == tracks.length) return;
    if (!search && octoId == null) return;
    await _pass(
      key,
      album,
      albumArtist,
      tracks,
      octoId: octoId,
      search: search,
    );
  }

  /// The IDs already found for [tracks], asking the server nothing.
  Future<Map<String, String>> known(List<TrackQuery> tracks) async => {
    for (final track in tracks) track.key: ?await _cache.read(track.key),
  };

  /// A new ID for [track] after [failed] stopped working: what is cached if
  /// that has moved on already, else one fresh pass over its album.
  Future<String?> refresh(
    TrackQuery track, {
    String? failed,
    String? albumArtist,
  }) async {
    final cachedId = await _cache.read(track.key);
    if (cachedId != null && cachedId != failed) return cachedId;
    final artist = albumArtist ?? track.artist;
    final key = _albumKey(track.album, artist);
    await _cache.forget(track.key);
    await _cache.forget(key);
    try {
      await _pass(key, track.album, artist, _albums[key] ?? [track]);
    } on OctoException catch (error) {
      if (error.error == OctoError.auth) rethrow;
    }
    return await _cache.read(track.key) ??
        await _searchTrack(track, bothWordings: true);
  }

  Future<String?> cached(TrackQuery track) => _cache.read(track.key);

  /// The Octo ID of the album, when one was found for it.
  Future<String?> albumId(String album, String artist) =>
      _cache.read(_albumKey(album, artist));

  /// One search for the album and one listing, keeping every track matched.
  /// False when the album was not found.
  Future<bool> _pass(
    String key,
    String album,
    String artist,
    List<TrackQuery> tracks, {
    String? octoId,
    bool search = true,
  }) async {
    if (octoId != null) {
      final known = '$key|$octoId';
      final listed = await (_passes[known] ??=
          _inTurn(() => _listAlbum(key, album, tracks, octoId)).whenComplete(
            () {
              _passes.remove(known);
            },
          ));
      if (listed) return true;
    }
    if (!search) return false;
    return _passes[key] ??=
        _inTurn(() => _passAlbum(key, album, artist, tracks)).whenComplete(() {
          // A block body: returning the removed future would wait on itself.
          _passes.remove(key);
        });
  }

  /// Lists the album [octoId] stands for, keeping every track matched. False
  /// when Octo has no such album or it is another one.
  Future<bool> _listAlbum(
    String key,
    String album,
    List<TrackQuery> tracks,
    String octoId,
  ) async {
    if (_cache.missed('$key|$octoId')) return false;
    final OctoAlbum listing;
    try {
      listing = await _request(() => _client.getAlbum(octoId));
    } on OctoException catch (error) {
      if (error.error == OctoError.auth || error.throttled) rethrow;
      if (error.error == OctoError.notFound) _cache.miss('$key|$octoId');
      return false;
    }
    if (sameAlbum(listing.name, album) && await _keep(key, listing, tracks)) {
      return true;
    }
    _cache.miss('$key|$octoId');
    return false;
  }

  Future<bool> _keep(
    String key,
    OctoAlbum listing,
    List<TrackQuery> tracks, {
    String? id,
  }) async {
    final candidates = [
      for (final song in listing.songs) _candidate(song, album: listing),
    ];
    final found = {
      for (final track in tracks)
        track.key: ?matchTrack(track, candidates, byPosition: true)?.value,
    };
    // Found by a search, the album is the one even with nothing in it.
    if (found.isEmpty && id == null) return false;
    await _cache.writeAll({...found, key: id ?? listing.id});
    return true;
  }

  Future<bool> _passAlbum(
    String key,
    String album,
    String artist,
    List<TrackQuery> tracks,
  ) async {
    if (album.isEmpty || _cache.missed(key)) return false;
    final result = await _request(
      () => _client.search('$artist $album', albums: _albumCandidates),
      nothing: (result) => result.albums.isEmpty,
    );
    final matches = [
      for (final candidate in result.albums)
        if (sameAlbum(candidate.name, album) &&
            sameArtist(candidate.artist, artist))
          candidate,
    ];
    if (matches.isEmpty) {
      // An empty answer says nothing about the album.
      if (result.albums.isNotEmpty) _cache.miss(key);
      return false;
    }
    // Of several editions, the same name first, then the nearest size.
    final size = tracks.fold(
      tracks.length,
      (most, track) => max(most, track.trackNumber),
    );
    int rank(OctoAlbum candidate) =>
        (foldText(candidate.name) == foldText(album) ? 0 : 1000) +
        (candidate.songCount - size).abs();
    final best = matches.reduce((a, b) => rank(b) < rank(a) ? b : a);
    final OctoAlbum listing;
    try {
      listing = await _request(() => _client.getAlbum(best.id));
    } on OctoException catch (error) {
      if (error.error != OctoError.notFound) rethrow;
      return false;
    }
    await _keep(key, listing, tracks, id: best.id);
    return true;
  }

  /// One search by artist and title; [bothWordings] allows a second by album
  /// and title when the first had no exact match.
  Future<String?> _searchTrack(
    TrackQuery track, {
    required bool bothWordings,
  }) => _inTurn(() async {
    if (await _cache.read(track.key) case final id?) return id;
    if (_cache.missed(track.key)) return null;
    var conclusive = false;
    for (final (index, query) in [
      '${track.artist} ${track.title}',
      if (bothWordings && track.album.isNotEmpty)
        '${track.album} ${track.title}',
    ].indexed) {
      if (query.trim().isEmpty) continue;
      final result = await _request(
        () => _client.search(query, songs: _songCandidates),
        nothing: (result) => result.songs.isEmpty,
        // One retry for the track, not one for each wording.
        retry: index == 0,
      );
      if (index == 0) conclusive = result.songs.isNotEmpty;
      final match = matchTrack(track, [
        for (final song in result.songs) _candidate(song),
      ]);
      if (match == null) continue;
      await _cache.write(track.key, match.value);
      return match.value;
    }
    if (conclusive) _cache.miss(track.key);
    return null;
  });

  /// Sends one request, paced. A `429`, a `502` or an answer with [nothing] in
  /// it is how a server that is asked too much replies; with [retry] it is sent
  /// once more after a wait.
  Future<T> _request<T>(
    Future<T> Function() send, {
    bool Function(T result)? nothing,
    bool retry = true,
  }) async {
    var again = retry;
    while (true) {
      final since = _sinceRequest?.elapsed;
      if (since != null && since < gap) {
        await Future<void>.delayed(gap - since);
      }
      var wait = retryWait;
      try {
        final result = await send();
        if (!again || !(nothing?.call(result) ?? false)) return result;
      } on OctoException catch (error) {
        if (!again || !error.throttled) rethrow;
        final asked = error.retryAfter ?? retryWait;
        wait = asked > maxRetryWait ? maxRetryWait : asked;
      } finally {
        _sinceRequest = Stopwatch()..start();
      }
      again = false;
      await Future<void>.delayed(wait);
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
