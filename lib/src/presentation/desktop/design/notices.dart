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

/// "Could not load this section." in a dashed box, with Retry.
class DeskSectionError extends StatelessWidget {
  const DeskSectionError({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return DeskDashedBox(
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

/// A dashed outline: the "we don't have this" surfaces of the boards.
class DeskDashedBox extends StatelessWidget {
  const DeskDashedBox({
    required this.child,
    this.radius = DeskRadius.menu,
    super.key,
  });

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedBorder(AppPalette.from(context).dim, radius),
    child: child,
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// A short message in a pill at the bottom of the content, above the player
/// bar, for three seconds.
void showDeskToast(BuildContext context, String message) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  final palette = AppPalette.from(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: DeskMetrics.sidebarWidth,
      right: 0,
      bottom: DeskMetrics.playerBarHeight + 3 * DeskMetrics.floatGap,
      child: Center(
        child: Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: palette.text,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                DeskIcon(DeskIcons.check, size: 16, color: palette.background),
                Text(
                  message,
                  style: DeskText.chip.copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.background,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  unawaited(
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (entry.mounted) entry.remove();
    }),
  );
}
