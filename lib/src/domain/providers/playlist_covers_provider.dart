import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';
import 'package:jplayer/src/data/providers/playlist_cover_database_provider.dart';
import 'package:jplayer/src/data/storages/playlist_cover_database.dart';
import 'package:jplayer/src/data/storages/playlist_cover_files.dart';
import 'package:jplayer/src/domain/models/models.dart';

typedef PlaylistCover = ({PlaylistCoverDesign design, File file});

typedef PlaylistCoverRenderer =
    Future<Uint8List> Function(
      PlaylistCoverDesign design, {
      Uint8List? background,
    });

/// A cover taken aside, to put back when the change after it is undone.
typedef PlaylistCoverSnapshot = ({
  PlaylistCoverDesign design,
  Uint8List finished,
  Uint8List? background,
});

class PlaylistCoversNotifier extends StateNotifier<Map<String, PlaylistCover>> {
  PlaylistCoversNotifier(
    this._database,
    this._files, {
    PlaylistCoverRenderer? render,
    DateTime Function()? now,
  }) : _render = render ?? renderPlaylistCover,
       _now = now ?? DateTime.now,
       super(const {}) {
    restored = _restore();
  }

  final PlaylistCoverDatabase _database;
  final PlaylistCoverFiles _files;
  final PlaylistCoverRenderer _render;
  final DateTime Function() _now;

  late final Future<void> restored;

  /// Every playlist but the endless mix, which is not one to open.
  static bool canCustomize(String playlistId) =>
      !EphemeralPlaylistId.isDrift(playlistId);

  PlaylistCoverDesign? designOf(String playlistId) =>
      state[EphemeralPlaylistId.coverKey(playlistId)]?.design;

  Future<void> _restore() async {
    final loaded = await _load();
    if (mounted && loaded != null && loaded.isNotEmpty) {
      state = {...loaded, ...state};
    }
  }

  Future<void> reload() async {
    final userId = _database.userId;
    final loaded = await _load();
    if (!mounted || userId == null || loaded == null) return;
    final previous = state;
    state = loaded;
    for (final playlistId in {...previous.keys, ...loaded.keys}) {
      final kept = loaded[playlistId]?.file;
      if (kept?.path == previous[playlistId]?.file.path) continue;
      await _files.deleteOthers(
        serverId: _database.serverId,
        userId: userId,
        playlistId: playlistId,
        keep: kept,
      );
    }
  }

  Future<Map<String, PlaylistCover>?> _load() async {
    final userId = _database.userId;
    if (userId == null) return null;
    final List<StoredPlaylistCover> stored;
    try {
      stored = await _database.all();
    } on Object {
      return null;
    }
    // Of several covers a daily playlist had under the IDs of different days,
    // the last one made stays.
    final newest = <String, StoredPlaylistCover>{};
    for (final cover in stored) {
      if (!canCustomize(cover.playlistId)) continue;
      final key = EphemeralPlaylistId.coverKey(cover.playlistId);
      final other = newest[key];
      if (other == null || cover.updatedAt.isAfter(other.updatedAt)) {
        newest[key] = cover;
      }
    }
    final loaded = <String, PlaylistCover>{};
    for (final MapEntry(:key, value: cover) in newest.entries) {
      try {
        final file = await _fileFor(userId, key, cover.updatedAt);
        if (cover.playlistId != key) await _rename(userId, cover, key, file);
        if (!file.existsSync()) {
          final background = await _read(_files.backgroundOf(file));
          // A picture this device does not have, chosen on another one: the
          // design stays, and the playlist shows the cover it had without.
          if (cover.design.hasPicture && background == null) continue;
          await _files.write(
            file,
            await _render(cover.design, background: background),
          );
        }
        loaded[key] = (design: cover.design, file: file);
      } on Object {
        continue;
      }
    }
    for (final cover in stored) {
      final key = EphemeralPlaylistId.coverKey(cover.playlistId);
      if (cover.playlistId == key || newest[key] == cover) continue;
      await _drop(userId, cover.playlistId);
    }
    return loaded;
  }

  /// Forgets what is kept under [id] itself.
  Future<void> _drop(String userId, String id) async {
    await _database.delete(id);
    await _files.deleteOthers(
      serverId: _database.serverId,
      userId: userId,
      playlistId: id,
    );
  }

  /// Moves [cover], kept under the ID of one day, to [key].
  Future<void> _rename(
    String userId,
    StoredPlaylistCover cover,
    String key,
    File file,
  ) async {
    final before = await _fileFor(userId, cover.playlistId, cover.updatedAt);
    if (before.existsSync()) await _files.write(file, before.readAsBytesSync());
    await _database.save((
      playlistId: key,
      design: cover.design,
      updatedAt: cover.updatedAt,
    ));
    await _drop(userId, cover.playlistId);
  }

  static Future<Uint8List?> _read(File file) async {
    try {
      return await file.readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  /// The background picture of the cover of [playlistId], without sign and
  /// words; null when it has none or an earlier version did not keep it.
  Future<Uint8List?> backgroundOf(String playlistId) async {
    final cover = state[EphemeralPlaylistId.coverKey(playlistId)];
    if (cover == null || !cover.design.hasPicture) return null;
    return _read(_files.backgroundOf(cover.file));
  }

  /// Keeps [design] as the cover of [playlistId]. [background] is the picture
  /// of a design that has one; without it, the one kept before is used.
  Future<void> save(
    String playlistId,
    PlaylistCoverDesign design, {
    Uint8List? background,
  }) async {
    if (_database.userId == null) throw StateError('no signed-in user');
    if (!canCustomize(playlistId)) {
      throw StateError('$playlistId has no cover to change');
    }
    var picture = design.hasPicture ? background : null;
    if (design.hasPicture && picture == null) {
      if (designOf(playlistId)?.sameBackground(design) ?? false) {
        picture = await backgroundOf(playlistId);
      }
      if (picture == null) throw StateError('the picture is missing');
    }
    await _keep(playlistId, (
      design: design,
      finished: await _render(design, background: picture),
      background: picture,
    ));
  }

  Future<void> _keep(String playlistId, PlaylistCoverSnapshot cover) async {
    final userId = _database.userId;
    if (userId == null) return;
    final key = EphemeralPlaylistId.coverKey(playlistId);
    final updatedAt = _now();
    final file = await _fileFor(userId, key, updatedAt);
    if (cover.background case final background?) {
      await _files.write(_files.backgroundOf(file), background);
    }
    await _files.write(file, cover.finished);
    await _database.save((
      playlistId: key,
      design: cover.design,
      updatedAt: updatedAt,
    ));
    if (mounted) {
      state = {...state, key: (design: cover.design, file: file)};
    }
    await _files.deleteOthers(
      serverId: _database.serverId,
      userId: userId,
      playlistId: key,
      keep: file,
    );
  }

  /// The cover [playlistId] has now, for [putBack]; null when it has none of
  /// its own.
  Future<PlaylistCoverSnapshot?> snapshot(String playlistId) async {
    final cover = state[EphemeralPlaylistId.coverKey(playlistId)];
    if (cover == null) return null;
    final finished = await _read(cover.file);
    if (finished == null) return null;
    return (
      design: cover.design,
      finished: finished,
      background: await backgroundOf(playlistId),
    );
  }

  /// Gives [playlistId] the cover it had at [before], or none.
  Future<void> putBack(String playlistId, PlaylistCoverSnapshot? before) =>
      before == null ? remove(playlistId) : _keep(playlistId, before);

  Future<void> remove(String playlistId) async {
    final userId = _database.userId;
    if (userId == null) return;
    final key = EphemeralPlaylistId.coverKey(playlistId);
    if (mounted && state.containsKey(key)) {
      state = {...state}..remove(key);
    }
    await _drop(userId, key);
  }

  Future<File> _fileFor(
    String userId,
    String playlistId,
    DateTime updatedAt,
  ) => _files.fileFor(
    serverId: _database.serverId,
    userId: userId,
    playlistId: playlistId,
    updatedAt: updatedAt,
  );
}

final ProviderFamily<File?, String> customPlaylistCoverProvider =
    Provider.family<File?, String>(
      (ref, playlistId) => ref.watch(
        playlistCoversProvider.select(
          (covers) => covers[EphemeralPlaylistId.coverKey(playlistId)]?.file,
        ),
      ),
    );

final playlistCoverFilesProvider = Provider<PlaylistCoverFiles>(
  (ref) => PlaylistCoverFiles(),
);

final playlistCoversProvider =
    StateNotifierProvider<PlaylistCoversNotifier, Map<String, PlaylistCover>>(
      (ref) => PlaylistCoversNotifier(
        ref.watch(playlistCoverDatabaseProvider),
        ref.watch(playlistCoverFilesProvider),
      ),
    );
