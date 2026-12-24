import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/pending_changes_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Home without the server: why, how many changes wait for it, and the way
/// back when the user chose to be offline.
class DeskOfflineBanner extends ConsumerWidget {
  const DeskOfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final chosen = ref.watch(manualOfflineProvider);
    final waiting = ref.watch(pendingChangesProvider).length;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.fromLTRB(22, 14, 18, 14),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(DeskRadius.card),
        ),
        child: Row(
          spacing: 18,
          children: [
            DeskIcon(DeskIcons.download, size: 24, color: palette.text),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    chosen ? s.youAreOffline : s.serverAway,
                    style: DeskText.playing.copyWith(color: palette.text),
                  ),
                  Text(
                    s.offlineExplained,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
            if (waiting > 0)
              Text(
                s.changesWaiting(waiting),
                style: DeskText.menu.copyWith(
                  fontWeight: FontWeight.w400,
                  color: palette.muted,
                ),
              ),
            if (chosen)
              PillButton(
                label: s.goOnline,
                style: PillStyle.primary,
                height: 40,
                onPressed: () => ref
                    .read(appSettingsProvider.notifier)
                    .setEnabled(AppSetting.manualOffline, value: false),
              ),
          ],
        ),
      ),
    );
  }
}
