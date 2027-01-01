import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/session_feedback.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:path_provider/path_provider.dart';

/// How far back plays shape the taste profile.
const tasteHistory = Duration(days: 365);

/// How long a downloaded copy of the library's song list is used before it
/// is fetched again.
const librarySnapshotAge = Duration(hours: 24);

/// Where recommendation caches live; tests point it at a temporary folder.
final recommendationsDirectoryProvider = Provider<Future<Directory>>(
  (ref) async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/recommendations').create(recursive: true);
  },
);

/// Whether Infinite Play and the daily playlists use the taste profile.
/// Off falls back to the server's similar songs and genre mixes.
final recommendationsEnabledProvider = Provider<bool>(
  (ref) => ref.watch(settingProvider(AppSetting.smartRecommendations)),
);

// ---------------------------------------------------------------------------
// The library's songs.

String _fileKey(String value) =>
    value.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');

const _isolateSongThreshold = 200;
const int _isolateFileBytesThreshold = 64 * 1024;

({DateTime? savedAt, List<LibraryItem> songs}) _decodeLibraryCache(
  String raw,
) {
  final json = jsonDecode(raw) as Map;
  final savedAt = DateTime.tryParse(json['savedAt'] as String? ?? '');
  final songs = [
    for (final item in json['songs'] as List)
      LibraryItem.fromJson((item as Map).cast<String, dynamic>()),
  ];
  return (savedAt: savedAt, songs: songs);
}

({DateTime? savedAt, List<LibraryItem> songs}) _readLibraryCacheSync(
  String path,
) => _decodeLibraryCache(File(path).readAsStringSync());

String _encodeLibraryCache(List<LibraryItem> songs, String savedAt) =>
    jsonEncode({
      'savedAt': savedAt,
      'songs': [for (final song in songs) song.toJson()],
    });

LibraryIndex _buildLibraryIndex(List<LibraryItem> songs) => LibraryIndex(songs);

({TasteProfile profile, ListeningGraph graph}) _buildProfileAndGraph({
  required LibraryIndex library,
  required List<PlayRecord> plays,
  required List<SkipRecord> skips,
  required Set<String> starred,
  required DateTime now,
}) {
  final profile = TasteProfile.build(
    library: library,
    plays: plays,
    skips: skips,
    starred: starred,
    now: now,
  );
  final graph = ListeningGraph.fromPlays(plays, library);
  return (profile: profile, graph: graph);
}

/// Every song in the current library, kept in a file per server and library
/// so recommendations work offline and start fast. Refetched once a day.
final librarySongsProvider = FutureProvider<List<LibraryItem>>((ref) async {
  final serverId = ref.watch(currentServerIdProvider) ?? '';
  final userId = ref.watch(currentUserProvider.select((u) => u?.userId));
  if (userId == null) return const [];
  final libraryId = (await ref.watch(currentLibraryProvider.future))?.id;
  final dir = await ref.watch(recommendationsDirectoryProvider);
  final file = File(
    '${dir.path}/library-${_fileKey(serverId)}-${_fileKey(libraryId ?? 'all')}.json',
  );

  List<LibraryItem>? stored;
  DateTime? savedAt;
  try {
    if (file.existsSync()) {
      final parsed = file.lengthSync() >= _isolateFileBytesThreshold
          ? await Isolate.run(() => _readLibraryCacheSync(file.path))
          : _decodeLibraryCache(await file.readAsString());
      savedAt = parsed.savedAt;
      stored = parsed.songs;
    }
  } on Object catch (error) {
    debugPrint('[Recommendations] library cache unreadable: $error');
  }

  final fresh =
      savedAt != null &&
      DateTime.now().difference(savedAt) < librarySnapshotAge &&
      stored != null &&
      stored.isNotEmpty;
  if (fresh || ref.read(isOfflineProvider)) {
    if (stored != null && stored.isNotEmpty) return stored;
    final downloaded = await ref
        .read(downloadDatabaseProvider)
        .getCompletedSongs();
    return [for (final song in downloaded) song.item];
  }

  try {
    final songs = await fetchAllLibrarySongs(
      ref.read(mediaServerClientProvider).getAllSongs,
      libraryId: libraryId,
    );
    final savedAtIso = DateTime.now().toIso8601String();
    unawaited(
      Future<void>(() async {
        final encoded = songs.length >= _isolateSongThreshold
            ? await Isolate.run(() => _encodeLibraryCache(songs, savedAtIso))
            : _encodeLibraryCache(songs, savedAtIso);
        await file.writeAsString(encoded);
      }).catchError((Object error) {
        debugPrint('[Recommendations] saving library failed: $error');
      }),
    );
    return songs;
  } on Object catch (error) {
    debugPrint('[Recommendations] library fetch failed: $error');
    if (stored != null && stored.isNotEmpty) return stored;
    rethrow;
  }
});

/// Pages through every song of a library.
Future<List<LibraryItem>> fetchAllLibrarySongs(
  Future<LibraryPage> Function(LibraryQuery query) getAllSongs, {
  String? libraryId,
  int pageSize = 500,
  int maxSongs = 50000,
}) async {
  final songs = <LibraryItem>[];
  final seen = <String>{};
  for (var start = 0; start < maxSongs; start += pageSize) {
    final page = await getAllSongs(
      LibraryQuery(
        libraryId: libraryId,
        startIndex: start,
        limit: pageSize,
        fields: const {ItemField.genres, ItemField.externalIds},
      ),
    );
    var added = 0;
    for (final song in page.items) {
      if (seen.add(song.id)) {
        songs.add(song);
        added++;
      }
    }
    if (page.items.length < pageSize || added == 0) break;
  }
  return songs;
}

// ---------------------------------------------------------------------------
// History.

/// Library songs the user played in the last [tasteHistory]: on this phone,
/// and everywhere ListenBrainz saw when an account is connected.
Future<List<PlayRecord>> loadPlays(Ref ref, LibraryIndex library) async {
  final since = DateTime.now().toUtc().subtract(tasteHistory);
  final history = ref.read(playHistoryDatabaseProvider);
  final localPlays = await history.playsSince(since);
  final keys = await keysOfSongIds(
    library,
    {for (final play in localPlays) play.songId},
    history.playedSongsByIds,
  );
  final local = <PlayRecord>[
    for (final play in localPlays)
      if (keys[play.songId] case final key?) (key: key, at: play.playedAt),
  ];
  final remote = <PlayRecord>[];
  final listenHistory = ref.read(listenHistoryProvider);
  if (listenHistory != null && !ref.read(isOfflineProvider)) {
    try {
      final listens = await listenHistory
          .since(since)
          .timeout(const Duration(minutes: 2));
      remote.addAll(playsOfListens(library, listens));
      _rememberArtistMbids(ref, listens);
    } on Object catch (error) {
      debugPrint('[Recommendations] ListenBrainz listens failed: $error');
    }
  }
  return mergePlays(local, remote);
}

/// Every listen as a play under its track key: library songs and songs
/// from elsewhere alike.
List<PlayRecord> playsOfListens(
  LibraryIndex library,
  Iterable<HistoryListen> listens,
) => [
  for (final listen in listens)
    if (library.keyForListen(listen) case final key?)
      (
        key: key,
        at: DateTime.fromMillisecondsSinceEpoch(
          listen.listenedAt * 1000,
          isUtc: true,
        ),
      ),
];

/// The track key of each of [ids]: from the library, else from the copy of
/// the song kept with the play history ([snapshots]).
Future<Map<String, String>> keysOfSongIds(
  LibraryIndex library,
  Set<String> ids,
  Future<Map<String, LibraryItem>> Function(List<String> ids) snapshots,
) async {
  final keys = <String, String>{};
  final missing = <String>[];
  for (final id in ids) {
    final song = library.byId[id];
    final key = song == null ? null : library.keyOf(song);
    if (key != null) {
      keys[id] = key;
    } else {
      missing.add(id);
    }
  }
  for (var start = 0; start < missing.length; start += 400) {
    try {
      final found = await snapshots(
        missing.sublist(start, math.min(missing.length, start + 400)),
      );
      for (final MapEntry(key: id, value: song) in found.entries) {
        if (library.keyOf(song) case final key?) keys[id] = key;
      }
    } on Object catch (error) {
      debugPrint('[Recommendations] played songs unreadable: $error');
      break;
    }
  }
  return keys;
}

/// Artist MBIDs by name key, from ListenBrainz's mapping of the listens:
/// the files themselves rarely carry them.
final _artistMbidsProvider = StateProvider<Map<String, String>>((ref) => {});

void _rememberArtistMbids(Ref ref, List<HistoryListen> listens) {
  final mbids = {...ref.read(_artistMbidsProvider)};
  for (final listen in listens) {
    for (final artist in listen.artists) {
      if (artist.mbid case final mbid?) {
        mbids.putIfAbsent(nameKey(artist.name), () => mbid);
      }
    }
  }
  ref.read(_artistMbidsProvider.notifier).state = mbids;
}

// ---------------------------------------------------------------------------
// Similar artists from ListenBrainz, cached for a month.

const _similarArtistsKey = 'recommendations_similar_artists';
const similarArtistsAge = Duration(days: 30);

/// Similar artists for the user's [topArtists], kept to artists in the
/// library. Cached in preferences; only artists not yet looked up (or
/// looked up over a month ago) are fetched.
Future<SimilarArtists> loadSimilarArtists(
  Ref ref,
  LibraryIndex library,
  List<String> topArtists,
) async {
  final prefs = await ref.read(sharedPreferencesProvider.future);
  final cached = <String, Object?>{};
  try {
    final raw = prefs.getString(_similarArtistsKey);
    if (raw != null) cached.addAll((jsonDecode(raw) as Map).cast());
  } on Object {
    cached.clear();
  }
  final links = <String, Map<String, double>>{};
  final now = DateTime.now();
  final mbids = ref.read(_artistMbidsProvider);
  final client = ref.read(listenBrainzStatsClientProvider);
  final online = !ref.read(isOfflineProvider);
  var fetched = 0;
  for (final artist in topArtists) {
    final entry = cached[artist];
    final at = entry is Map ? DateTime.tryParse('${entry['at']}') : null;
    final stale = at == null || now.difference(at) > similarArtistsAge;
    if (stale && online && fetched < 15) {
      final mbid = mbids[artist];
      if (mbid != null) {
        try {
          fetched++;
          final similar = await client
              .similarArtists(mbid)
              .timeout(const Duration(seconds: 20));
          final top = similar.isEmpty ? 1.0 : similar.first.score;
          cached[artist] = {
            'at': now.toIso8601String(),
            'links': {
              for (final other in similar)
                if (library.byArtist.containsKey(nameKey(other.name)))
                  nameKey(other.name): other.score / top,
            },
          };
        } on Object catch (error) {
          debugPrint('[Recommendations] similar to $artist failed: $error');
        }
      }
    }
    final current = cached[artist];
    if (current is Map && current['links'] is Map) {
      links[artist] = {
        for (final MapEntry(:key, :value) in (current['links'] as Map).entries)
          if (key is String && value is num) key: value.toDouble(),
      };
    }
  }
  if (fetched > 0) {
    await prefs.setString(_similarArtistsKey, jsonEncode(cached));
  }
  return SimilarArtists(links);
}

// ---------------------------------------------------------------------------
// The recommender.

/// How the songs of the listening session going on now ended, for steering
/// Infinite Play; filled by the skip recorder, never stored.
final sessionFeedbackProvider = Provider<SessionFeedback>((ref) {
  ref
    ..watch(currentServerIdProvider)
    ..watch(currentUserProvider.select((u) => u?.userId));
  return SessionFeedback();
});

/// The user's recommender, rebuilt at most every 15 minutes so new plays
/// and skips count; null without a signed-in user or a library.
final recommenderProvider = FutureProvider<Recommender?>((ref) async {
  if (!ref.watch(recommendationsEnabledProvider)) return null;
  final userId = ref.watch(currentUserProvider.select((u) => u?.userId));
  if (userId == null) return null;
  ref
    ..watch(currentServerIdProvider)
    ..watch(listenBrainzAccountProvider.select((a) => a.userName));
  final songs = await ref.watch(librarySongsProvider.future);
  if (songs.isEmpty) return null;

  final timer = Timer(const Duration(minutes: 15), ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  final library = songs.length >= _isolateSongThreshold
      ? await Isolate.run(() => _buildLibraryIndex(songs))
      : LibraryIndex(songs);
  final plays = await loadPlays(ref, library);
  final skipsDb = ref.read(songSkipsDatabaseProvider);
  final now = DateTime.now().toUtc();
  var skips = const <SkipRecord>[];
  try {
    final rows = await skipsDb.since(now.subtract(const Duration(days: 180)));
    final keys = await keysOfSongIds(
      library,
      {for (final skip in rows) skip.songId},
      ref.read(playHistoryDatabaseProvider).playedSongsByIds,
    );
    skips = [
      for (final skip in rows)
        if (keys[skip.songId] case final key?) (key: key, at: skip.at),
    ];
    unawaited(skipsDb.prune(now.subtract(const Duration(days: 180))));
  } on Object catch (error) {
    debugPrint('[Recommendations] skips unreadable: $error');
  }
  final starred = {
    for (final song in songs)
      if (song.userData.isFavorite) song.id,
  };
  final (:profile, :graph) = songs.length >= _isolateSongThreshold
      ? await Isolate.run(
          () => _buildProfileAndGraph(
            library: library,
            plays: plays,
            skips: skips,
            starred: starred,
            now: now,
          ),
        )
      : _buildProfileAndGraph(
          library: library,
          plays: plays,
          skips: skips,
          starred: starred,
          now: now,
        );
  var similar = const SimilarArtists();
  try {
    similar = await loadSimilarArtists(ref, library, profile.topArtists(25));
  } on Object catch (error) {
    debugPrint('[Recommendations] similar artists failed: $error');
  }
  debugPrint(
    '[Recommendations] ${library.length} songs, ${plays.length} plays, '
    '${skips.length} skips',
  );
  return Recommender(
    library: library,
    profile: profile,
    graph: graph,
    similarArtists: similar,
    plays: plays,
    skips: skips,
  );
});
