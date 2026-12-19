import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/config/app_identity.dart';

/// What the tapped "new version" notification asks for.
enum UpdateLaunch { show, install }

/// The Android half of updating (`AppUpdate.kt`): the background check with
/// its notification, and the installer.
class UpdatePlatform {
  static const channel = MethodChannel(
    '${AppIdentity.androidPackage}/app_update',
  );

  bool get supported => !kIsWeb && Platform.isAndroid;

  /// [onLaunched]: a notification was tapped, see [takeLaunch].
  /// [onAnnounced]: the background check found a version while the app is
  /// open. [onInstallFailed]: Android refused, or the user did (cancelled).
  void listen({
    required VoidCallback onLaunched,
    required VoidCallback onAnnounced,
    required void Function(String message, {required bool cancelled})
    onInstallFailed,
  }) {
    channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'launched':
          onLaunched();
        case 'announced':
          onAnnounced();
        case 'installFailed':
          final details = call.arguments as Map<Object?, Object?>;
          onInstallFailed(
            details['message']! as String,
            cancelled: details['cancelled']! as bool,
          );
      }
    });
  }

  /// Checks [url] in the background from now on; null stops that.
  Future<void> schedule(Uri? url) => _invoke('schedule', url?.toString());

  /// Asks to show notifications, once. [again] is for the user turning them
  /// on by hand: it opens Android's settings if it no longer asks.
  Future<void> askPermission({bool again = false}) =>
      _invoke('askPermission', again);

  /// What the app was opened for, once.
  Future<UpdateLaunch?> takeLaunch() async =>
      UpdateLaunch.values.asNameMap()[await _invoke<String>('takeLaunch')];

  /// The user knows about the announcement [id]: no notification for it.
  Future<void> seen(String id) => _invoke('seen', id);

  /// Hands the APK at [path] to Android. The app is closed when it succeeds.
  Future<void> install(String path) =>
      channel.invokeMethod<void>('install', path);

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      debugPrint('[Update] $method failed: $error');
    } on MissingPluginException catch (error) {
      debugPrint('[Update] $method unavailable: $error');
    }
    return null;
  }
}
