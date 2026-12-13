import 'dart:io';

import 'package:path/path.dart' as p;

/// Why a picked folder can't take the downloads.
enum DownloadFolderProblem {
  /// The folder, or its "Rondo" folder, already holds other files.
  notEmpty,

  /// The new folder is inside the current one, or the other way round.
  nested,
}

/// The desktop's download folder. Rondo only ever moves the folder it owns:
/// a picked folder is used as it is when empty, otherwise a "Rondo" folder
/// inside it, so moving downloads can never take the user's own files.
abstract final class DownloadFolder {
  /// Shared preferences key of the chosen folder.
  static const preferenceKey = 'desktop.downloadFolder';

  static const ownFolderName = 'Rondo';

  /// Where downloads go when the user picks [picked], or why they can't.
  static Future<(String?, DownloadFolderProblem?)> targetFor(
    String picked, {
    required String current,
  }) async {
    final chosen = p.normalize(picked);
    final from = p.normalize(current);
    if (p.equals(chosen, from)) return (from, null);
    var target = chosen;
    if (!await _isEmpty(chosen)) {
      target = p.join(chosen, ownFolderName);
      if (!await _isEmpty(target)) {
        return (null, DownloadFolderProblem.notEmpty);
      }
    }
    if (p.equals(target, from) ||
        p.isWithin(from, target) ||
        p.isWithin(target, from)) {
      return (null, DownloadFolderProblem.nested);
    }
    return (target, null);
  }

  /// Moves everything in [from] into [to], which is empty or new. Renames
  /// where it can and copies across drives.
  static Future<void> move(String from, String to) async {
    final source = Directory(from);
    final target = Directory(to);
    await target.create(recursive: true);
    if (!source.existsSync()) return;
    await for (final entity in source.list()) {
      final destination = p.join(to, p.basename(entity.path));
      try {
        await entity.rename(destination);
      } on FileSystemException {
        await _copy(entity, destination);
        await entity.delete(recursive: true);
      }
    }
  }

  /// "~/Music/Rondo" for a folder in the home directory.
  static String display(String path, {String? home}) {
    final base =
        home ??
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'];
    if (base == null || base.isEmpty) return path;
    if (p.equals(path, base)) return '~';
    return p.isWithin(base, path)
        ? p.join('~', p.relative(path, from: base))
        : path;
  }

  static Future<bool> _isEmpty(String path) async {
    final directory = Directory(path);
    if (!directory.existsSync()) return true;
    return directory.list().isEmpty;
  }

  static Future<void> _copy(FileSystemEntity entity, String destination) async {
    if (entity is File) {
      await entity.copy(destination);
      return;
    }
    if (entity is Directory) {
      await Directory(destination).create(recursive: true);
      await for (final child in entity.list()) {
        await _copy(child, p.join(destination, p.basename(child.path)));
      }
    }
  }
}
