import 'dart:io';

import 'package:flutter/foundation.dart';

/// Free bytes on the disk that holds [path], asked of the system's own tools;
/// null when they don't say.
Future<int?> freeDiskSpace(String path) async {
  try {
    if (Platform.isWindows) {
      final result = await Process.run(
        'powershell',
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r'(Get-Item -LiteralPath $env:RONDO_FOLDER).PSDrive.Free',
        ],
        environment: {'RONDO_FOLDER': path},
      ).timeout(const Duration(seconds: 10));
      return int.tryParse('${result.stdout}'.trim());
    }
    if (Platform.isLinux || Platform.isMacOS) {
      final result = await Process.run(
        'df',
        ['-Pk', path],
        environment: {'LC_ALL': 'C'},
      ).timeout(const Duration(seconds: 10));
      return freeBytesOfDf('${result.stdout}');
    }
  } on Object catch (error) {
    debugPrint('[storage] free space unknown: $error');
  }
  return null;
}

/// The "Available" column of `df -Pk`, in bytes.
int? freeBytesOfDf(String output) {
  final lines = output.trim().split('\n');
  if (lines.length < 2) return null;
  // The name of a disk or folder may have spaces: count from the percentage.
  final match = RegExp(r'(\d+)\s+(-?\d+)\s+\d+%').firstMatch(lines.last);
  final free = int.tryParse(match?.group(2) ?? '');
  return free == null || free < 0 ? null : free * 1024;
}
