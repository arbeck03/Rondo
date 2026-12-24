import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/services/server_data_cleaner.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

Future<void> confirmRemoveAccount(
  BuildContext context,
  WidgetRef ref,
  ServerAccount account,
) async {
  final auth = ref.read(authProvider.notifier);
  final summary = await ServerDataCleaner(account.serverId).downloads();
  if (!context.mounted) return;
  final s = S.of(context);
  final confirmed = await showConfirmDialog(
    context,
    title: s.logOutOf(account.displayName),
    message: summary.songs == 0
        ? s.nothingOnServerChanges
        : s.leavesThisPhone(
            summary.songs,
            QueueCachePage.formatBytes(summary.bytes),
          ),
    cancelLabel: s.stay,
    confirmLabel: s.logout,
    destructive: true,
  );
  if (confirmed) await auth.removeAccount(account.serverId);
}

/// A server you are signed in to: which one, what it is, and how it answers
/// when it is the one in use.
class ServerAccountRow extends ConsumerWidget {
  const ServerAccountRow({
    required this.account,
    required this.active,
    required this.onTap,
    this.horizontalPadding = 20,
    super.key,
  });

  final ServerAccount account;
  final bool active;
  final VoidCallback onTap;
  final double horizontalPadding;

  String _details(S s, WidgetRef ref) {
    final type = account.productName ?? account.serverType.label;
    if (account.needsReauth) return s.signInAgain;
    if (!active) return type;
    final addresses = ref.watch(serverAddressesProvider);
    final connection = ref.watch(serverConnectionProvider);
    if (connection == ServerConnection.offline) {
      return '$type, ${s.noAnswerNow}';
    }
    final url = connection == ServerConnection.remote
        ? addresses?.remote
        : addresses?.home;
    final host = Uri.tryParse(url ?? '')?.host ?? '';
    if (host.isEmpty) return type;
    final took = ref.watch(serverAnswerTimeProvider)?.inMilliseconds;
    return took == null
        ? s.serverAt(type, host)
        : s.serverAnswers(type, host, took);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final asks = account.needsReauth;
    return Semantics(
      selected: active,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 70),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 8,
            ),
            child: Row(
              spacing: 14,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: RondoIcon(
                      asks ? RondoIcons.warning : RondoIcons.server,
                      size: 21,
                      color: asks ? p.error : p.text,
                    ),
                  ),
                ),
                Expanded(
                  child: TitleLines(
                    title: account.displayName,
                    subtitle: _details(S.of(context), ref),
                    titleLines: 2,
                    subtitleLines: 2,
                  ),
                ),
                if (active)
                  RondoIcon(RondoIcons.check, size: 22, color: p.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
