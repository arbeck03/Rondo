import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/app_log.dart';
import 'package:jplayer/src/presentation/widgets/server_address_settings.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

/// What a page says when its music didn't come: the server can't be reached
/// (`NoServerNow`), or it answered with something else (`Broken`).
class LoadTrouble extends ConsumerWidget {
  const LoadTrouble({
    this.onRetry,
    this.edge = 28,
    this.offerAddress = false,
    super.key,
  });

  /// Asks again; without a connection the server is looked for first.
  final VoidCallback? onRetry;
  final double edge;

  /// Offers to set the server's address for away while it can't be reached.
  final bool offerAddress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final padding = EdgeInsets.fromLTRB(edge, 60, edge, 24);
    if (!ref.watch(isOfflineProvider)) {
      return PageState(
        art: const FallenMark(),
        title: s.pageDidntLoad,
        message: s.pageDidntLoadText,
        padding: padding,
        actions: [
          if (onRetry case final retry?)
            PrimaryButton(
              icon: RondoIcons.refresh,
              label: s.tryAgain,
              expand: false,
              onPressed: retry,
            ),
          SecondaryButton(
            label: s.seeLog,
            onPressed: () => unawaited(showAppLog(context)),
          ),
        ],
      );
    }
    final here = PrimaryButton(
      label: s.playWhatsHere,
      expand: false,
      onPressed: () => context.goNamed(Routes.downloads.name),
    );
    if (ref.watch(manualOfflineProvider)) {
      return PageState(
        art: const FallenMark(),
        title: s.offlineByChoice,
        message: s.onlySavedPlays,
        padding: padding,
        actions: [
          here,
          SecondaryButton(
            label: s.goOnline,
            onPressed: () => ref
                .read(appSettingsProvider.notifier)
                .setEnabled(AppSetting.manualOffline, value: false),
          ),
        ],
      );
    }
    final addresses = ref.watch(serverAddressesProvider);
    final away = addresses?.remote != null;
    return PageState(
      art: const FallenMark(),
      title: s.cantReachServer,
      message: away ? s.cantReachServerTwoText : s.cantReachServerText,
      padding: padding,
      actions: [
        here,
        SecondaryButton(
          icon: RondoIcons.refresh,
          label: s.tryAgain,
          onPressed: () => unawaited(_look(ref)),
        ),
        if (offerAddress && addresses != null)
          SecondaryButton(
            label: away ? s.changeAwayAddress : s.addAwayAddress,
            onPressed: () => unawaited(showAddressSheet(context, away: true)),
          ),
      ],
    );
  }

  Future<void> _look(WidgetRef ref) async {
    final found = await ref.read(connectivityProvider.notifier).refresh();
    if (found) onRetry?.call();
  }
}
