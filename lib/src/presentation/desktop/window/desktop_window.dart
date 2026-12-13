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

/// The window operations the title bar needs. Tests use [DesktopWindow.none].
abstract class DesktopWindow {
  const DesktopWindow();

  static const DesktopWindow none = _NoWindow();

  TitleBarStyleKind get style;
  ValueListenable<bool> get maximised;
  Future<void> minimise();
  Future<void> toggleMaximise();
  Future<void> close();
  Future<void> startDragging();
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
