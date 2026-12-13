import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/desktop/shell/server_switcher.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/server_accounts.dart';
import 'package:jplayer/src/presentation/widgets/server_address_settings.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

/// `D-SetServers`: accounts, the addresses of the one in use, and log out.
/// Link (the board's third group) is left out of the desktop app.
class ServersSection extends ConsumerWidget {
  const ServersSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final accounts = ref.watch(accountsProvider);
    final activeId = ref.watch(currentServerIdProvider);
    final addresses = ref.watch(serverAddressesProvider);
    final connection = ref.watch(serverConnectionProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          label: s.accounts,
          children: [
            for (final account in accounts)
              _AccountRow(
                account: account,
                active: account.serverId == activeId,
              ),
            DeskSettingsRow(
              title: s.addServer,
              trailing: DeskRowButton(
                label: s.add,
                icon: DeskIcons.plus,
                primary: true,
                onPressed: () => context.go('/add-server'),
              ),
            ),
          ],
        ),
        if (addresses != null) ...[
          settingsGroupGap,
          DeskSettingsGroup(
            label: s.addresses,
            children: [
              DeskSettingsRow(
                title: s.homeAddress,
                subtitle: [
                  addresses.home,
                  if (connection == ServerConnection.direct) s.inUse,
                ].join(' · '),
                trailing: DeskRowButton(
                  label: s.editButton,
                  onPressed: () => unawaited(
                    showDeskForm<void>(
                      context,
                      builder: (_) => const HomeAddressForm(),
                    ),
                  ),
                ),
              ),
              if (addresses.remote case final remote?)
                DeskSettingsRow(
                  title: s.remoteAddress,
                  subtitle: [
                    remote,
                    if (connection == ServerConnection.remote) s.inUse,
                  ].join(' · '),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      DeskRowButton(
                        label: s.editButton,
                        onPressed: () => unawaited(
                          showDeskForm<void>(
                            context,
                            builder: (_) => const RemoteAddressForm(),
                          ),
                        ),
                      ),
                      DeskIconButton(
                        icon: DeskIcons.trash,
                        label: s.removeRemoteAddress,
                        iconSize: 18,
                        onPressed: () => unawaited(
                          ref
                              .read(connectivityProvider.notifier)
                              .setRemote(null),
                        ),
                      ),
                    ],
                  ),
                )
              else
                DeskSettingsRow(
                  title: s.remoteAddress,
                  subtitle: s.remoteAddressHint,
                  trailing: DeskRowButton(
                    label: s.add,
                    onPressed: () => unawaited(
                      showDeskForm<void>(
                        context,
                        builder: (_) => const RemoteAddressForm(),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: PillButton(
            label: accounts.length > 1 ? s.logOutOfAllServers : s.logOut,
            style: PillStyle.danger,
            height: 38,
            onPressed: () => unawaited(_logOutAll(context, ref)),
          ),
        ),
      ],
    );
  }

  Future<void> _logOutAll(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    final all = ref.read(accountsProvider).length > 1;
    final confirmed = await confirmDesk(
      context,
      title: all ? s.logOutOfAllServersQuestion : s.logOutQuestion,
      message: all ? s.logOutAllMessage : s.logOutMessage,
      confirmLabel: all ? s.logOutOfAllServers : s.logOut,
      cancelLabel: s.cancel,
      icon: DeskIcons.server,
    );
    if (confirmed) await ref.read(authProvider.notifier).logout();
  }
}

class _AccountRow extends ConsumerWidget {
  const _AccountRow({required this.account, required this.active});

  final ServerAccount account;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final auth = ref.read(authProvider.notifier);
    final details = [
      ?account.userName,
      productLabel(account.productName) ?? account.serverType.label,
      if (account.needsReauth) s.signedOut,
      if (active) ?account.libraryName,
    ].join(' · ');
    return DeskSettingsRow(
      title: account.displayName,
      subtitle: details,
      leading: ServerLogo(account: account),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (active && !account.needsReauth)
            DeskBadge(s.inUse.toUpperCase(), accent: true)
          else
            DeskRowButton(
              label: account.needsReauth ? s.signInAgain : s.open,
              onPressed: () => unawaited(auth.switchTo(account.serverId)),
            ),
          DeskIconButton(
            icon: DeskIcons.close,
            label: s.logOutOf(account.displayName),
            iconSize: 16,
            color: palette.muted,
            onPressed: () => unawaited(confirmLogOut(context, ref, account)),
          ),
        ],
      ),
    );
  }
}
