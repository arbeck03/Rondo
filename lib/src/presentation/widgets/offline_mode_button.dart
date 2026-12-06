import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Toggles manual offline mode (`ice-H-Full`, `ice-H-ManualOffline`).
class OfflineModeButton extends ConsumerWidget {
  const OfflineModeButton({this.iconSize = 22, super.key});

  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(manualOfflineProvider);
    final p = AppPalette.from(context);
    final s = S.of(context);
    return Semantics(
      toggled: offline,
      child: IconButton(
        tooltip: offline ? s.leaveOfflineMode : s.goOffline,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        icon: RondoIcon(
          RondoIcons.cloud,
          size: iconSize,
          color: offline ? p.accent : p.text,
        ),
        onPressed: () => ref
            .read(appSettingsProvider.notifier)
            .setEnabled(AppSetting.manualOffline, value: !offline),
      ),
    );
  }
}
