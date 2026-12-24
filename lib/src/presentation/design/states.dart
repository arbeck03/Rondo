import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/design/headers.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// What a page says when it has nothing to show: one big line, one muted
/// explanation and the ways on. Fills the page from the left, as on the
/// boards `Broken`, `NoServerNow` and `OfflineNone`.
class PageState extends StatelessWidget {
  const PageState({
    required this.title,
    this.art,
    this.message,
    this.actions = const [],
    this.padding = const EdgeInsets.fromLTRB(28, 60, 28, 24),
    super.key,
  });

  final String title;

  /// A cover, an empty ring or the [FallenMark].
  final Widget? art;
  final String? message;

  /// The main button first.
  final List<Widget> actions;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final body = message;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (art case final art?) ...[art, const SizedBox(height: 30)],
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              style: RondoText.stateTitle.copyWith(color: p.text),
            ),
          ),
          if (body != null) ...[
            const SizedBox(height: 12),
            Text(
              body,
              style: RondoText.body.copyWith(fontSize: 17, color: p.muted),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 24),
            Wrap(spacing: 10, runSpacing: 10, children: actions),
          ],
        ],
      ),
    );
  }
}

/// The logo with its dot fallen off: something didn't work.
class FallenMark extends StatelessWidget {
  const FallenMark({this.size = 110, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _FallenMarkPainter(ring: p.track, dot: p.accent),
        ),
      ),
    );
  }
}

class _FallenMarkPainter extends CustomPainter {
  const _FallenMarkPainter({required this.ring, required this.dot});

  final Color ring;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100;
    canvas
      ..drawArc(
        Rect.fromCircle(center: Offset(50 * k, 50 * k), radius: 32 * k),
        0,
        3 * 3.141592653589793 / 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13 * k
          ..strokeCap = StrokeCap.round
          ..color = ring,
      )
      ..drawCircle(Offset(78 * k, 78 * k), 12 * k, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_FallenMarkPainter old) =>
      old.ring != ring || old.dot != dot;
}

/// A smaller message inside a list or sheet that is empty or failed: an
/// icon, a 20/600 title, an optional muted line and one action.
class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
    this.horizontalPadding = 28,
    super.key,
  });

  final RondoIcons icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Less inside a page that already keeps its distance.
  final double horizontalPadding;

  /// Draws the icon in the error colour.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final body = message;
    final action = actionLabel;
    return Align(
      alignment: Alignment.topLeft,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          32,
          horizontalPadding,
          24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RondoIcon(icon, size: 34, color: isError ? p.error : p.muted),
            const SizedBox(height: 16),
            Text(
              title,
              style: RondoText.sheetTitle.copyWith(color: p.text),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(body, style: RondoText.body.copyWith(color: p.muted)),
            ],
            if (action != null) ...[
              const SizedBox(height: 20),
              PrimaryButton(label: action, expand: false, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

/// A notice that stays until it is dealt with ("You're offline by choice",
/// with Go online): a surface block with an icon, two lines and what to do.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
    this.isError = false,
    this.margin = const EdgeInsets.fromLTRB(16, 4, 16, 10),
    super.key,
  });

  final RondoIcons icon;
  final String title;
  final String? message;
  final List<({String label, VoidCallback onTap})> actions;
  final bool isError;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final body = message;
    final lines = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: RondoText.label.copyWith(color: p.text, height: 1.4),
        ),
        if (body != null)
          Text(
            body,
            style: RondoText.caption.copyWith(
              fontSize: 14,
              height: 1.4,
              color: p.muted,
            ),
          ),
      ],
    );
    final buttons = [
      for (final action in actions)
        TextAction(
          label: action.label,
          color: p.text,
          padding: 10,
          onPressed: action.onTap,
        ),
    ];
    // Large text or two actions: the buttons go under the lines.
    final stacked =
        actions.length > 1 || MediaQuery.textScalerOf(context).scale(14) > 20;
    return Padding(
      padding: margin,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Material(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              children: [
                RondoIcon(icon, size: 22, color: isError ? p.error : p.text),
                const SizedBox(width: 14),
                Expanded(
                  child: stacked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 4),
                            lines,
                            Wrap(
                              alignment: WrapAlignment.end,
                              children: buttons,
                            ),
                          ],
                        )
                      : lines,
                ),
                if (!stacked) ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The 2 px progress line inside the bar and under downloads.
class ProgressLine extends StatelessWidget {
  const ProgressLine({required this.value, this.height = 2, super.key});

  /// 0 to 1; null shows an indeterminate line.
  final double? value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox(
      height: height,
      child: LinearProgressIndicator(
        value: value?.clamp(0, 1),
        minHeight: height,
        color: p.text,
        backgroundColor: p.divider,
        borderRadius: BorderRadius.zero,
      ),
    );
  }
}
