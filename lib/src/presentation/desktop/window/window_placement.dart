import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The window's last size and position.
class WindowPlacement {
  const WindowPlacement(this._prefs);

  final SharedPreferences _prefs;

  static const _width = 'window_width';
  static const _height = 'window_height';
  static const _x = 'window_x';
  static const _y = 'window_y';

  Size? get size {
    final width = _prefs.getDouble(_width);
    final height = _prefs.getDouble(_height);
    return width == null || height == null ? null : Size(width, height);
  }

  Offset? get position {
    final x = _prefs.getDouble(_x);
    final y = _prefs.getDouble(_y);
    return x == null || y == null ? null : Offset(x, y);
  }

  Future<void> save(Size size, Offset position) async {
    await _prefs.setDouble(_width, size.width);
    await _prefs.setDouble(_height, size.height);
    await _prefs.setDouble(_x, position.dx);
    await _prefs.setDouble(_y, position.dy);
  }
}
