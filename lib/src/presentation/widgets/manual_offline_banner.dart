import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';

/// Offline was switched on by hand.
class ManualOfflineBanner extends ConsumerWidget {
  const ManualOfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return NoticeBanner(
      icon: RondoIcons.cloudOff,
      title: s.offlineByChoice,
      message: s.onlySavedPlays,
      actions: [
        (
          label: s.goOnline,
          onTap: () => ref
              .read(appSettingsProvider.notifier)
              .setEnabled(AppSetting.manualOffline, value: false),
        ),
      ],
    );
  }
}
