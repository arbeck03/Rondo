import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

/// Whether the last thing the user did was press a key or use a pointer.
/// Menus opened with the mouse don't ring their first row; opened from the
/// keyboard, they do, so the user can see where they are.
abstract final class DeskInput {
  static var _keyboard = true;
  static var _watching = false;

  static bool get lastWasKeyboard => _keyboard;

  static void watch() {
    if (_watching) return;
    _watching = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute((event) {
      if (event is PointerDownEvent) _keyboard = false;
    });
    HardwareKeyboard.instance.addHandler((event) {
      if (event is KeyDownEvent) _keyboard = true;
      return false;
    });
  }
}
