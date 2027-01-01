import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';

typedef CoverFetcher = Future<List<int>?> Function(Uri uri);

class AlbumCoverStore {
  AlbumCoverStore({CoverFetcher? fetch}) : _fetch = fetch ?? _fetchOverHttp;

  final CoverFetcher _fetch;

  Future<File?> ensure(String albumId, Uri? uri) async {
    if (uri == null) return null;
    await DownloadPaths.init();
    final String? path;
    try {
      path = DownloadPaths.coverPath(albumId);
    } on Object catch (error) {
      debugPrint('[Covers] cover for $albumId refused: $error');
      return null;
    }
    if (path == null) return null;

    final file = File(path);
    if (file.existsSync() && file.lengthSync() > 0) {
      DownloadPaths.noteCoverPresence(albumId, file: file);
      return file;
    }

    try {
      final bytes = await _fetch(uri);
      if (bytes == null || !isPicture(bytes)) return null;
      await file.parent.create(recursive: true);
      if (!await DownloadPaths.isResolvedWithinRoot(file.parent.path)) {
        debugPrint('[Covers] cover for $albumId refused: $path escapes root');
        return null;
      }
      await file.writeAsBytes(bytes);
      DownloadPaths.noteCoverPresence(albumId, file: file);
      return file;
    } on Object catch (error) {
      debugPrint('[Covers] cover for $albumId failed: $error');
      if (file.existsSync()) await file.delete();
      DownloadPaths.noteCoverPresence(albumId);
      return null;
    }
  }

  /// Saves the cover of [albumId] again from [uri], over the one it has. The
  /// old file stays when the new one can't be fetched. False then.
  Future<bool> replace(String albumId, Uri uri) async {
    final file = DownloadPaths.coverFile(albumId);
    if (file == null) return true;
    try {
      final bytes = await _fetch(uri);
      if (bytes == null || !isPicture(bytes)) return false;
      final temporary = File('${file.path}.new');
      await temporary.writeAsBytes(bytes);
      await temporary.rename(file.path);
      return true;
    } on Object catch (error) {
      debugPrint('[Covers] refreshing $albumId failed: $error');
      return false;
    }
  }

  /// Whether [bytes] are a JPEG, PNG, GIF or WebP picture. A Subsonic server
  /// answers a failed cover request with 200 and a JSON or XML error, so the
  /// status alone doesn't tell.
  static bool isPicture(List<int> bytes) {
    bool starts(List<int> magic, [int at = 0]) {
      if (bytes.length < at + magic.length) return false;
      for (var i = 0; i < magic.length; i++) {
        if (bytes[at + i] != magic[i]) return false;
      }
      return true;
    }

    return starts(const [0xFF, 0xD8, 0xFF]) ||
        starts(const [0x89, 0x50, 0x4E, 0x47]) ||
        starts(const [0x47, 0x49, 0x46, 0x38]) ||
        (starts(const [0x52, 0x49, 0x46, 0x46]) &&
            starts(const [0x57, 0x45, 0x42, 0x50], 8));
  }

  /// Deletes saved covers that aren't pictures (a server error saved in
  /// their place), so the server's picture shows again. How many it deleted.
  Future<int> deleteBrokenCovers() async {
    final root = DownloadPaths.root;
    if (root == null) return 0;
    final directory = Directory(root);
    if (!directory.existsSync()) return 0;
    var deleted = 0;
    for (final entry in directory.listSync().whereType<Directory>()) {
      final cover = File(
        '${entry.path}${Platform.pathSeparator}${DownloadPaths.coverFileName}',
      );
      if (!cover.existsSync()) continue;
      try {
        final handle = await cover.open();
        final head = await handle.read(16);
        await handle.close();
        if (isPicture(head)) continue;
        await cover.delete();
        deleted++;
      } on Object catch (error) {
        debugPrint('[Covers] checking ${cover.path} failed: $error');
      }
    }
    if (deleted > 0) DownloadPaths.clearCoverCache();
    return deleted;
  }

  Future<void> sweepUnreferenced(Set<String> keepAlbumIds) async {
    final root = DownloadPaths.root;
    if (root == null) return;
    final directory = Directory(root);
    if (!directory.existsSync()) return;

    for (final entry in directory.listSync().whereType<Directory>()) {
      final albumId = entry.path.split(Platform.pathSeparator).last;
      if (keepAlbumIds.contains(albumId)) continue;
      final contents = entry.listSync().whereType<File>().toList();
      if (contents.isEmpty) continue;
      final onlyCover = contents.every(
        (file) =>
            file.path.split(Platform.pathSeparator).last ==
            DownloadPaths.coverFileName,
      );
      if (onlyCover) {
        await entry.delete(recursive: true);
        DownloadPaths.noteCoverPresence(albumId);
      }
    }
  }

  /// The picture at [uri], or null when there is none.
  static Future<List<int>?> fetch(Uri uri) => _fetchOverHttp(uri);

  static Future<List<int>?> _fetchOverHttp(Uri uri) async {
    final client = HttpClient();
    try {
      final response = await (await client.getUrl(uri)).close();
      final type = response.headers.contentType?.primaryType;
      if (response.statusCode != HttpStatus.ok ||
          (type != null && type != 'image')) {
        await response.drain<void>();
        return null;
      }
      final chunks = await response.toList();
      return [for (final chunk in chunks) ...chunk];
    } finally {
      client.close(force: true);
    }
  }
}
