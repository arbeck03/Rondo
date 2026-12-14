import 'dart:async';
import 'dart:io' show Platform;

import 'package:audio_service/audio_service.dart' show MediaItem;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/launch_at_login.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/desktop/window/managed_window.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:tray_manager/tray_manager.dart';

/// Whether the window shows the mini player (`D-SystemExtras`).
final miniPlayerProvider = StateProvider<bool>((ref) => false);

/// Something the tray menu asks the window to open.
enum SystemRequest { playOn, sleepTimer }

/// Set by the tray; the player bar opens the popover and clears it.
final systemRequestProvider = StateProvider<SystemRequest?>((ref) => null);

/// The parts of Rondo that live outside its window: the tray icon and its
/// menu (the menu bar item on the Mac), what closing the window does,
/// song-change notifications, the mini player's window, launch at login and
/// the Linux title bar. Off in tests ([enabled] false).
class DeskSystemHost extends ConsumerStatefulWidget {
  const DeskSystemHost({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  ConsumerState<DeskSystemHost> createState() => _DeskSystemHostState();
}

class _DeskSystemHostState extends ConsumerState<DeskSystemHost>
    with TrayListener {
  var _tray = false;
  LocalNotification? _shown;
  Timer? _menuSoon;

  DesktopWindow get _window => ref.read(desktopWindowProvider);

  @override
  void initState() {
    super.initState();
    if (!widget.enabled) return;
    _window.interceptClose(_onClose);
    unawaited(_startTray());
    unawaited(
      localNotifier.setup(
        appName: 'Rondo',
      ),
    );
  }

  @override
  void dispose() {
    _menuSoon?.cancel();
    if (_tray) {
      trayManager.removeListener(this);
      unawaited(trayManager.destroy());
    }
    super.dispose();
  }

  Future<void> _onClose() async {
    final settings = ref.read(desktopSettingsProvider);
    if (_tray && settings.closeAction == CloseAction.tray) {
      if (ref.read(miniPlayerProvider)) {
        ref.read(miniPlayerProvider.notifier).state = false;
      }
      await _window.hide();
      return;
    }
    await _window.quit();
  }

  Future<void> _startTray() async {
    try {
      await trayManager.setIcon(
        Platform.isWindows
            ? 'assets/tray/tray.ico'
            : Platform.isMacOS
            ? 'assets/tray/tray_mac.png'
            : 'assets/tray/tray.png',
        isTemplate: Platform.isMacOS,
      );
      trayManager.addListener(this);
      _tray = true;
      await _updateTray();
    } on Object catch (error) {
      // No status-notifier host (some Linux desktops): closing quits then.
      debugPrint('[Tray] unavailable: $error');
    }
  }

  /// Rebuilds the menu after a burst of changes settles.
  void _trayChanged() {
    if (!_tray) return;
    _menuSoon?.cancel();
    _menuSoon = Timer(
      const Duration(milliseconds: 150),
      () => unawaited(_updateTray()),
    );
  }

  Future<void> _updateTray() async {
    if (!_tray || !mounted) return;
    final s = S.of(context);
    final item = ref.read(barMediaItemProvider);
    final playing = ref.read(barPlayingProvider);
    final hasQueue = ref.read(barHasQueueProvider);
    final offline = ref.read(manualOfflineProvider);
    final song = item == null
        ? null
        : [
            item.title,
            if (item.artist case final a? when a.isNotEmpty) a,
          ].join(' · ');
    try {
      if (!Platform.isLinux) await trayManager.setToolTip(song ?? 'Rondo');
      // The Mac shows the song in the menu bar, next to the icon.
      if (Platform.isMacOS) await trayManager.setTitle(item?.title ?? '');
      await trayManager.setContextMenu(
        Menu(
          items: [
            if (song != null) ...[
              MenuItem(label: song, disabled: true),
              MenuItem.separator(),
            ],
            MenuItem(
              key: 'play',
              label: playing ? s.pause : s.play,
              disabled: !hasQueue,
            ),
            MenuItem(
              key: 'previous',
              label: s.previousTrack,
              disabled: !hasQueue,
            ),
            MenuItem(key: 'next', label: s.nextTrack, disabled: !hasQueue),
            MenuItem.separator(),
            MenuItem(key: 'show', label: s.showRondo),
            MenuItem(key: 'mini', label: s.miniPlayer),
            MenuItem(key: 'playOn', label: '${s.playOn}…'),
            MenuItem(key: 'sleep', label: '${s.sleepTimer}…'),
            MenuItem.checkbox(
              key: 'offline',
              label: s.offlineMode,
              checked: offline,
            ),
            MenuItem.separator(),
            MenuItem(key: 'quit', label: s.quitRondo),
          ],
        ),
      );
    } on Object catch (error) {
      debugPrint('[Tray] update failed: $error');
    }
  }

  @override
  void onTrayIconMouseDown() {
    // The Mac opens a menu bar item's menu on click; elsewhere a click
    // brings the window back.
    if (Platform.isMacOS) {
      unawaited(trayManager.popUpContextMenu());
    } else {
      unawaited(_show());
    }
  }

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  Future<void> _show() async {
    if (ref.read(miniPlayerProvider)) {
      ref.read(miniPlayerProvider.notifier).state = false;
    }
    await _window.show();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    final controls = ref.read(barControlsProvider);
    switch (menuItem.key) {
      case 'play':
        unawaited(controls.togglePlay());
      case 'previous':
        unawaited(controls.previous());
      case 'next':
        unawaited(controls.next());
      case 'show':
        unawaited(_show());
      case 'mini':
        ref.read(miniPlayerProvider.notifier).state = true;
      case 'playOn':
        unawaited(_request(SystemRequest.playOn));
      case 'sleep':
        unawaited(_request(SystemRequest.sleepTimer));
      case 'offline':
        final settings = ref.read(appSettingsProvider.notifier);
        final on = !ref.read(manualOfflineProvider);
        if (on) settings.setEnabled(AppSetting.offlineModeToggle, value: true);
        settings.setEnabled(AppSetting.manualOffline, value: on);
      case 'quit':
        unawaited(_window.quit());
    }
  }

  Future<void> _request(SystemRequest request) async {
    await _show();
    ref.read(systemRequestProvider.notifier).state = request;
  }

  Future<void> _notify(MediaItem item) async {
    final previous = _shown;
    _shown = null;
    if (previous != null) unawaited(previous.destroy());
    final notification = LocalNotification(
      identifier: 'rondo-now-playing',
      title: item.title,
      body: [
        if (item.artist case final a? when a.isNotEmpty) a,
        if (item.album case final a? when a.isNotEmpty) a,
      ].join(' · '),
      silent: true,
    );
    _shown = notification;
    try {
      await notification.show();
    } on Object catch (error) {
      debugPrint('[Notify] could not show: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.enabled) {
      ref
        ..listen(barMediaItemProvider, (previous, next) {
          _trayChanged();
          if (next == null || previous?.id == next.id) return;
          if (ref.read(desktopSettingsProvider).notifySongChange) {
            unawaited(_notify(next));
          }
        })
        ..listen(barPlayingProvider, (_, _) => _trayChanged())
        ..listen(barHasQueueProvider, (_, _) => _trayChanged())
        ..listen(manualOfflineProvider, (_, _) => _trayChanged())
        ..listen(miniPlayerProvider, (_, mini) {
          final onTop = ref.read(desktopSettingsProvider).miniOnTop;
          unawaited(
            mini ? _window.enterMini(onTop: onTop) : _window.leaveMini(),
          );
        })
        ..listen(desktopSettingsProvider, (previous, next) {
          if (previous == null) return;
          if (ref.read(miniPlayerProvider) &&
              previous.miniOnTop != next.miniOnTop) {
            unawaited(_window.setAlwaysOnTop(onTop: next.miniOnTop));
          }
          if (previous.launchAtLogin != next.launchAtLogin ||
              previous.startMinimised != next.startMinimised) {
            unawaited(
              LaunchAtLogin.set(
                on: next.launchAtLogin,
                minimised: next.startMinimised,
              ),
            );
          }
          if (previous.systemTitleBar != next.systemTitleBar) {
            ManagedWindow.systemTitleBar = next.systemTitleBar;
            unawaited(
              _window.useSystemTitleBar(system: next.systemTitleBar),
            );
          }
        });
    }
    return widget.child;
  }
}
