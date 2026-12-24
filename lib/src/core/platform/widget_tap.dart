import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// What was tapped on a home screen widget: "album:<id>" or "resume:<id>".
class WidgetTap {
  static const _channel = MethodChannel('org.arbeck03.rondo/widget_tap');

  /// Calls [onTap] for the tap that opened the app and for every later one.
  static void listen(void Function(String target) onTap) {
    if (!Platform.isAndroid) return;
    Future<void> take() async {
      final target = await _channel.invokeMethod<String>('take');
      if (target != null) onTap(target);
    }

    _channel.setMethodCallHandler((call) => take());
    unawaited(take());
  }
}
