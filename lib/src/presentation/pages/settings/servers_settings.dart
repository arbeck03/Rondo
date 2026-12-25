import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

/// `Servers`.
class ServersSettings extends ConsumerWidget {
  const ServersSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final accounts = ref.watch(accountsProvider);
    final activeId = ref.watch(currentServerIdProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final account in accounts)
          if (account.serverId == activeId) _ActiveServer(account: account),
        SettingNote(s.serversNote),
        for (final account in accounts)
          if (account.serverId != activeId) _OtherServer(account: account),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: SecondaryButton(
            label: s.addAServer,
            icon: RondoIcons.plus,
            expand: true,
            onPressed: () => unawaited(context.push(Routes.addServer.path)),
          ),
        ),
        SettingCheckbox(
          setting: AppSetting.queueSync,
          label: s.continueElsewhere,
          note: s.continueElsewhereNote,
        ),
        SettingCheckbox(
          setting: AppSetting.keepLikes,
          label: s.keepLikes,
          note: s.keepLikesNote,
        ),
        Center(
          child: TextAction(
            label: accounts.length > 1 ? s.logOutEverywhere : s.logOutKeepSongs,
            onPressed: () => unawaited(
              _logOut(context, ref, several: accounts.length > 1),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _logOut(
    BuildContext context,
    WidgetRef ref, {
    required bool several,
  }) async {
    final s = S.of(context);
    final auth = ref.read(authProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: several ? s.logOutEverywhereQuestion : s.logOutQuestion,
      message: s.logOutEverywhereText,
      cancelLabel: s.stay,
      confirmLabel: s.logout,
      destructive: true,
    );
    if (confirmed) await auth.logout();
  }
}

String _details(S s, ServerAccount account) {
  final type = account.productName ?? account.serverType.label;
  return switch (account.userName) {
    final name? when name.isNotEmpty => s.serverDetails(name, type),
    _ => type,
  };
}

class _ActiveServer extends ConsumerWidget {
  const _ActiveServer({required this.account});

  final ServerAccount account;

  static String _short(String url) =>
      url.replaceFirst(RegExp('^https?://'), '').replaceAll(RegExp(r'/+$'), '');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final addresses = ref.watch(serverAddressesProvider);
    final connection = ref.watch(serverConnectionProvider);
    final away = addresses?.remote;

    Widget address(
      RondoIcons icon,
      String url,
      String where, {
      required bool inUse,
      required String editLabel,
      required VoidCallback onEdit,
    }) => DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.track)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          spacing: 12,
          children: [
            RondoIcon(icon, size: 20, color: inUse ? p.accent : p.muted),
            Expanded(
              child: TitleLines(
                title: _short(url),
                subtitle: inUse ? s.inUseNow(where) : where,
                titleStyle: RondoText.rowTitle.copyWith(fontSize: 15),
                titleLines: 2,
              ),
            ),
            RondoIconButton(
              icon: RondoIcons.edit,
              label: editLabel,
              size: 20,
              color: p.muted,
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: 14,
                children: [
                  RondoIcon(RondoIcons.server, size: 26, color: p.accent),
                  Expanded(
                    child: TitleLines(
                      title: account.displayName,
                      subtitle: _details(s, account),
                      titleStyle: RondoText.rowTitle.copyWith(fontSize: 18),
                      titleLines: 2,
                    ),
                  ),
                  RondoIconButton(
                    icon: RondoIcons.more,
                    label: s.optionsForServer(account.displayName),
                    color: p.muted,
                    onPressed: () => unawaited(
                      _showOptions(context, ref, account, active: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (addresses != null)
                address(
                  RondoIcons.homeOutline,
                  addresses.home,
                  s.atHome,
                  inUse: connection == ServerConnection.direct,
                  editLabel: s.changeHomeAddress,
                  onEdit: () =>
                      unawaited(showAddressSheet(context, away: false)),
                ),
              if (away != null)
                address(
                  RondoIcons.external,
                  away,
                  s.awayFromHome,
                  inUse: connection == ServerConnection.remote,
                  editLabel: s.changeAwayAddress,
                  onEdit: () =>
                      unawaited(showAddressSheet(context, away: true)),
                )
              else if (addresses != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextAction(
                    label: s.addAwayAddress,
                    padding: 0,
                    onPressed: () =>
                        unawaited(showAddressSheet(context, away: true)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtherServer extends ConsumerWidget {
  const _OtherServer({required this.account});

  final ServerAccount account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final asks = account.needsReauth;
    void open() => unawaited(
      ref.read(authProvider.notifier).switchTo(account.serverId),
    );
    return InkWell(
      onTap: open,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 76),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: RondoIcon(
                  asks ? RondoIcons.warning : RondoIcons.server,
                  size: 21,
                  color: asks ? p.error : p.text,
                ),
              ),
              Expanded(
                child: TitleLines(
                  title: account.displayName,
                  subtitle: asks ? s.wantsPassword : _details(s, account),
                  titleLines: 2,
                  subtitleLines: 2,
                ),
              ),
              if (asks)
                SecondaryButton(label: s.signIn, height: 48, onPressed: open),
              RondoIconButton(
                icon: RondoIcons.more,
                label: s.optionsForServer(account.displayName),
                color: p.muted,
                onPressed: () => unawaited(
                  _showOptions(context, ref, account, active: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showOptions(
  BuildContext context,
  WidgetRef ref,
  ServerAccount account, {
  required bool active,
}) {
  final s = S.of(context);
  return showActionSheet(
    context,
    header: SheetTitle(account.displayName, subtitle: _details(s, account)),
    actions: [
      if (!active)
        SheetAction(
          icon: RondoIcons.server,
          label: s.switchToServer,
          onTap: () => unawaited(
            ref.read(authProvider.notifier).switchTo(account.serverId),
          ),
        ),
      SheetAction(
        icon: RondoIcons.logOut,
        label: s.logout,
        destructive: true,
        onTap: () => unawaited(confirmRemoveAccount(context, ref, account)),
      ),
    ],
  );
}
