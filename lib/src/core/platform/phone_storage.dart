import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/config/app_identity.dart';

/// Room on the storage the app keeps its music on, in bytes.
typedef PhoneRoom = ({int free, int total});

abstract final class PhoneStorage {
  static const _channel = MethodChannel(
    '${AppIdentity.androidPackage}/phone_storage',
  );

  /// Null where the system isn't asked (anything but Android).
  static Future<PhoneRoom?> room() async {
    if (!Platform.isAndroid) return null;
    try {
      final answer = await _channel.invokeMapMethod<String, int>('room');
      final free = answer?['free'];
      final total = answer?['total'];
      return free == null || total == null ? null : (free: free, total: total);
    } on PlatformException catch (error) {
      debugPrint('[storage] room unknown: $error');
    } on MissingPluginException catch (error) {
      debugPrint('[storage] room unknown: $error');
    }
    return null;
  }
}
