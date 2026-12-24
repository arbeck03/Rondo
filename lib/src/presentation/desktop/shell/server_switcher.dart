import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/services/server_data_cleaner.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Opens the servers and libraries above the widget of [anchor]: the servers,
/// the libraries of the one in use, the Offline switch, Add server and Manage
/// servers.
Future<void> showServerSwitcher(BuildContext anchor) {
  final box = anchor.findRenderObject()! as RenderBox;
  final router = GoRouter.maybeOf(anchor);
  return showDeskPopover(
    anchor,
    gap: 8,
    left: box.localToGlobal(Offset.zero).dx,
    label: S.of(anchor).switchServer,
    builder: (_) => _Switcher(router: router),
  );
}

class _Switcher extends ConsumerWidget {
  const _Switcher({required this.router});

  final GoRouter? router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final activeId = ref.watch(currentServerIdProvider);
    final accounts = ref.watch(accountsProvider);
    final active = accounts.where((a) => a.serverId == activeId).firstOrNull;
    final current = ref.watch(currentLibraryProvider).valueOrNull;
    final libraries = ref.watch(librariesProvider).valueOrNull ?? const [];
    final offline = ref.watch(manualOfflineProvider);

    void go(String path) {
      Navigator.of(context).pop();
      router?.go(path);
    }

    Widget label(String text, {double top = 14}) => Padding(
      padding: EdgeInsets.fromLTRB(8, top, 8, 6),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: DeskText.caption.copyWith(color: palette.muted),
        ),
      ),
    );

    return DeskPopoverSurface(
      width: 372,
      padding: const EdgeInsets.all(14),
      radius: DeskRadius.card,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            label(s.servers, top: 4),
            for (final account in accounts)
              _ServerRow(
                account: account,
                active: account.serverId == activeId,
              ),
            if (active != null && libraries.isNotEmpty) ...[
              label(s.librariesOn(active.displayName)),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final library in libraries)
                      DeskChip(
                        label: library.name,
                        height: 34,
                        pressed: library.id == current?.id,
                        onPressed: () {
                          Navigator.of(context).pop();
                          unawaited(
                            ref
                                .read(currentLibraryProvider.notifier)
                                .setLibrary(library),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
            Container(
              height: 1,
              margin: const EdgeInsets.fromLTRB(8, 16, 8, 6),
              color: palette.divider,
            ),
            _Line(
              icon: DeskIcons.offline,
              title: s.offlineMode,
              subtitle: s.offlineSwitchHint,
              trailing: DeskSwitch(
                value: offline,
                label: s.offlineMode,
                onChanged: (value) {
                  final settings = ref.read(appSettingsProvider.notifier);
                  if (value) {
                    settings.setEnabled(
                      AppSetting.offlineModeToggle,
                      value: true,
                    );
                  }
                  settings.setEnabled(AppSetting.manualOffline, value: value);
                },
              ),
            ),
            _Line(
              icon: DeskIcons.plus,
              title: s.addServer,
              onPressed: () => go('/add-server'),
            ),
            _Line(
              icon: DeskIcons.settings,
              title: s.manageServers,
              onPressed: () => go(DeskSettingsSection.servers.path),
            ),
          ],
        ),
      ),
    );
  }
}

/// One server: a click switches to it, on the library used there last.
class _ServerRow extends ConsumerWidget {
  const _ServerRow({required this.account, required this.active});

  final ServerAccount account;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final signedOut = account.needsReauth;
    void open() {
      Navigator.of(context).pop();
      if (active) return;
      unawaited(ref.read(authProvider.notifier).switchTo(account.serverId));
    }

    final details = signedOut
        ? s.serverSignedOut
        : [
            ?productLabel(account.productName),
            ?account.userName,
          ].join(', ');

    Widget content(BuildContext context, bool hovered) => Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: hovered ? palette.raised : null,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // Still there to see while the row itself is lit.
              color: hovered ? palette.dim : palette.raised,
              borderRadius: BorderRadius.circular(14),
            ),
            child: DeskIcon(
              DeskIcons.server,
              size: 20,
              color: active
                  ? palette.accent
                  : signedOut
                  ? palette.muted
                  : palette.text,
            ),
          ),
          Expanded(
            child: _Lines(title: account.displayName, subtitle: details),
          ),
          if (signedOut)
            PillButton(label: s.signInAgain, height: 34, onPressed: open)
          else if (active)
            DeskIcon(DeskIcons.check, size: 20, color: palette.accent),
        ],
      ),
    );

    // The button is the control of a signed-out server.
    if (signedOut) return content(context, false);
    return DeskPressable(
      onPressed: open,
      selected: active,
      builder: content,
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 1,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DeskText.body.copyWith(color: palette.text),
        ),
        if (subtitle case final subtitle? when subtitle.isNotEmpty)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DeskText.caption.copyWith(color: palette.muted),
          ),
      ],
    );
  }
}

/// A row under the libraries; without [onPressed] its [trailing] control is
/// what can be used.
class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onPressed,
  });

  final DeskIcons icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    Widget content(BuildContext context, bool hovered) => Container(
      height: subtitle == null ? 48 : 60,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: hovered ? palette.raised : null,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: Row(
        spacing: 14,
        children: [
          DeskIcon(icon, size: 20, color: palette.text),
          Expanded(
            child: _Lines(title: title, subtitle: subtitle),
          ),
          ?trailing,
        ],
      ),
    );
    return onPressed == null
        ? content(context, false)
        : DeskPressable(onPressed: onPressed, builder: content);
  }
}

/// Asks before logging out of [account], saying what happens to its
/// downloads.
Future<void> confirmLogOut(
  BuildContext context,
  WidgetRef ref,
  ServerAccount account,
) async {
  final s = S.of(context);
  final auth = ref.read(authProvider.notifier);
  final summary = await ServerDataCleaner(account.serverId).downloads();
  if (!context.mounted) return;
  final confirmed = await confirmDesk(
    context,
    title: s.logOutOf(account.displayName),
    message: summary.songs == 0
        ? s.logOutMessage
        : s.logOutDeletesDownloads(summary.songs),
    confirmLabel: s.logOut,
    cancelLabel: s.cancel,
    icon: DeskIcons.server,
  );
  if (confirmed) await auth.removeAccount(account.serverId);
}
