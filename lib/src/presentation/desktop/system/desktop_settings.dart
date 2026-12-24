import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What closing the window does.
enum CloseAction { tray, quit }

/// Who draws the title bar on Linux.
enum LinuxTitleBar { rondo, system }

/// Settings › Desktop: the window and the system rows of `D-SetDesktop`.
class DesktopSettings {
  const DesktopSettings({
    this.closeAction = CloseAction.tray,
    this.launchAtLogin = false,
    this.startMinimised = false,
    this.titleBar = LinuxTitleBar.rondo,
    this.miniOnTop = true,
    this.systemControls = true,
    this.notifySongChange = false,
    this.skipDuplicates = true,
    this.compactRows = false,
    this.scale = 100,
  });

  final CloseAction closeAction;
  final bool launchAtLogin;
  final bool startMinimised;
  final LinuxTitleBar titleBar;
  final bool miniOnTop;

  /// MPRIS, the Windows media overlay or macOS Now Playing; media keys
  /// reach Rondo through them. Read at start.
  final bool systemControls;

  /// Off by default, as on the board.
  final bool notifySongChange;

  /// Add to playlists leaves out the songs a playlist has already.
  final bool skipDuplicates;

  /// Lower song rows, a third more of them on screen.
  final bool compactRows;

  /// How large the window is drawn, one of [scales] in percent.
  final int scale;

  static const scales = [80, 90, 100, 110, 125, 150];

  static const _prefix = 'desktop.';

  // ignore: prefer_constructors_over_static_methods, it reads many keys.
  static DesktopSettings read(SharedPreferences prefs) {
    T named<T extends Enum>(List<T> values, String key, T fallback) =>
        values.asNameMap()[prefs.getString('$_prefix$key')] ?? fallback;
    bool flag(String key, bool fallback) =>
        prefs.getBool('$_prefix$key') ?? fallback;
    return DesktopSettings(
      closeAction: named(CloseAction.values, 'closeAction', CloseAction.tray),
      launchAtLogin: flag('launchAtLogin', false),
      startMinimised: flag('startMinimised', false),
      titleBar: named(LinuxTitleBar.values, 'titleBar', LinuxTitleBar.rondo),
      miniOnTop: flag('miniOnTop', true),
      systemControls: flag('systemControls', true),
      notifySongChange: flag('notifySongChange', false),
      skipDuplicates: flag('skipDuplicates', true),
      compactRows: flag('compactRows', false),
      scale: switch (prefs.getInt('${_prefix}scale')) {
        final percent? when scales.contains(percent) => percent,
        _ => 100,
      },
    );
  }

  /// The title bar Linux uses; the other systems always draw their own.
  bool get systemTitleBar =>
      Platform.isLinux && titleBar == LinuxTitleBar.system;
}

class DesktopSettingsNotifier extends StateNotifier<DesktopSettings> {
  /// Without preferences it starts from the defaults and loads them later.
  DesktopSettingsNotifier([this._prefs])
    : super(
        _prefs == null ? const DesktopSettings() : DesktopSettings.read(_prefs),
      );

  SharedPreferences? _prefs;

  Future<void> _set(String key, Object value) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final name = '${DesktopSettings._prefix}$key';
    switch (value) {
      case final bool flag:
        await prefs.setBool(name, flag);
      case final int number:
        await prefs.setInt(name, number);
      case final Enum choice:
        await prefs.setString(name, choice.name);
    }
    if (mounted) state = DesktopSettings.read(prefs);
  }

  Future<void> setCloseAction(CloseAction value) => _set('closeAction', value);
  Future<void> setLaunchAtLogin({required bool value}) =>
      _set('launchAtLogin', value);
  Future<void> setStartMinimised({required bool value}) =>
      _set('startMinimised', value);
  Future<void> setTitleBar(LinuxTitleBar value) => _set('titleBar', value);
  Future<void> setMiniOnTop({required bool value}) => _set('miniOnTop', value);
  Future<void> setSystemControls({required bool value}) =>
      _set('systemControls', value);
  Future<void> setNotifySongChange({required bool value}) =>
      _set('notifySongChange', value);
  Future<void> setSkipDuplicates({required bool value}) =>
      _set('skipDuplicates', value);
  Future<void> setCompactRows({required bool value}) =>
      _set('compactRows', value);
  Future<void> setScale(int percent) => _set('scale', percent);

  /// The next size up ([by] 1) or down ([by] -1).
  Future<void> stepScale(int by) {
    const sizes = DesktopSettings.scales;
    final next = (sizes.indexOf(state.scale) + by).clamp(0, sizes.length - 1);
    return setScale(sizes[next]);
  }
}

/// Overridden in `desktopMain` with the preferences it already read.
final desktopSettingsProvider =
    StateNotifierProvider<DesktopSettingsNotifier, DesktopSettings>(
      (ref) => DesktopSettingsNotifier(),
    );
