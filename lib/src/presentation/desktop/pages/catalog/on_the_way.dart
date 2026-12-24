import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/lidarr_import_watcher.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:optional_features/optional_features.dart';

const onTheWayPath = '/on-the-way';

/// What Lidarr is doing with an album.
enum OnTheWayState { searching, waiting, downloading, paused, importing, stuck }

/// One album Lidarr is fetching.
@immutable
class OnTheWayAlbum {
  const OnTheWayAlbum({
    required this.title,
    required this.state,
    this.albumId,
    this.artist,
    this.year,
    this.foreignAlbumId,
    this.progress = 0,
    this.timeLeft,
  });

  final int? albumId;
  final String title;
  final String? artist;
  final int? year;
  final String? foreignAlbumId;
  final OnTheWayState state;

  /// Between 0 and 1.
  final double progress;
  final Duration? timeLeft;
}

/// The state of an album from its downloads in Lidarr's queue.
OnTheWayState onTheWayState(Iterable<LidarrQueueItem> items) {
  final stages = {for (final item in items) item.downloadState?.toLowerCase()};
  final statuses = {for (final item in items) item.status?.toLowerCase()};
  if (stages.any(
        (stage) => stage == 'importblocked' || stage == 'importfailed',
      ) ||
      statuses.any((status) => status == 'failed' || status == 'warning')) {
    return OnTheWayState.stuck;
  }
  if (stages.any(
    (stage) => stage == 'importpending' || stage == 'importing',
  )) {
    return OnTheWayState.importing;
  }
  if (statuses.contains('downloading')) return OnTheWayState.downloading;
  if (statuses.contains('paused')) return OnTheWayState.paused;
  if (statuses.contains('completed')) return OnTheWayState.importing;
  return OnTheWayState.waiting;
}

/// Groups Lidarr's queue by album; albums sent from here that Lidarr hasn't
/// found yet ([pending]) come after it.
List<OnTheWayAlbum> onTheWayAlbums(
  List<LidarrQueueItem> queue,
  Map<int, LidarrAlbum> albums, {
  Iterable<int> pending = const [],
}) {
  final groups = <Object, List<LidarrQueueItem>>{};
  for (final item in queue) {
    (groups[item.albumId ?? 'queue:${item.id}'] ??= []).add(item);
  }
  return [
    for (final MapEntry(key: id, value: items) in groups.entries)
      () {
        final album = albums[id];
        final size = items.fold<double>(0, (sum, item) => sum + item.size);
        final left = items.fold<double>(0, (sum, item) => sum + item.sizeLeft);
        final times = [for (final item in items) ?item.timeLeft];
        return OnTheWayAlbum(
          albumId: items.first.albumId,
          title: album?.title ?? items.first.title,
          artist: album?.artist?.name,
          year: album?.releaseDate?.year,
          foreignAlbumId: album?.foreignAlbumId,
          state: onTheWayState(items),
          progress: size <= 0 ? 0 : ((size - left) / size).clamp(0, 1),
          timeLeft: times.isEmpty
              ? null
              : times.reduce((a, b) => a > b ? a : b),
        );
      }(),
    for (final id in pending)
      if (!groups.containsKey(id))
        if (albums[id] case final album?)
          if (!album.isDownloaded)
            OnTheWayAlbum(
              albumId: id,
              title: album.title,
              artist: album.artist?.name,
              year: album.releaseDate?.year,
              foreignAlbumId: album.foreignAlbumId,
              state: OnTheWayState.searching,
            ),
  ];
}

/// How often the list asks Lidarr again while something shows it.
@visibleForTesting
const onTheWayInterval = Duration(seconds: 15);

final _albumsProvider = Provider<Map<int, LidarrAlbum>>((ref) {
  ref.watch(lidarrClientProvider);
  return {};
});

/// What the user's Lidarr is fetching. Empty without a Lidarr.
final AutoDisposeFutureProvider<List<OnTheWayAlbum>> onTheWayProvider =
    FutureProvider.autoDispose<List<OnTheWayAlbum>>((ref) async {
      final client = ref.watch(lidarrClientProvider);
      if (client == null) return const [];
      final timer = Timer(onTheWayInterval, ref.invalidateSelf);
      ref.onDispose(timer.cancel);
      final known = ref.read(_albumsProvider);
      final pending = ref.read(lidarrImportWatcherProvider).pending;
      final queue = await client.queue();
      final wanted = {...pending, for (final item in queue) ?item.albumId};
      await Future.wait([
        for (final id in wanted)
          if (!known.containsKey(id))
            () async {
              try {
                if (await client.album(id) case final album?) known[id] = album;
              } on Object {
                // The row then shows the download's own name.
              }
            }(),
      ]);
      return onTheWayAlbums(queue, known, pending: pending);
    });

/// "on the way" or "searching" for a catalogue album Lidarr has in hand.
String? onTheWayLabel(S s, WidgetRef ref, CatalogAlbum album) {
  if (ref.watch(lidarrClientProvider) == null) return null;
  final title = normalizeCatalogName(album.title);
  final artist = normalizeCatalogName(album.artistName ?? '');
  final found = ref
      .watch(onTheWayProvider)
      .valueOrNull
      ?.where(
        (item) =>
            normalizeCatalogName(item.title) == title &&
            (artist.isEmpty ||
                normalizeCatalogName(item.artist ?? '') == artist),
      )
      .firstOrNull;
  return switch (found?.state) {
    null => null,
    OnTheWayState.searching => s.searchingShort,
    _ => s.onTheWayShort,
  };
}
