import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';

/// Tracks of an album download that have not had their turn yet, by ID.
final queuedDownloadsProvider = StateProvider<Set<String>>((ref) => const {});

/// The item IDs known for the tracks of a browsed album, by track key: what a
/// download of each is filed under.
final AutoDisposeFutureProviderFamily<Map<CatalogKey, String>, CatalogKey>
catalogTrackIdsProvider = FutureProvider.autoDispose
    .family<Map<CatalogKey, String>, CatalogKey>((ref, key) async {
      // A download starting or finishing means an ID may have been found.
      ref
        ..watch(downloadsRevisionProvider)
        ..watch(downloadActivityProvider)
        ..watch(queuedDownloadsProvider);
      final owned = ref.watch(ownedTracksProvider(key)).valueOrNull?.owned;
      final detail = await ref.watch(catalogAlbumProvider(key).future);
      final resolver = ref.read(octoProvider.notifier).session?.resolver;
      if (detail == null) return const {};
      final queries = ExternalPlaybackNotifier.queriesOf(detail);
      return {
        for (final (index, track) in detail.tracks.indexed)
          track.key:
              ?(owned?[track.key]?.id ??
              await resolver?.cached(queries[index])),
      };
    });
