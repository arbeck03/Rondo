import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/update/update_check.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/shortcuts.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/launch_at_login.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// The keys of [activator] as the key caps show them: "⌘", "⇧", "K".
List<String> shortcutKeys(SingleActivator activator, {required bool mac}) {
  final key = activator.trigger;
  final name = switch (key) {
    LogicalKeyboardKey.space => 'Space',
    LogicalKeyboardKey.arrowLeft => '←',
    LogicalKeyboardKey.arrowRight => '→',
    LogicalKeyboardKey.arrowUp => '↑',
    LogicalKeyboardKey.arrowDown => '↓',
    LogicalKeyboardKey.escape => 'Esc',
    LogicalKeyboardKey.comma => ',',
    _ => key.keyLabel.toUpperCase(),
  };
  final (control, meta, alt, shift) = mac
      ? ('⌃', '⌘', '⌥', '⇧')
      : ('Ctrl', 'Win', 'Alt', 'Shift');
  return [
    if (activator.control) control,
    if (activator.meta) meta,
    if (activator.alt) alt,
    if (activator.shift) shift,
    name,
  ];
}

/// `D-SetDesktop`: keyboard shortcuts and updates. The window and system
/// rows come with the OS integration milestone.
class DesktopSection extends ConsumerWidget {
  const DesktopSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final mac = isMacKeyboard;
    final keys = defaultShortcuts(mac: mac);
    final rows = <(String, List<String>)>[
      (
        s.shortcutPlayPause,
        shortcutKeys(keys[DeskAction.playPause]!, mac: mac),
      ),
      (s.shortcutNext, shortcutKeys(keys[DeskAction.next]!, mac: mac)),
      (s.shortcutPrevious, shortcutKeys(keys[DeskAction.previous]!, mac: mac)),
      (s.shortcutVolumeUp, shortcutKeys(keys[DeskAction.volumeUp]!, mac: mac)),
      (
        s.shortcutVolumeDown,
        shortcutKeys(keys[DeskAction.volumeDown]!, mac: mac),
      ),
      (s.shortcutSearch, shortcutKeys(keys[DeskAction.search]!, mac: mac)),
      (
        s.newPlaylist,
        shortcutKeys(keys[DeskAction.newPlaylist]!, mac: mac),
      ),
      (s.lyrics, shortcutKeys(keys[DeskAction.lyrics]!, mac: mac)),
      (s.queue, shortcutKeys(keys[DeskAction.queue]!, mac: mac)),
      (s.stageView, shortcutKeys(keys[DeskAction.stage]!, mac: mac)),
      (s.miniPlayer, shortcutKeys(keys[DeskAction.mini]!, mac: mac)),
      (s.shortcutJumpToSection, [if (mac) '⌘' else 'Ctrl', '1–5']),
      (s.tabSettings, shortcutKeys(keys[DeskAction.settings]!, mac: mac)),
      (s.shortcutBack, shortcutKeys(keys[DeskAction.back]!, mac: mac)),
      (s.shortcutForward, shortcutKeys(keys[DeskAction.forward]!, mac: mac)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _WindowGroup(),
        settingsGroupGap,
        const _SystemGroup(),
        settingsGroupGap,
        SettingsLabel(s.keyboardShortcuts),
        _ShortcutGrid(rows: rows),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            mac ? s.shortcutsNoteMac : s.shortcutsNote,
            style: DeskText.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppPalette.from(context).muted,
            ),
          ),
        ),
        if (updateCheckAvailable) ...[
          settingsGroupGap,
          const _UpdatesGroup(),
        ],
      ],
    );
  }
}

class _ShortcutGrid extends StatelessWidget {
  const _ShortcutGrid({required this.rows});

  final List<(String, List<String>)> rows;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    Widget cell((String, List<String>) row) => Semantics(
      label: '${row.$1}: ${row.$2.join(' ')}',
      excludeSemantics: true,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            Expanded(
              child: Text(
                row.$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: palette.text,
                ),
              ),
            ),
            Row(
              spacing: 4,
              children: [for (final key in row.$2) KeyCap(key)],
            ),
          ],
        ),
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.card),
        border: Border.all(color: palette.raised),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i += 2)
            Container(
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : Border(top: BorderSide(color: palette.raised)),
              ),
              child: Row(
                children: [
                  Expanded(child: cell(rows[i])),
                  Expanded(
                    child: i + 1 < rows.length
                        ? cell(rows[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _UpdatesGroup extends ConsumerWidget {
  const _UpdatesGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final update = ref.watch(updateCheckProvider);
    final checker = ref.read(updateCheckProvider.notifier);
    final version = s.versionLabel(appInfo.version);
    return DeskSettingsGroup(
      label: s.updates,
      children: [
        DeskSettingsRow(
          title: s.checkForUpdates,
          subtitle: version,
          trailing: DeskSwitch(
            value: update.automatic,
            label: s.checkForUpdates,
            onChanged: (on) => unawaited(checker.setAutomatic(automatic: on)),
          ),
        ),
        DeskSettingsRow(
          title: switch (update.status) {
            UpdateCheckStatus.available => s.updateAvailable(
              update.update!.version,
            ),
            _ => s.checkNow,
          },
          subtitle: switch (update.status) {
            UpdateCheckStatus.checking => s.checking,
            UpdateCheckStatus.upToDate => s.upToDate,
            UpdateCheckStatus.failed => s.couldNotCheckForUpdates,
            _ => null,
          },
          trailing: update.status == UpdateCheckStatus.available
              ? DeskRowButton(
                  label: s.download,
                  primary: true,
                  onPressed: () => unawaited(
                    launchUrl(
                      update.update!.url,
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                )
              : DeskRowButton(
                  label: s.check,
                  onPressed: update.status == UpdateCheckStatus.checking
                      ? null
                      : () => unawaited(checker.check()),
                ),
        ),
      ],
    );
  }
}

/// `D-SetDesktop`'s Window group.
class _WindowGroup extends ConsumerWidget {
  const _WindowGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(desktopSettingsProvider);
    final notifier = ref.read(desktopSettingsProvider.notifier);
    return DeskSettingsGroup(
      label: s.window,
      children: [
        DeskSettingsRow(
          title: s.whenICloseTheWindow,
          trailing: DeskChoice<CloseAction>(
            label: s.whenICloseTheWindow,
            value: settings.closeAction,
            width: 210,
            options: {
              CloseAction.tray: s.keepPlayingInTray,
              CloseAction.quit: s.quitApp,
            },
            onChanged: (value) => unawaited(notifier.setCloseAction(value)),
          ),
        ),
        if (LaunchAtLogin.supported)
          DeskSettingsRow(
            title: s.openAtLogin,
            trailing: DeskSwitch(
              value: settings.launchAtLogin,
              label: s.openAtLogin,
              onChanged: (value) =>
                  unawaited(notifier.setLaunchAtLogin(value: value)),
            ),
          ),
        DeskSettingsRow(
          title: s.startMinimised,
          subtitle: s.startMinimisedHint,
          trailing: DeskSwitch(
            value: settings.startMinimised,
            label: s.startMinimised,
            onChanged: (value) =>
                unawaited(notifier.setStartMinimised(value: value)),
          ),
        ),
        if (Platform.isLinux)
          DeskSettingsRow(
            title: s.titleBar,
            subtitle: s.titleBarHint,
            trailing: DeskChoice<LinuxTitleBar>(
              label: s.titleBar,
              value: settings.titleBar,
              options: {
                LinuxTitleBar.rondo: 'Rondo',
                LinuxTitleBar.system: s.system,
              },
              onChanged: (value) => unawaited(notifier.setTitleBar(value)),
            ),
          ),
        DeskSettingsRow(
          title: s.keepMiniOnTop,
          trailing: DeskSwitch(
            value: settings.miniOnTop,
            label: s.keepMiniOnTop,
            onChanged: (value) =>
                unawaited(notifier.setMiniOnTop(value: value)),
          ),
        ),
      ],
    );
  }
}

/// `D-SetDesktop`'s System group. Media keys come through the system media
/// controls on all three systems, so one switch covers both rows.
class _SystemGroup extends ConsumerWidget {
  const _SystemGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(desktopSettingsProvider);
    final notifier = ref.read(desktopSettingsProvider.notifier);
    return DeskSettingsGroup(
      label: s.system,
      children: [
        DeskSettingsRow(
          title: s.showInSystemMediaControls,
          subtitle: s.systemMediaControlsHint,
          trailing: DeskSwitch(
            value: settings.systemControls,
            label: s.showInSystemMediaControls,
            onChanged: (value) =>
                unawaited(notifier.setSystemControls(value: value)),
          ),
        ),
        DeskSettingsRow(
          title: s.notifySongChanges,
          trailing: DeskSwitch(
            value: settings.notifySongChange,
            label: s.notifySongChanges,
            onChanged: (value) =>
                unawaited(notifier.setNotifySongChange(value: value)),
          ),
        ),
      ],
    );
  }
}
