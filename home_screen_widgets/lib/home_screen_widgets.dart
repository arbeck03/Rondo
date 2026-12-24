import 'dart:typed_data';

import 'package:flutter/services.dart';

class HomeScreenWidgets {
  const HomeScreenWidgets({required this.appGroup});

  static const _channel = MethodChannel('home_screen_widgets');

  final String appGroup;

  Future<String?> directory() =>
      _channel.invokeMethod<String>('directory', {'appGroup': appGroup});

  Future<void> reload({
    required String androidProvider,
    required String iosKind,
  }) => _channel.invokeMethod('reload', {
    'androidProvider': androidProvider,
    'iosKind': iosKind,
  });

  /// Whether any of [androidProviders] is on the home screen (Android only).
  Future<bool> installed(List<String> androidProviders) async =>
      await _channel.invokeMethod<bool>('installed', {
        'androidProviders': androidProviders,
      }) ??
      false;

  Future<Int32List?> artwork({
    required String source,
    required String target,
    required int size,
  }) => _channel.invokeMethod<Int32List>('artwork', {
    'source': source,
    'target': target,
    'size': size,
  });
}
