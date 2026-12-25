import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/desktop/shell/server_switcher.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/octo_settings.dart';
import 'package:jplayer/src/presentation/widgets/server_accounts.dart';
import 'package:jplayer/src/presentation/widgets/server_address_settings.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

/// The server in use with its addresses and library, the others, and Octo.
/// Link is left out of the desktop app.
class ServersSection extends ConsumerWidget {
  const ServersSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final accounts = ref.watch(accountsProvider);
    final activeId = ref.watch(currentServerIdProvider);
    final addresses = ref.watch(serverAddressesProvider);
    final connection = ref.watch(serverConnectionProvider);
    final current = accounts
        .where((account) => account.serverId == activeId)
        .firstOrNull;
    final others = [
      for (final account in accounts)
        if (account.serverId != activeId) account,
    ];
    final libraries =
        ref.watch(librariesProvider).valueOrNull ?? const <LibraryItem>[];
    final library = ref.watch(currentLibraryProvider).valueOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (current != null)
          DeskSettingsGroup(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
                child: Row(
                  spacing: 16,
                  children: [
                    SizedBox.square(
                      dimension: 60,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          RondoMark(
                            size: 60,
                            color: palette.accent,
                          ),
                          ServerLogo(account: current),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            current.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DeskText.playing.copyWith(
                              fontSize: 18,
                              color: palette.text,
                            ),
                          ),
                          Text(
                            [
                              [
                                productLabel(current.productName) ??
                                    current.serverType.label,
                                if (current.userName case final user?)
                                  s.signedInAs(user),
                              ].join(', '),
                              switch (connection) {
                                ServerConnection.offline => s.serverAway,
                                ServerConnection.direct => s.atHome,
                                ServerConnection.remote => s.awayFromHome,
                                ServerConnection.tunnel => '',
                              },
                            ].where((part) => part.isNotEmpty).join('. '),
                            style: DeskText.menu.copyWith(
                              fontWeight: FontWeight.w400,
                              height: 1.45,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (current.needsReauth)
                      DeskRowButton(
                        label: s.signInAgain,
                        primary: true,
                        onPressed: () => unawaited(
                          ref
                              .read(authProvider.notifier)
                              .switchTo(current.serverId),
                        ),
                      ),
                    PillButton(
                      label: s.logOut,
                      style: PillStyle.danger,
                      height: 40,
                      onPressed: () =>
                          unawaited(confirmLogOut(context, ref, current)),
                    ),
                  ],
                ),
              ),
              if (addresses != null) ...[
                DeskSettingsRow(
                  title: s.addressAtHome,
                  subtitle: [
                    addresses.home,
                    if (connection == ServerConnection.direct) s.inUse,
                  ].join(', '),
                  trailing: DeskRowButton(
                    label: s.change,
                    onPressed: () => unawaited(
                      showDeskForm<void>(
                        context,
                        builder: (_) => HomeAddressForm(title: s.addressAtHome),
                      ),
                    ),
                  ),
                ),
                if (addresses.remote case final remote?)
                  DeskSettingsRow(
                    title: s.addressAway,
                    subtitle: [
                      remote,
                      if (connection == ServerConnection.remote) s.inUse,
                    ].join(', '),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        DeskRowButton(
                          label: s.change,
                          onPressed: () => unawaited(
                            showDeskForm<void>(
                              context,
                              builder: (_) => RemoteAddressForm(
                                title: s.addressAway,
                                placeholder: 'https://music.example.com',
                              ),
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
                    title: s.addressAway,
                    subtitle: s.remoteAddressHint,
                    trailing: DeskRowButton(
                      label: s.add,
                      onPressed: () => unawaited(
                        showDeskForm<void>(
                          context,
                          builder: (_) => RemoteAddressForm(
                            title: s.addressAway,
                            placeholder: 'https://music.example.com',
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
              if (libraries.length > 1)
                DeskSettingsRow(
                  title: s.library,
                  trailing: DeskChoice<String>(
                    label: s.library,
                    value: library?.id ?? '',
                    options: {
                      for (final item in libraries) item.id: item.name,
                    },
                    onChanged: (id) => unawaited(
                      ref
                          .read(currentLibraryProvider.notifier)
                          .setLibrary(
                            libraries.firstWhere((item) => item.id == id),
                          ),
                    ),
                  ),
                )
              else if (library != null)
                DeskSettingsRow(title: s.library, subtitle: library.name),
            ],
          ),
        if (others.isNotEmpty) ...[
          settingsGroupGap,
          DeskSettingsGroup(
            label: s.otherServers,
            children: [
              for (final account in others) _AccountRow(account: account),
            ],
          ),
        ],
        const _OctoGroup(),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            PillButton(
              label: s.addServer,
              icon: DeskIcons.plus,
              height: 40,
              onPressed: () => context.go('/add-server'),
            ),
            if (accounts.length > 1)
              PillButton(
                label: s.logOutOfAllServers,
                style: PillStyle.danger,
                height: 40,
                onPressed: () => unawaited(_logOutAll(context, ref)),
              ),
          ],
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
      cancelLabel: s.stay,
      icon: DeskIcons.server,
    );
    if (confirmed) await ref.read(authProvider.notifier).logout();
  }
}

class _AccountRow extends ConsumerWidget {
  const _AccountRow({required this.account});

  final ServerAccount account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return DeskSettingsRow(
      title: account.displayName,
      subtitle: [
        productLabel(account.productName) ?? account.serverType.label,
        ?account.userName,
        if (account.needsReauth) s.signedOut,
      ].join(', '),
      leading: SizedBox.square(
        dimension: 44,
        child: Center(child: ServerLogo(account: account)),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          DeskRowButton(
            label: account.needsReauth ? s.signInAgain : s.open,
            onPressed: () => unawaited(
              ref.read(authProvider.notifier).switchTo(account.serverId),
            ),
          ),
          DeskIconButton(
            icon: DeskIcons.close,
            label: s.logOutOf(account.displayName),
            iconSize: 16,
            color: AppPalette.from(context).muted,
            onPressed: () => unawaited(confirmLogOut(context, ref, account)),
          ),
        ],
      ),
    );
  }
}

/// Octo, as on the phone's Servers page: plays albums and songs the library
/// lacks. Shown only for accounts that can have the plugin.
class _OctoGroup extends ConsumerWidget {
  const _OctoGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final octo = ref.watch(octoProvider);
    if (!octo.supported || octo.status == OctoStatus.loading) {
      return const SizedBox.shrink();
    }
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final notifier = ref.read(octoProvider.notifier);

    void form(Widget child) =>
        unawaited(showDeskForm<void>(context, builder: (_) => child));

    final subtitle = switch (octo.status) {
      OctoStatus.checking => s.checking,
      OctoStatus.ready => s.octoReadyFrom(octo.url),
      _ when octo.enabled && octo.error != null => octo.error!,
      _ => 'Play albums and songs that are not in your library',
    };
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: DeskSettingsGroup(
        children: [
          DeskSettingsRow(
            title: 'Octo',
            subtitle: subtitle,
            subtitleColor: octo.enabled && octo.error != null
                ? palette.error
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                if (octo.enabled)
                  DeskRowButton(
                    label: octo.status == OctoStatus.needsPassword
                        ? s.signInAgain
                        : s.change,
                    onPressed: octo.status == OctoStatus.checking
                        ? null
                        : () => form(
                            octo.status == OctoStatus.needsPassword
                                ? const OctoPasswordForm()
                                : const OctoEndpointForm(),
                          ),
                  ),
                DeskSwitch(
                  value: octo.enabled,
                  label: 'Octo',
                  onChanged: (on) {
                    if (!on) {
                      unawaited(notifier.save(enabled: false, url: octo.url));
                    } else if (octo.url.isEmpty) {
                      form(const OctoEndpointForm());
                    } else {
                      unawaited(notifier.save(enabled: true, url: octo.url));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
