import 'package:flutter/foundation.dart';

/// Records operational problems in the app log (debugPrint is mirrored to the
/// on-device log). Nothing leaves the device.
class Diagnostics {
  const Diagnostics();

  Future<void> capture(
    Object error, {
    required String operation,
    StackTrace? stackTrace,
    Map<String, String> tags = const {},
    Map<String, Object?> extra = const {},
  }) async {
    debugPrint('[$operation] $error');
  }

  void trail(
    String message, {
    String category = 'app',
    Map<String, Object?> data = const {},
  }) {
    debugPrint('[$category] $message');
  }
}
