import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' show max;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/desktop/window/window_placement.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

/// The real window, through `window_manager`. It remembers its size and place.
class ManagedWindow extends DesktopWindow with WindowListener {
  ManagedWindow._(this._placement);

  final WindowPlacement _placement;
  final ValueNotifier<bool> _maximised = ValueNotifier(false);
  Timer? _save;

  static Future<ManagedWindow> open(SharedPreferences prefs) async {
    await windowManager.ensureInitialized();
    final placement = WindowPlacement(prefs);
    final saved = placement.size ?? DeskMetrics.defaultWindow;
    final size = Size(
      max(saved.width, DeskMetrics.minWindow.width),
      max(saved.height, DeskMetrics.minWindow.height),
    );
    // Wayland does not let a window choose its position.
    final wayland =
        Platform.isLinux && Platform.environment['WAYLAND_DISPLAY'] != null;
    final position = wayland ? null : await _onScreen(placement.position);

    final window = ManagedWindow._(placement);
    await windowManager.waitUntilReadyToShow(
      WindowOptions(
        size: size,
        minimumSize: DeskMetrics.minWindow,
        center: position == null,
        title: 'Rondo',
        titleBarStyle: TitleBarStyle.hidden,
        windowButtonVisibility: Platform.isMacOS,
      ),
      () async {
        if (position != null) await windowManager.setPosition(position);
        await windowManager.show();
        await windowManager.focus();
      },
    );
    window._maximised.value = await windowManager.isMaximized();
    windowManager.addListener(window);
    return window;
  }

  /// [saved], if its title bar is still on one of the screens.
  static Future<Offset?> _onScreen(Offset? saved) async {
    if (saved == null) return null;
    try {
      final grab = saved + const Offset(80, 16);
      for (final display in await screenRetriever.getAllDisplays()) {
        final origin = display.visiblePosition ?? Offset.zero;
        final area = display.visibleSize ?? display.size;
        if ((origin & area).contains(grab)) return saved;
      }
    } on Object catch (error) {
      debugPrint('[Window] checking the saved position failed: $error');
    }
    return null;
  }

  @override
  TitleBarStyleKind get style => Platform.isMacOS
      ? TitleBarStyleKind.mac
      : Platform.isWindows
      ? TitleBarStyleKind.windows
      : TitleBarStyleKind.linux;

  @override
  ValueListenable<bool> get maximised => _maximised;

  @override
  Future<void> minimise() => windowManager.minimize();

  @override
  Future<void> toggleMaximise() async => await windowManager.isMaximized()
      ? windowManager.unmaximize()
      : windowManager.maximize();

  @override
  Future<void> close() => windowManager.close();

  @override
  Future<void> startDragging() => windowManager.startDragging();

  @override
  void onWindowMaximize() => _maximised.value = true;

  @override
  void onWindowUnmaximize() => _maximised.value = false;

  @override
  void onWindowResize() => _saveSoon();

  @override
  void onWindowMove() => _saveSoon();

  // Linux sends no "resized" event at the end of a drag, so settle first.
  void _saveSoon() {
    _save?.cancel();
    _save = Timer(const Duration(milliseconds: 500), () async {
      if (await windowManager.isMaximized()) return;
      await _placement.save(
        await windowManager.getSize(),
        await windowManager.getPosition(),
      );
    });
  }
}
