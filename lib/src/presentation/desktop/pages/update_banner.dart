import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/update/update_check.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// `D-States`' Home notice: a newer version is out, with Download and
/// close. Closing hides it until the next version.
class DeskUpdateBanner extends ConsumerWidget {
  const DeskUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final state = ref.watch(updateCheckProvider);
    final update = state.update;
    if (!state.showNotice || update == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
          decoration: BoxDecoration(
            color: palette.selection,
            borderRadius: BorderRadius.circular(DeskRadius.card - 2),
            border: Border.all(color: palette.selectionLine),
          ),
          child: Row(
            spacing: 14,
            children: [
              DeskIcon(DeskIcons.download, size: 18, color: palette.accent),
              Expanded(
                child: Text(
                  s.versionIsAvailable(update.version),
                  style: DeskText.menu.copyWith(
                    fontWeight: FontWeight.w700,
                    color: palette.text,
                  ),
                ),
              ),
              PillButton(
                label: s.download,
                style: PillStyle.primary,
                height: 32,
                onPressed: () => unawaited(
                  launchUrl(update.url, mode: LaunchMode.externalApplication),
                ),
              ),
              DeskIconButton(
                icon: DeskIcons.close,
                label: s.close,
                size: 32,
                iconSize: 15,
                color: palette.muted,
                onPressed: () => unawaited(
                  ref.read(updateCheckProvider.notifier).dismiss(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
