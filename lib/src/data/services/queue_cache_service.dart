import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/downloads/cache_downloader.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/services/album_cover_store.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/queue_cache_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:path/path.dart' as p;

class QueueCacheService {
  QueueCacheService({
    required QueueCacheDatabase database,
    required DownloadDatabase downloads,
    required CacheDownloader downloader,
    required String deviceId,
    AlbumCoverStore? covers,
  }) : _database = database,
       _downloads = downloads,
       _downloader = downloader,
       _deviceId = deviceId,
       _covers = covers ?? AlbumCoverStore();

  static const _coverSize = 512;

  final QueueCacheDatabase _database;
  final DownloadDatabase _downloads;
  final CacheDownloader _downloader;
  final String _deviceId;
  final AlbumCoverStore _covers;

  Future<String?> cache(
    LibraryItem song,
    MediaServerClient client, {
    StreamPreference preference = StreamPreference.original,
  }) async {
    if (song.isRadioStream) return null;
    try {
      final resolved = await client.resolveStreamSource(
        song,
        playSessionId: 'cache-$_deviceId-${song.id}',
        target: StreamTargetProfile.download().withPreference(preference),
      );
      final path = await _downloader.fetch(
        id: song.id,
        url: resolved.uri.toString(),
        fileName: DownloadPaths.fileName(song.id, resolved.outputContainer),
      );
      if (path == null) return null;
      final file = File(path);
      if (!file.existsSync() || file.lengthSync() == 0) {
        if (file.existsSync()) await file.delete();
        return null;
      }
      await _database.insert(song, file: file, quality: resolved.delivered);
      await _cacheCover(song, client);
      debugPrint('[QueueCache] cached "${song.name}"');
      return path;
    } on Object catch (error) {
      debugPrint('[QueueCache] "${song.name}" failed: $error');
      return null;
    }
  }

  Future<void> _cacheCover(LibraryItem song, MediaServerClient client) async {
    final albumId = song.albumId;
    if (albumId == null) return;
    try {
      await _covers.ensure(
        albumId,
        client.imageUri(song, size: _coverSize),
      );
    } on Object catch (error) {
      debugPrint('[QueueCache] cover for "${song.name}" failed: $error');
    }
  }

  Future<void> cancel(String id) async {
    try {
      await _downloader.cancel(id);
    } on Object catch (error) {
      debugPrint('[QueueCache] cancelling $id failed: $error');
    }
  }

  Future<void> enforceLimit(
    int limitBytes, {
    Set<String> keepIds = const {},
  }) async {
    var used = await _database.totalBytes();
    if (used <= limitBytes) return;
    for (final entry in await _database.leastRecentlyUsed(
      excludedIds: keepIds,
    )) {
      if (used <= limitBytes) break;
      await _database.delete(entry.id);
      used -= entry.sizeInBytes;
    }
  }

  Future<void> purge() async {
    await _database.deleteAll();
    await _deleteOrphanFiles();
  }

  Future<void> reconcile() async {
    await _database.deleteForeignServers();
    await _database.pruneMissing();
    await _deleteOrphanFiles();
    await _sweepCovers();
  }

  Future<void> _sweepCovers() async {
    try {
      final entries = await _database.detailedEntries();
      await _covers.sweepUnreferenced({
        for (final entry in entries)
          if (entry.item.albumId case final String albumId) albumId,
        ...await _downloads.downloadedAlbumIds(),
      });
    } on Object catch (error) {
      debugPrint('[QueueCache] sweeping covers failed: $error');
    }
  }

  Future<int> pruneMissing() => _database.pruneMissing();

  /// Version 1 (build 311) could save a server error as a cover; this one
  /// runs again after deleting those.
  static const _ownCoversMarker = '.covers-from-songs-2';

  /// Covers saved before 1.2.6 came from the album's picture, and Navidrome
  /// gives an album without a cover of its own a picture of the artist's
  /// folder, the same for all such albums. Saves each cover again from a
  /// song's own picture, where a song has one. Once, when it all worked.
  Future<void> refreshSavedCovers(MediaServerClient client) async {
    final root = DownloadPaths.root;
    if (root == null) return;
    final marker = File(p.join(root, _ownCoversMarker));
    try {
      final broken = await _covers.deleteBrokenCovers();
      if (broken > 0) debugPrint('[QueueCache] broken covers deleted: $broken');
    } on Object catch (error) {
      debugPrint('[QueueCache] checking covers failed: $error');
    }
    if (marker.existsSync()) return;
    try {
      final songs = [
        for (final entry in await _database.detailedEntries()) entry.item,
        for (final song in await _downloads.getDownloadedSongs()) song.item,
      ];
      final byAlbum = <String, LibraryItem>{};
      for (final song in songs) {
        final albumId = song.albumId;
        final art = song.images.primary;
        if (albumId == null || art == null || art.startsWith('al-')) continue;
        if (DownloadPaths.coverFile(albumId) == null) continue;
        byAlbum.putIfAbsent(albumId, () => song);
      }
      var done = true;
      for (final MapEntry(key: albumId, value: song) in byAlbum.entries) {
        final uri = client.imageUri(song, size: _coverSize);
        if (uri == null) continue;
        if (!await _covers.replace(albumId, uri)) done = false;
      }
      if (done) await marker.writeAsString('');
      debugPrint('[QueueCache] covers saved again: ${byAlbum.length}');
    } on Object catch (error) {
      debugPrint('[QueueCache] refreshing covers failed: $error');
    }
  }

  Future<void> _deleteOrphanFiles() async {
    try {
      final directory = Directory(await _downloader.directoryPath());
      if (!directory.existsSync()) return;
      final known = await _database.allFilePaths();
      for (final file in directory.listSync().whereType<File>()) {
        if (!known.contains(file.path)) await file.delete();
      }
    } on Object catch (error) {
      debugPrint('[QueueCache] sweeping stray files failed: $error');
    }
  }
}
