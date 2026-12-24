import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/forward_cache_provider.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// What Rondo keeps on the phone, in bytes.
typedef StorageUse = ({int saved, int savedSongs, int recent, int covers});

extension StorageUseTotal on StorageUse {
  int get total => saved + recent + covers;
}

/// Where the covers are, for tests to replace.
final coversDirectoryProvider = FutureProvider.autoDispose<Directory>(
  (ref) async => Directory(
    path.join((await getTemporaryDirectory()).path, ArtworkCache.key),
  ),
);

final storageUseProvider = FutureProvider.autoDispose<StorageUse>((ref) async {
  // Songs come and go while the page is open.
  ref.watch(forwardCacheProvider);
  final songs = await ref.watch(downloadDatabaseProvider).getDownloadedSongs();
  final recent = await ref.watch(queueCacheDatabaseProvider).totalBytes();
  final covers = await ref.watch(coversDirectoryProvider.future);
  var coverBytes = 0;
  if (covers.existsSync()) {
    await for (final file in covers.list(recursive: true)) {
      if (file is File) coverBytes += (await file.stat()).size;
    }
  }
  return (
    saved: songs.fold(0, (sum, song) => sum + song.sizeInBytes),
    savedSongs: songs.length,
    recent: recent,
    covers: coverBytes,
  );
});
