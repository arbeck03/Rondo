import 'dart:io' show File;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/providers/chosen_covers_provider.dart';
import 'package:jplayer/src/domain/providers/missing_cover_lookup.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';

final imageServiceProvider = Provider<ImageService>((ref) {
  ref
    ..watch(playlistCoversProvider)
    ..watch(chosenCoversProvider);
  final customCoverCache = <String, File?>{};
  return ImageService(
    client: () => ref.read(mediaServerClientProvider),
    cacheManager: () => ArtworkCache.instance,
    customCover: (itemId) => customCoverCache.putIfAbsent(itemId, () {
      final file = ref.read(customPlaylistCoverProvider(itemId));
      // One that has gone missing gives way to the cover it replaced.
      return file != null && file.existsSync() ? file : null;
    }),
    chosenCover: (albumId) => ref.read(chosenCoversProvider)[albumId],
    coverLookup: (item) => deezerCoverFor(ref, item),
  );
});
