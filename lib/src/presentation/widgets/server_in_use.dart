import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/library_selector_button.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// The server playing, which opens the switcher.
class ServerInUse extends ConsumerWidget {
  const ServerInUse({this.padding = 14, super.key});

  final double padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final serverId = ref.watch(currentServerIdProvider);
    final name = ref
        .watch(accountsProvider)
        .where((account) => account.serverId == serverId)
        .firstOrNull
        ?.displayName;
    final offline =
        ref.watch(isOfflineProvider) || ref.watch(manualOfflineProvider);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => unawaited(showMusicSwitcher(context)),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Row(
              spacing: 8,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: offline ? p.muted : p.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                Flexible(
                  child: Text(
                    name ?? S.of(context).yourMusic,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RondoText.caption.copyWith(
                      fontSize: 14,
                      color: p.muted,
                    ),
                  ),
                ),
                RondoIcon(RondoIcons.chevronDown, size: 15, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
