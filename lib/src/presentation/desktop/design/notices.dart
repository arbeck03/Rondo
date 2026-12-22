import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A one-line notice on the selection fill, with an action and a close button.
class DeskNotice extends StatelessWidget {
  const DeskNotice({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.onClose,
    super.key,
  });

  final DeskIcons icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.selection,
        borderRadius: BorderRadius.circular(DeskRadius.menu),
        border: Border.all(color: palette.selectionLine),
      ),
      child: Row(
        spacing: 12,
        children: [
          DeskIcon(icon, size: 18, color: palette.accent),
          Expanded(
            child: Text(
              message,
              style: DeskText.chip.copyWith(color: palette.text),
            ),
          ),
          if (actionLabel != null)
            PillButton(
              label: actionLabel!,
              style: PillStyle.primary,
              height: 30,
              onPressed: onAction,
            ),
          if (onClose != null)
            DeskIconButton(
              icon: DeskIcons.close,
              label: S.of(context).close,
              size: 28,
              iconSize: 14,
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}

/// "Could not load this section." in a soft box, with Retry.
class DeskSectionError extends StatelessWidget {
  const DeskSectionError({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return DeskSoftBox(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          spacing: 12,
          children: [
            DeskIcon(DeskIcons.warning, size: 18, color: palette.muted),
            Expanded(
              child: Text(
                s.sectionFailed,
                style: DeskText.menu.copyWith(color: palette.muted),
              ),
            ),
            PillButton(
              label: s.retry,
              icon: DeskIcons.refresh,
              height: 30,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// A quiet panel for the "we don't have this" surfaces: a faint fill with a
/// hairline, no dashes (the dashed outline looked broken on real screens).
class DeskSoftBox extends StatelessWidget {
  const DeskSoftBox({
    required this.child,
    this.radius = DeskRadius.menu,
    super.key,
  });

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          palette.text.withValues(alpha: 0.03),
          palette.surface,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.divider.withValues(alpha: 0.6)),
      ),
      child: child,
    );
  }
}

/// A short message in a pill at the bottom of the content, above the player
/// bar, for three seconds; with an action, for eight, and the action ends it.
void showDeskToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  bool problem = false,
}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  final palette = AppPalette.from(context);
  late final OverlayEntry entry;
  void close() {
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: DeskMetrics.sidebarWidth,
      right: 0,
      bottom: DeskMetrics.playerBarHeight + 3 * DeskMetrics.floatGap,
      child: Center(
        // An overlay entry sits outside the page's Material: without one the
        // text falls back to Flutter's unstyled look (monospace, yellow
        // underline).
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                onAction == null ? 10 : 6,
                onAction == null ? 16 : 6,
                onAction == null ? 10 : 6,
              ),
              decoration: BoxDecoration(
                color: palette.text,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  DeskIcon(
                    problem ? DeskIcons.warning : DeskIcons.check,
                    size: 16,
                    color: palette.background,
                  ),
                  Flexible(
                    child: Text(
                      message,
                      style: DeskText.chip.copyWith(
                        fontWeight: FontWeight.w800,
                        color: palette.background,
                      ),
                    ),
                  ),
                  if (onAction != null)
                    _ToastAction(
                      label: actionLabel ?? 'Retry',
                      onPressed: () {
                        close();
                        onAction();
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  unawaited(
    Future<void>.delayed(Duration(seconds: onAction == null ? 3 : 8), close),
  );
}

class _ToastAction extends StatelessWidget {
  const _ToastAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Material(
      color: palette.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Text(
            label,
            style: DeskText.chip.copyWith(
              fontWeight: FontWeight.w800,
              color: palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
