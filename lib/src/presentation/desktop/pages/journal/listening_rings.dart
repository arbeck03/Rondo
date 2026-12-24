import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A stretch of a day in hours (7.5 is half past seven) and its colour.
typedef DayArc = ({double from, double to, Color color});

/// A day as a ring of 24 hours, midnight at the top (board `Journal`).
class DayRing extends StatelessWidget {
  const DayRing({
    required this.arcs,
    required this.child,
    this.now,
    this.size = 360,
    super.key,
  });

  final List<DayArc> arcs;

  /// The hour it is, for today.
  final double? now;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _DayRingPainter(
          arcs: arcs,
          now: now,
          track: p.surface,
          text: _labelStyle(context),
          dot: p.accent,
          background: p.background,
        ),
        child: Center(child: child),
      ),
    );
  }
}

TextStyle _labelStyle(BuildContext context) =>
    DefaultTextStyle.of(context).style.merge(
      DeskText.small.copyWith(
        fontWeight: FontWeight.w400,
        color: AppPalette.from(context).muted,
      ),
    );

void _paintLabel(Canvas canvas, Offset at, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  painter
    ..paint(canvas, at - Offset(painter.width / 2, painter.height / 2))
    ..dispose();
}

class _DayRingPainter extends CustomPainter {
  const _DayRingPainter({
    required this.arcs,
    required this.now,
    required this.track,
    required this.text,
    required this.dot,
    required this.background,
  });

  final List<DayArc> arcs;
  final double? now;
  final Color track;
  final TextStyle text;
  final Color dot;
  final Color background;

  static double _angle(double hour) => hour / 24 * 2 * pi - pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.shortestSide / 304;
    final center = size.center(Offset.zero);
    final radius = 138 * k;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24 * k;
    canvas.drawCircle(center, radius, stroke..color = track);
    for (final arc in arcs) {
      // Three minutes is the least the eye can find.
      final sweep = max(arc.to - arc.from, 0.05) / 24 * 2 * pi;
      canvas.drawArc(
        rect,
        _angle(arc.from),
        sweep,
        false,
        stroke..color = arc.color,
      );
    }
    for (final (hour, label) in [(0, '0'), (6, '6'), (12, '12'), (18, '18')]) {
      _paintLabel(
        canvas,
        center + Offset.fromDirection(_angle(hour.toDouble()), 108 * k),
        label,
        text,
      );
    }
    if (now case final hour?) {
      final at = center + Offset.fromDirection(_angle(hour), radius);
      canvas
        ..drawCircle(at, 10 * k, Paint()..color = background)
        ..drawCircle(at, 6 * k, Paint()..color = dot);
    }
  }

  @override
  bool shouldRepaint(_DayRingPainter old) =>
      old.arcs != arcs || old.now != now || old.track != track;
}

/// A part of a [WedgeRing]: how much, in which colour, and its label.
typedef Wedge = ({double value, Color? color, String label});

/// Days or months around a circle, longer where more was played (board
/// `Year`).
class WedgeRing extends StatelessWidget {
  const WedgeRing({
    required this.wedges,
    required this.child,
    this.size = 400,
    super.key,
  });

  final List<Wedge> wedges;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _WedgePainter(
          wedges: wedges,
          track: p.surface,
          text: _labelStyle(context),
          fallback: p.muted,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _WedgePainter extends CustomPainter {
  const _WedgePainter({
    required this.wedges,
    required this.track,
    required this.text,
    required this.fallback,
  });

  final List<Wedge> wedges;
  final Color track;
  final TextStyle text;
  final Color fallback;

  @override
  void paint(Canvas canvas, Size size) {
    if (wedges.isEmpty) return;
    final k = size.shortestSide / 340;
    final center = size.center(Offset.zero);
    final inner = 74 * k;
    final most = wedges.map((wedge) => wedge.value).reduce(max);
    final turn = 2 * pi / wedges.length;
    // The edges of two neighbours run side by side, not to the middle.
    final gap = (wedges.length > 12 ? 2.0 : 5.6) * k;
    for (final (i, (:value, :color, :label)) in wedges.indexed) {
      final from = i * turn - pi / 2;
      final outer = value <= 0 || most <= 0
          ? inner + 6 * k
          : inner + (10 + 62 * value / most) * k;
      final innerOff = asin(gap / 2 / inner);
      final outerOff = asin(gap / 2 / outer);
      final path = Path()
        ..arcTo(
          Rect.fromCircle(center: center, radius: outer),
          from + outerOff,
          turn - 2 * outerOff,
          true,
        )
        ..arcTo(
          Rect.fromCircle(center: center, radius: inner),
          from + turn - innerOff,
          -(turn - 2 * innerOff),
          false,
        )
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = value <= 0 ? track : color ?? fallback,
      );
      if (label.isNotEmpty) {
        _paintLabel(
          canvas,
          center + Offset.fromDirection(from + turn / 2, 160 * k),
          label,
          text,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WedgePainter old) =>
      old.wedges != wedges || old.track != track;
}
