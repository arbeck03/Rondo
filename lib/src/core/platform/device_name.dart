import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/config/app_identity.dart';

/// What the user calls this device, such as "Pixel 8".
abstract final class DeviceName {
  static const _android = MethodChannel('${AppIdentity.androidPackage}/device');

  /// Null where the system doesn't tell.
  static Future<String?> read() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      final name = await _android.invokeMethod<String>('name');
      return name == null || name.trim().isEmpty ? null : name.trim();
    } on PlatformException catch (error) {
      debugPrint('[Queue] device name unavailable: $error');
    } on MissingPluginException catch (error) {
      debugPrint('[Queue] device name unavailable: $error');
    }
    return null;
  }
}
