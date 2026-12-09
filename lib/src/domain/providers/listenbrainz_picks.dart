import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Fewer library matches than this and the playlist is left out.
const listenBrainzPicksMinimum = 8;

/// ListenBrainz's newest Daily Jams and Weekly Exploration for the user,
/// kept to songs in the library, as one playlist; null without an account,
/// offline, or with too few matches.
Future<MixPlan?> listenBrainzPicks(Ref ref, Recommender recommender) async {
  final account = ref.read(listenBrainzAccountProvider);
  final user = account.userName;
  if (user == null || user.isEmpty || ref.read(isOfflineProvider)) return null;
  final client = ref.read(listenBrainzStatsClientProvider);
  final token = account.isConnected ? account.token : null;
  try {
    final playlists = await client.playlistsCreatedFor(
      user,
      token: token,
      apiUrl: account.apiUrl,
    );
    final chosen = <({String title, String mbid})>[];
    for (final kind in const [
      'daily jams',
      'weekly exploration',
      'weekly jams',
    ]) {
      final match = playlists
          .where((p) => p.title.toLowerCase().startsWith(kind))
          .firstOrNull;
      if (match != null) chosen.add(match);
    }
    final songs = <LibraryItem>[];
    final seen = <String>{};
    for (final playlist in chosen) {
      final tracks = await client.playlistTracks(
        playlist.mbid,
        token: token,
        apiUrl: account.apiUrl,
      );
      for (final track in tracks) {
        final id = recommender.library.match(track);
        final song = id == null ? null : recommender.library.byId[id];
        if (song != null && seen.add(song.id)) songs.add(song);
      }
    }
    if (songs.length < listenBrainzPicksMinimum) return null;
    return MixPlan(
      slug: 'listenbrainz',
      name: 'ListenBrainz picks',
      description: 'From your ListenBrainz Daily Jams and Weekly Exploration',
      songs: songs.take(40).toList(),
    );
  } on Object catch (error) {
    debugPrint('[Recommendations] ListenBrainz picks failed: $error');
    return null;
  }
}
