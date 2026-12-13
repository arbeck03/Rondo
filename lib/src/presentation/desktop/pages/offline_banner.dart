import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// `D-Offline`: the banner while offline mode is on, with Go online.
class DeskOfflineBanner extends ConsumerWidget {
  const DeskOfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: palette.selection,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.selectionLine),
        ),
        child: Row(
          spacing: 14,
          children: [
            DeskIcon(DeskIcons.offline, size: 22, color: palette.accent),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.offlineModeOn,
                    style: DeskText.bodyStrong.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: palette.text,
                    ),
                  ),
                  Text(
                    s.offlineModeMessage,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.menu.copyWith(
                      fontWeight: FontWeight.w500,
                      color: palette.text.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
            PillButton(
              label: s.goOnline,
              style: PillStyle.primary,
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
