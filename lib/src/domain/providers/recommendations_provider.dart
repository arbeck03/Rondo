import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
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
      final json = jsonDecode(await file.readAsString()) as Map;
      savedAt = DateTime.tryParse(json['savedAt'] as String? ?? '');
      stored = [
        for (final item in json['songs'] as List)
          LibraryItem.fromJson((item as Map).cast<String, dynamic>()),
      ];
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
    unawaited(
      file
          .writeAsString(
            jsonEncode({
              'savedAt': DateTime.now().toIso8601String(),
              'songs': [for (final song in songs) song.toJson()],
            }),
          )
          .catchError((Object error) {
            debugPrint('[Recommendations] saving library failed: $error');
            return file;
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
  final local = [
    for (final play
        in await ref.read(playHistoryDatabaseProvider).playsSince(since))
      (songId: play.songId, at: play.playedAt),
  ];
  final remote = <PlayRecord>[];
  final history = ref.read(listenHistoryProvider);
  if (history != null && !ref.read(isOfflineProvider)) {
    try {
      final listens = await history
          .since(since)
          .timeout(const Duration(minutes: 2));
      for (final listen in listens) {
        if (library.matchListen(listen) case final id?) {
          remote.add((
            songId: id,
            at: DateTime.fromMillisecondsSinceEpoch(
              listen.listenedAt * 1000,
              isUtc: true,
            ),
          ));
        }
      }
      _rememberArtistMbids(ref, listens);
    } on Object catch (error) {
      debugPrint('[Recommendations] ListenBrainz listens failed: $error');
    }
  }
  return mergePlays(local, remote);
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

  final library = LibraryIndex(songs);
  final plays = await loadPlays(ref, library);
  final skipsDb = ref.read(songSkipsDatabaseProvider);
  final now = DateTime.now().toUtc();
  var skips = const <SkipRecord>[];
  try {
    skips = [
      for (final skip in await skipsDb.since(
        now.subtract(const Duration(days: 180)),
      ))
        (songId: skip.songId, at: skip.at),
    ];
    unawaited(skipsDb.prune(now.subtract(const Duration(days: 180))));
  } on Object catch (error) {
    debugPrint('[Recommendations] skips unreadable: $error');
  }
  final profile = TasteProfile.build(
    library: library,
    plays: plays,
    skips: skips,
    starred: {
      for (final song in songs)
        if (song.userData.isFavorite) song.id,
    },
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
    graph: ListeningGraph.fromPlays(plays, library),
    similarArtists: similar,
  );
});
