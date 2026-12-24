import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/services/album_cover_store.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where the covers are that were picked in the check-up.
final chosenCoversDirectoryProvider = Provider<Future<Directory> Function()>(
  (ref) =>
      () async => Directory(
        p.join((await getApplicationSupportDirectory()).path, 'album_covers'),
      ),
);

/// Covers picked for albums the server has none for, by album id. They are
/// kept on this device; the server's files stay as they are.
class ChosenCovers extends StateNotifier<Map<String, File>> {
  ChosenCovers(this._directory, this._serverId) : super(const {}) {
    ready = _restore();
  }

  final Future<Directory> Function() _directory;
  final String? _serverId;
  late final Future<void> ready;

  Future<Directory?> _folder() async {
    final serverId = _serverId;
    if (serverId == null) return null;
    final name = sha1
        .convert(utf8.encode(serverId))
        .toString()
        .substring(0, 16);
    return Directory(p.join((await _directory()).path, name));
  }

  Future<void> _restore() async {
    try {
      final folder = await _folder();
      if (folder == null || !folder.existsSync()) return;
      final found = <String, File>{};
      await for (final entry in folder.list()) {
        final name = p.basename(entry.path);
        final cut = name.lastIndexOf('.');
        if (entry is! File || cut < 1 || name.endsWith('.tmp')) continue;
        try {
          found[utf8.decode(base64Url.decode(name.substring(0, cut)))] = entry;
        } on FormatException {
          continue;
        }
      }
      if (mounted && found.isNotEmpty) state = {...found, ...state};
    } on Object catch (error) {
      debugPrint('[Covers] chosen covers unreadable: $error');
    }
  }

  /// False when [bytes] aren't a picture.
  Future<bool> set(String albumId, List<int> bytes) async {
    final folder = await _folder();
    if (folder == null || !AlbumCoverStore.isPicture(bytes)) return false;
    await folder.create(recursive: true);
    final file = File(
      p.join(folder.path, '${base64Url.encode(utf8.encode(albumId))}.cover'),
    );
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(file.path);
    if (mounted) state = {...state, albumId: file};
    return true;
  }
}

final chosenCoversProvider =
    StateNotifierProvider<ChosenCovers, Map<String, File>>(
      (ref) => ChosenCovers(
        ref.watch(chosenCoversDirectoryProvider),
        ref.watch(currentServerIdProvider),
      ),
    );
