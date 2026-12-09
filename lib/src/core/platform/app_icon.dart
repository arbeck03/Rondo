import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/enums/enums.dart';

/// Tells Android which launcher icon fits the colour theme.
///
/// Dark themes get an icon on the theme's background with the logo in its
/// accent; light themes keep the default icon. Android swaps the icon the next
/// time the app leaves the screen (see `ThemedAppIcon.kt`).
abstract final class AppIcon {
  static const _android = MethodChannel(
    '${AppIdentity.androidPackage}/app_icon',
  );

  static Future<void> follow(ColorTheme theme) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _android.invokeMethod<void>('setTheme', theme.name);
    } on PlatformException catch (error) {
      debugPrint('[icon] theme icon unavailable: $error');
    } on MissingPluginException catch (error) {
      debugPrint('[icon] theme icon unavailable: $error');
    }
  }
}
