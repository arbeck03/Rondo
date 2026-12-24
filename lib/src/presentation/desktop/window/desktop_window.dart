import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who draws the window buttons, by the "Title bars per platform" board.
enum TitleBarStyleKind {
  /// Traffic lights drawn by macOS over Rondo's bar.
  mac,
  windows,

  /// Rondo's own round buttons on Linux.
  linux,

  /// The desktop environment draws the title bar; Rondo keeps a toolbar.
  system,
}

enum WindowButton { minimise, maximise, close }

/// Which window buttons stand on which side of Rondo's own title bar.
@immutable
class WindowButtons {
  const WindowButtons({
    this.left = const [],
    this.right = WindowButton.values,
  });

  /// Reads a GTK layout such as `appmenu:minimize,maximize,close`. Names
  /// Rondo doesn't draw are left out; null when there is no close button to
  /// draw, as then the layout can't be used.
  static WindowButtons? parse(String layout) {
    final sides = layout.trim().replaceAll(RegExp("['\"]"), '').split(':');
    List<WindowButton> side(String names) => [
      for (final name in names.split(','))
        ?switch (name.trim()) {
          'minimize' => WindowButton.minimise,
          'maximize' => WindowButton.maximise,
          'close' => WindowButton.close,
          _ => null,
        },
    ];
    final buttons = WindowButtons(
      left: side(sides.first),
      right: sides.length > 1 ? side(sides[1]) : const [],
    );
    final all = [...buttons.left, ...buttons.right];
    return all.contains(WindowButton.close) ? buttons : null;
  }

  final List<WindowButton> left;
  final List<WindowButton> right;
}

/// The window operations the title bar needs. Tests use [DesktopWindow.none].
abstract class DesktopWindow {
  const DesktopWindow();

  static const DesktopWindow none = _NoWindow();

  TitleBarStyleKind get style;

  /// The buttons Rondo draws, in the desktop's own order on Linux.
  WindowButtons get buttons => const WindowButtons();
  ValueListenable<bool> get maximised;
  Future<void> minimise();
  Future<void> toggleMaximise();
  Future<void> close();
  Future<void> startDragging();

  /// Shows and focuses the window, from the tray or a second launch.
  Future<void> show() async {}

  /// Hides the window; the tray brings it back.
  Future<void> hide() async {}

  /// Closes the window for good, past [interceptClose].
  Future<void> quit() async {}

  /// Calls [onClose] instead of closing when the user closes the window.
  void interceptClose(Future<void> Function() onClose) {}

  /// The mini player: a small window, optionally above the others.
  Future<void> enterMini({required bool onTop}) async {}

  /// Back to the size the window had before [enterMini].
  Future<void> leaveMini() async {}

  Future<void> setAlwaysOnTop({required bool onTop}) async {}

  /// Linux: the desktop draws the title bar (true) or Rondo does.
  Future<void> useSystemTitleBar({required bool system}) async {}
}

class _NoWindow extends DesktopWindow {
  const _NoWindow();

  @override
  TitleBarStyleKind get style => TitleBarStyleKind.linux;

  @override
  ValueListenable<bool> get maximised => const _Never();

  @override
  Future<void> minimise() async {}

  @override
  Future<void> toggleMaximise() async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> startDragging() async {}
}

class _Never implements ValueListenable<bool> {
  const _Never();

  @override
  bool get value => false;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

final desktopWindowProvider = Provider<DesktopWindow>(
  (ref) => DesktopWindow.none,
);
