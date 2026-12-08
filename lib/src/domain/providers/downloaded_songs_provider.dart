import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';

/// Every downloaded song, newest first: on its own, from an album or from a
/// playlist alike.
final downloadedSongsProvider = FutureProvider<List<DownloadedSong>>((ref) {
  ref.watch(downloadsRevisionProvider);
  return ref.watch(downloadDatabaseProvider).getCompletedSongs();
});

final standaloneDownloadedSongsProvider = FutureProvider<List<DownloadedSong>>((
  ref,
) {
  ref.watch(downloadsRevisionProvider);
  return ref.watch(downloadDatabaseProvider).getStandaloneSongs();
});
