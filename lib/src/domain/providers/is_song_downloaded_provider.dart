import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';

const _fallbackToSingleQuery = Object();

final _downloadedSongIdsProvider = FutureProvider<Set<String>?>((ref) async {
  ref.watch(downloadsRevisionProvider);
  try {
    return await ref.watch(downloadDatabaseProvider).songIds();
  } on Object {
    // Test mocks may only stub `isSongDownloaded` rather than `songIds`.
    return null;
  }
});

final FutureProviderFamily<bool, String> isSongDownloadedProvider =
    FutureProvider.family<bool, String>((ref, id) async {
  final cached = ref.watch(
    _downloadedSongIdsProvider.select((ids) {
      if (ids.isLoading) return null;
      final value = ids.valueOrNull;
      return value == null ? _fallbackToSingleQuery : value.contains(id);
    }),
  );
  if (cached is bool) return cached;
  if (cached == null) {
    final ids = await ref.watch(_downloadedSongIdsProvider.future);
    if (ids != null) return ids.contains(id);
  }
  ref.watch(downloadsRevisionProvider);
  return ref.watch(downloadDatabaseProvider).isSongDownloaded(id);
});
