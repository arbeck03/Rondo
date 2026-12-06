import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/search_items_providers.dart';
import 'package:optional_features/lidarr.dart';

/// Follows albums sent to Lidarr in this session until Lidarr has imported
/// them, then brings them into the library views.
///
/// While anything is pending it asks Lidarr every [interval] and refreshes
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

  Set<int> get pending => Set.unmodifiable(_pending);

  void watch(int albumId) {
    if (albumId <= 0) return;
    _pending.add(albumId);
    _timer ??= Timer.periodic(interval, (_) => unawaited(poll()));
  }

  @visibleForTesting
  Future<void> poll() async {
    if (_polling) return;
    final client = _ref.read(lidarrClientProvider);
    if (client == null) {
      _stop();
      return;
    }
    _polling = true;
    try {
      final imported = <int>[];
      for (final id in _pending.toList()) {
        try {
          final album = await client.album(id);
          if (album == null || album.isDownloaded) imported.add(id);
        } on LidarrException catch (error) {
          debugPrint('[Lidarr] checking album $id failed: $error');
        }
      }
      _ref.invalidate(lidarrAlbumStatusProvider);
      if (imported.isNotEmpty) {
        _pending.removeAll(imported);
        await _scan();
        _refreshLibrary();
        _settle?.cancel();
        _settle = Timer(settleDelay, _refreshLibrary);
      }
      if (_pending.isEmpty) _stopPolling();
    } finally {
      _polling = false;
    }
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
    ..invalidate(lidarrAlbumStatusProvider);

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

final lidarrImportWatcherProvider = Provider<LidarrImportWatcher>((ref) {
  final watcher = LidarrImportWatcher(ref);
  ref.onDispose(watcher.dispose);
  return watcher;
});
