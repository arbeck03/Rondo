import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The ring with a dot: progress through something that ends (an album, a
/// timer, a download, a trip). Never a song's position, which is a line.
///
/// The arc starts at the top and ends in a dot a little larger than the
/// stroke; the empty part leaves a gap around both ends.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    required this.value,
    required this.size,
    this.color,
    this.trackColor,
    this.semanticLabel,
    this.child,
    super.key,
  });

  /// 0 to 1.
  final double value;
  final double size;

  /// The text colour when null. Accent for what is switched on (a running
  /// timer, a connection).
  final Color? color;
  final Color? trackColor;
  final String? semanticLabel;

  /// What sits in the middle.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final v = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return Semantics(
      label: semanticLabel,
      value: semanticLabel == null ? null : '${(v * 100).round()}%',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: ProgressRingPainter(
            value: v,
            color: color ?? p.text,
            track: trackColor ?? p.ringTrack,
          ),
          child: child == null ? null : Center(child: child),
        ),
      ),
    );
  }
}

/// The ring while it isn't known how long something takes: a part of it turns
/// slowly, or stands still when animations are reduced.
class WaitingRing extends StatefulWidget {
  const WaitingRing({
    this.size = 30,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  State<WaitingRing> createState() => _WaitingRingState();
}

class _WaitingRingState extends State<WaitingRing>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      unawaited(_turn.repeat().orCancel.catchError((Object _) {}));
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.semanticLabel,
    child: ExcludeSemantics(
      child: RotationTransition(
        turns: _turn,
        child: ProgressRing(
          value: 0.3,
          size: widget.size,
          color: widget.color,
        ),
      ),
    ),
  );
}

/// The measures of a ring of one size, taken from `design/v2/RingUse`.
({double radius, double stroke, double dot}) ringMeasures(double size) {
  // Measured on the boards; sizes between two of them are interpolated.
  const known = [
    (38.0, 14.6, 3.4, 3.6),
    (46.0, 18.3, 3.6, 3.8),
    (52.0, 20.8, 4.0, 4.2),
    (58.0, 22.5, 5.0, 5.2),
    (120.0, 48.3, 9.0, 9.5),
    (190.0, 80.7, 11.0, 11.6),
  ];
  if (size <= known.first.$1) {
    final k = size / known.first.$1;
    return (
      radius: known.first.$2 * k,
      stroke: known.first.$3 * k,
      dot: known.first.$4 * k,
    );
  }
  for (var i = 1; i < known.length; i++) {
    final a = known[i - 1];
    final b = known[i];
    if (size > b.$1) continue;
    final t = (size - a.$1) / (b.$1 - a.$1);
    return (
      radius: a.$2 + (b.$2 - a.$2) * t,
      stroke: a.$3 + (b.$3 - a.$3) * t,
      dot: a.$4 + (b.$4 - a.$4) * t,
    );
  }
  final k = size / known.last.$1;
  return (
    radius: known.last.$2 * k,
    stroke: known.last.$3 * k,
    dot: known.last.$4 * k,
  );
}

class ProgressRingPainter extends CustomPainter {
  const ProgressRingPainter({
    required this.value,
    required this.color,
    required this.track,
  });

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final m = ringMeasures(size.shortestSide);
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: m.radius);
    final angle = 2 * pi * value;
    // Round caps reach half a stroke past the arc's ends.
    final cap = m.stroke / 2 / m.radius;
    final gap = (m.dot + m.stroke * 0.8) / m.radius;
    Paint line(Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = m.stroke
      ..strokeCap = StrokeCap.round
      ..color = c;

    if (value < 1) {
      final start = -pi / 2 + angle + gap + cap;
      final end = 3 * pi / 2 - (value == 0 ? gap : m.stroke / m.radius) - cap;
      if (end > start) {
        canvas.drawArc(rect, start, end - start, false, line(track));
      }
    }
    if (value > 0) {
      canvas.drawArc(rect, -pi / 2, angle, false, line(color));
    }
    canvas.drawCircle(
      center + Offset(sin(angle), -cos(angle)) * m.radius,
      m.dot,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(ProgressRingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}
