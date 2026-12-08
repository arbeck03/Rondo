import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_stats.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// How many artists, albums and songs the stats page loads per period.
const statsListLength = 25;

final listenBrainzStatsClientProvider = Provider<ListenBrainzClient>(
  (ref) => ListenBrainzClient(),
);

/// The period the stats page shows.
final statsRangeProvider = StateProvider<StatsRange>(
  (ref) => StatsRange.thisMonth,
);

/// The signed-in ListenBrainz user's statistics for a period; null when no
/// account is connected. Kept for 30 minutes so switching tabs is instant:
/// ListenBrainz recalculates them only about once a day.
final AutoDisposeFutureProviderFamily<ListenBrainzStats?, StatsRange>
listenBrainzStatsProvider = FutureProvider.autoDispose
    .family<ListenBrainzStats?, StatsRange>((ref, range) async {
      final account = ref.watch(listenBrainzAccountProvider);
      final userName = account.userName;
      if (userName == null || userName.isEmpty) return null;
      final client = ref.watch(listenBrainzStatsClientProvider);

      Object? firstError;
      StackTrace? firstStack;
      Future<Map<String, Object?>?> fetch(String stat, {int? count}) async {
        try {
          return await client.userStats(
            userName,
            stat,
            range: range.apiValue,
            count: count,
            token: account.isConnected ? account.token : null,
            apiUrl: account.apiUrl,
          );
        } on Object catch (error, stack) {
          debugPrint('[ListenBrainz] stats $stat failed: $error');
          firstError ??= error;
          firstStack ??= stack;
          return null;
        }
      }

      final results = await Future.wait([
        fetch('artists', count: statsListLength),
        fetch('release-groups', count: statsListLength),
        fetch('recordings', count: statsListLength),
        fetch('listening-activity'),
        fetch('daily-activity'),
        fetch('artist-map'),
      ]);
      final [artists, albums, songs, activity, daily, map] = results;
      final error = firstError;
      if (error != null && results.every((payload) => payload == null)) {
        Error.throwWithStackTrace(error, firstStack ?? StackTrace.current);
      }

      final link = ref.keepAlive();
      final timer = Timer(const Duration(minutes: 30), link.close);
      ref.onDispose(timer.cancel);

      final updated = results
          .map(lastUpdatedOf)
          .nonNulls
          .sorted((a, b) => b.compareTo(a))
          .firstOrNull;
      return ListenBrainzStats(
        range: range,
        userName: userName,
        lastUpdated: updated,
        totalArtists: (artists?['total_artist_count'] as num?)?.toInt(),
        totalAlbums: (albums?['total_release_group_count'] as num?)?.toInt(),
        totalSongs: (songs?['total_recording_count'] as num?)?.toInt(),
        artists: parseArtists(artists),
        albums: parseAlbums(albums),
        songs: parseSongs(songs),
        activity: parseActivity(activity),
        hourly: parseHourly(daily),
        countries: parseCountries(map),
        countryCount: countryCountOf(map),
      );
    });

// ---------------------------------------------------------------------------
// Matching stats entries to the library, so rows open the library's pages
// and songs can be played. Each row asks for its own match.

typedef StatsItemKey = ({String name, String artist});

bool _sameArtist(String wanted, String candidate) {
  final a = normalizeCatalogName(wanted);
  final b = normalizeCatalogName(candidate);
  if (a.isEmpty || b.isEmpty) return a == b;
  return a == b || a.contains(b) || b.contains(a);
}

MediaServerClient? _libraryClient(Ref ref) {
  if (ref.watch(isOfflineProvider)) return null;
  if (ref.watch(currentUserProvider) == null) return null;
  return ref.watch(mediaServerClientProvider);
}

final AutoDisposeFutureProviderFamily<LibraryItem?, String>
statsArtistMatchProvider = FutureProvider.autoDispose
    .family<LibraryItem?, String>((ref, name) async {
      final client = _libraryClient(ref);
      if (client == null) return null;
      return libraryArtistNamed(client, name);
    });

final AutoDisposeFutureProviderFamily<LibraryItem?, StatsItemKey>
statsAlbumMatchProvider = FutureProvider.autoDispose
    .family<LibraryItem?, StatsItemKey>((ref, key) async {
      final client = _libraryClient(ref);
      if (client == null) return null;
      final wanted = normalizeCatalogName(key.name);
      if (wanted.isEmpty) return null;
      try {
        final page = await client.searchAlbums(
          SearchQuery(term: key.name, limit: 20),
        );
        return page.items.firstWhereOrNull(
          (item) =>
              normalizeCatalogName(item.name) == wanted &&
              _sameArtist(key.artist, item.albumArtist ?? item.artistLabel),
        );
      } on Object {
        return null;
      }
    });

final AutoDisposeFutureProviderFamily<LibraryItem?, StatsItemKey>
statsSongMatchProvider = FutureProvider.autoDispose
    .family<LibraryItem?, StatsItemKey>((ref, key) async {
      final client = _libraryClient(ref);
      if (client == null) return null;
      final wanted = normalizeCatalogName(key.name);
      if (wanted.isEmpty) return null;
      try {
        final page = await client.searchSongs(
          SearchQuery(term: key.name, limit: 30),
        );
        return page.items.firstWhereOrNull(
          (item) =>
              normalizeCatalogName(item.name) == wanted &&
              _sameArtist(key.artist, item.artistLabel),
        );
      } on Object {
        return null;
      }
    });
