import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/services/server_data_cleaner.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// The server and library menu of the sidebar card: each server under its
/// name, its libraries below; then Add server and Manage servers.
Future<void> showServerSwitcher(
  BuildContext context,
  WidgetRef ref, {
  required Offset position,
  double width = 300,
}) {
  final s = S.of(context);
  final auth = ref.read(authProvider.notifier);
  final activeId = ref.read(currentServerIdProvider);
  final current = ref.read(currentLibraryProvider).valueOrNull;
  final active = ref.read(librariesProvider).valueOrNull ?? const [];
  final router = GoRouter.maybeOf(context);

  String header(ServerAccount account) => [
    account.displayName,
    ?account.userName,
    ?productLabel(account.productName),
  ].join(' · ');

  List<SavedLibrary> librariesOf(ServerAccount account) {
    final fetched = ref
        .read(accountLibrariesProvider(account.serverId))
        .valueOrNull;
    final known = fetched == null || fetched.isEmpty
        ? account.libraries
        : fetched;
    if (known.isNotEmpty) return known;
    return [
      if (account.libraryId case final id?)
        SavedLibrary(id: id, name: account.libraryName ?? '', path: null),
    ];
  }

  final entries = <DeskMenuEntry>[];
  for (final account in ref.read(accountsProvider)) {
    if (entries.isNotEmpty) entries.add(const DeskMenuDivider());
    entries.add(DeskMenuHeader(header(account)));
    if (account.serverId == activeId) {
      for (final library in active) {
        entries.add(
          DeskMenuItem(
            label: library.name,
            checked: library.id == current?.id,
            onSelected: () => unawaited(
              ref.read(currentLibraryProvider.notifier).setLibrary(library),
            ),
          ),
        );
      }
    } else if (account.needsReauth) {
      entries.add(
        DeskMenuItem(
          label: s.signInAgain,
          icon: DeskIcons.warning,
          onSelected: () => unawaited(auth.switchTo(account.serverId)),
        ),
      );
    } else {
      final libraries = librariesOf(account);
      if (libraries.isEmpty) {
        entries.add(
          DeskMenuItem(
            label: s.openServer,
            icon: DeskIcons.server,
            onSelected: () => unawaited(auth.switchTo(account.serverId)),
          ),
        );
      }
      for (final library in libraries) {
        entries.add(
          DeskMenuItem(
            label: library.name,
            checked: false,
            onSelected: () => unawaited(
              auth.switchTo(account.serverId, library: library.toItem()),
            ),
          ),
        );
      }
    }
  }
  entries.addAll([
    const DeskMenuDivider(),
    DeskMenuItem(
      label: s.addServer,
      icon: DeskIcons.plus,
      onSelected: () => router?.go('/add-server'),
    ),
    DeskMenuItem(
      label: s.manageServers,
      icon: DeskIcons.settings,
      onSelected: () => router?.go(DeskSettingsSection.servers.path),
    ),
  ]);

  return showDeskMenu(
    context,
    position: position,
    entries: entries,
    width: width,
  );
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
