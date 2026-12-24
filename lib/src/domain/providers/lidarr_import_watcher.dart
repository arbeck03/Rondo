import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/domain/providers/search_items_providers.dart';
import 'package:optional_features/lidarr.dart';

/// Follows albums sent to Lidarr until Lidarr has imported them, then brings
/// them into the library views. What is asked for is kept in
/// [onTheWayProvider], so it goes on after a restart.
///
/// While anything is pending it asks Lidarr every [interval], less often once
/// everything has been waiting for hours, and refreshes
/// the Lidarr status shown on catalogue pages, so download progress moves.
/// When an album is imported it asks the media server to rescan (only an
/// admin may; others wait for the server's own scan) and refreshes search
/// and the "not in your library" lists, once now and once after
/// [settleDelay] to give the scan time.
class LidarrImportWatcher {
  LidarrImportWatcher(
    this._ref, {
    this.interval = const Duration(minutes: 1),
    this.settleDelay = const Duration(seconds: 45),
    Future<void> Function()? scanLibrary,
  }) : _scanLibrary = scanLibrary;

  final Ref _ref;
  final Duration interval;
  final Duration settleDelay;
  final Future<void> Function()? _scanLibrary;
  final _pending = <int>{};
  Timer? _timer;
  Timer? _settle;
  var _polling = false;
  var _ticks = 0;
  final _artistTries = <int, int>{};

  Set<int> get pending => Set.unmodifiable(_pending);

  void watch(int albumId) {
    if (albumId <= 0) return;
    _pending.add(albumId);
    _timer ??= Timer.periodic(interval, (_) => unawaited(_tick()));
  }

  /// Follows what was asked for before the app was closed.
  void resume() {
    // Whatever was followed belonged to another user's Lidarr.
    _stop();
    final list = _ref.read(onTheWayProvider);
    if (list.artists.isEmpty && list.waiting.isEmpty) return;
    for (final album in list.waiting) {
      _pending.add(album.lidarrId!);
    }
    _timer ??= Timer.periodic(interval, (_) => unawaited(_tick()));
    unawaited(poll());
  }

  /// Follows the albums of an artist Lidarr was just asked to get.
  void watchArtist() =>
      _timer ??= Timer.periodic(interval, (_) => unawaited(_tick()));

  Future<void> _tick() async {
    _ticks++;
    final list = _ref.read(onTheWayProvider);
    final now = DateTime.now();
    final lively =
        list.artists.isNotEmpty ||
        list.waiting.any(
          (album) =>
              album.stage == WayStage.downloading ||
              now.difference(album.since) < const Duration(hours: 2),
        );
    if (lively || list.waiting.isEmpty || _ticks % 15 == 0) await poll();
  }

  /// Asks Lidarr now.
  Future<void> poll() async {
    if (_polling) return;
    final client = _ref.read(lidarrClientProvider);
    if (client == null) {
      _stop();
      return;
    }
    _polling = true;
    try {
      final way = _ref.read(onTheWayProvider.notifier);
      _pending.addAll(await _artistAlbums(client, way));
      final queue = await _queue(client);
      final imported = <int>[];
      for (final id in _pending.toList()) {
        try {
          final album = await client.album(id);
          if (album == null || album.isDownloaded) imported.add(id);
          if (album == null) {
            way.gone(id);
          } else if (queue != null || album.isDownloaded) {
            way.checked(album, queue?[id]);
          }
        } on LidarrException catch (error) {
          debugPrint('[Lidarr] checking album $id failed: $error');
        }
      }
      _ref
        ..invalidate(lidarrAlbumStatusProvider)
        ..invalidate(lidarrArtistAlbumsProvider);
      if (imported.isNotEmpty) {
        _pending.removeAll(imported);
        await _scan();
        _refreshLibrary();
        _settle?.cancel();
        _settle = Timer(settleDelay, _refreshLibrary);
      }
      if (_pending.isEmpty && _ref.read(onTheWayProvider).artists.isEmpty) {
        _stopPolling();
      }
    } finally {
      _polling = false;
    }
  }

  /// By album; null when Lidarr didn't answer.
  Future<Map<int, LidarrQueueItem>?> _queue(LidarrClient client) async {
    if (_pending.isEmpty) return const {};
    try {
      return {
        for (final item in await client.queue())
          if (item.albumId case final id?) id: item,
      };
    } on LidarrException catch (error) {
      debugPrint('[Lidarr] reading the queue failed: $error');
      return null;
    }
  }

  /// The albums of artists added whole. Lidarr lists them a little after it
  /// was asked.
  Future<List<int>> _artistAlbums(
    LidarrClient client,
    OnTheWayNotifier way,
  ) async {
    final found = <int>[];
    for (final artist in _ref.read(onTheWayProvider).artists) {
      try {
        final albums = await client.albums(artistId: artist.lidarrId);
        found.addAll(await way.artistAlbums(artist, albums));
        // An artist Lidarr finds no albums for isn't asked about forever.
        final tries = (_artistTries[artist.lidarrId] ?? 0) + 1;
        _artistTries[artist.lidarrId] = tries;
        if (tries >= 60) way.artistGone(artist.lidarrId);
      } on LidarrException catch (error) {
        debugPrint('[Lidarr] albums of ${artist.name} failed: $error');
      }
    }
    return found;
  }

  Future<void> _scan() async {
    try {
      if (_scanLibrary case final scan?) return await scan();
      final server = _ref.read(mediaServerClientProvider);
      if (server is SubsonicClient && await server.isAdmin()) {
        await server.startScan();
      }
    } on Object catch (error) {
      debugPrint('[Lidarr] could not start a library scan: $error');
    }
  }

  void _refreshLibrary() => _ref
    ..invalidate(searchItemsProvider)
    ..invalidate(libraryAlbumTitlesProvider)
    ..invalidate(missingAlbumsProvider)
    ..invalidate(lidarrAlbumStatusProvider)
    ..invalidate(lidarrArtistAlbumsProvider);

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  void _stop() {
    _pending.clear();
    _stopPolling();
  }

  void dispose() {
    _stop();
    _settle?.cancel();
  }
}

/// Follows what is on the way whenever a Lidarr is connected.
final onTheWayResumeProvider = Provider<void>((ref) {
  if (ref.watch(lidarrClientProvider) == null) return;
  ref.watch(lidarrImportWatcherProvider).resume();
});

final lidarrImportWatcherProvider = Provider<LidarrImportWatcher>((ref) {
  final watcher = LidarrImportWatcher(ref);
  ref.onDispose(watcher.dispose);
  return watcher;
});
