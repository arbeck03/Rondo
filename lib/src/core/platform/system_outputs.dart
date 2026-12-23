import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/config/app_identity.dart';

/// Android's own output switcher: Bluetooth, wired headphones and whatever
/// else the phone knows about.
abstract final class SystemOutputs {
  static const _channel = MethodChannel(
    '${AppIdentity.androidPackage}/system_outputs',
  );

  /// Opens it; false when this phone has none.
  static Future<bool> open() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('open') ?? false;
    } on PlatformException catch (error) {
      debugPrint('[outputs] switcher unavailable: $error');
    } on MissingPluginException catch (error) {
      debugPrint('[outputs] switcher unavailable: $error');
    }
    return false;
  }
}
