import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/server_accounts.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// The library being listened to, as a screen's title; opens [MusicSwitcher].
class LibrarySelectorButton extends ConsumerWidget {
  const LibrarySelectorButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final name = ref.watch(currentLibraryProvider).valueOrNull?.name ?? '';
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => unawaited(showMusicSwitcher(context)),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Flexible(
                child: Text(
                  name.isEmpty ? s.yourMusic : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.sectionTitle.copyWith(color: p.text),
                ),
              ),
              RondoIcon(RondoIcons.chevronDown, size: 18, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showMusicSwitcher(BuildContext context) => showRondoSheet<void>(
  context,
  builder: (_) => MusicSwitcher(router: GoRouter.maybeOf(context)),
);

/// `Switcher`: which server, which library, and playing only what is saved.
class MusicSwitcher extends ConsumerWidget {
  const MusicSwitcher({required this.router, super.key});

  /// The sheet closes before a page opens, so it can't look this up itself.
  final GoRouter? router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final activeId = ref.watch(currentServerIdProvider);
    final accounts = ref.watch(accountsProvider);
    final libraries = ref.watch(librariesProvider).valueOrNull ?? const [];
    final currentId = ref.watch(currentLibraryProvider).valueOrNull?.id;
    void close() => Navigator.of(context).pop();
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(s.yourMusic),
            for (final account in accounts)
              ServerAccountRow(
                account: account,
                active: account.serverId == activeId,
                onTap: () {
                  final auth = ref.read(authProvider.notifier);
                  close();
                  if (account.serverId != activeId) {
                    unawaited(auth.switchTo(account.serverId));
                  }
                },
              ),
            if (libraries.length > 1) ...[
              const SheetDivider(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
                child: Text(
                  s.librariesOnServer,
                  style: RondoText.caption.copyWith(
                    fontSize: 14,
                    color: AppPalette.from(context).muted,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final library in libraries)
                      RondoChip(
                        label: library.name,
                        selected: library.id == currentId,
                        onTap: () {
                          final current = ref.read(
                            currentLibraryProvider.notifier,
                          );
                          close();
                          unawaited(current.setLibrary(library));
                        },
                      ),
                  ],
                ),
              ),
            ],
            const SheetDivider(),
            SettingsSwitch(
              title: s.offline,
              subtitle: s.playOnlySaved,
              value: ref.watch(manualOfflineProvider),
              onChanged: (on) {
                final settings = ref.read(appSettingsProvider.notifier);
                // The first one is what lets the second one count.
                if (on) {
                  settings.setEnabled(
                    AppSetting.offlineModeToggle,
                    value: true,
                  );
                }
                settings.setEnabled(AppSetting.manualOffline, value: on);
              },
            ),
            SheetRow(
              icon: RondoIcons.plus,
              label: s.addAServer,
              onTap: () {
                close();
                unawaited(router?.push(Routes.addServer.path));
              },
            ),
            SheetRow(
              icon: RondoIcons.sliders,
              label: s.settings,
              onTap: () {
                close();
                router?.goNamed(Routes.settings.name);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
