import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/config/app_identity.dart';

/// The Android half of letters (`Letters.kt`): the background check with its
/// notification.
class LettersPlatform {
  static const channel = MethodChannel('${AppIdentity.androidPackage}/letters');

  bool get supported => !kIsWeb && Platform.isAndroid;

  /// [onTapped]: the notification was tapped, see [takeTap]. [onArrived]:
  /// the background check found a letter while the app is open.
  void listen({
    required VoidCallback onTapped,
    required VoidCallback onArrived,
  }) => channel.setMethodCallHandler((call) async {
    switch (call.method) {
      case 'tapped':
        onTapped();
      case 'arrived':
        onArrived();
    }
  });

  /// Looks for [slots] in the index at [url] from now on; null stops that.
  Future<void> watch(Uri? url, List<String> slots) =>
      _invoke('watch', {'url': url?.toString(), 'slots': slots});

  /// Whether the app was opened by the notification, once.
  Future<bool> takeTap() async => await _invoke<bool>('takeTap') ?? false;

  /// The letter [id] was read: no notification for it.
  Future<void> seen(String id) => _invoke('seen', id);

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      debugPrint('[Letters] $method failed: $error');
    } on MissingPluginException catch (error) {
      debugPrint('[Letters] $method unavailable: $error');
    }
    return null;
  }
}
