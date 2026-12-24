import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The Rondo mark on its own: the open ring with a dot, painted in [color].
///
/// The geometry matches the splash SVG (`ice-S-Splash`, viewBox 100 × 100),
/// so the mark fills about three quarters of the requested square.
class RondoMark extends StatelessWidget {
  const RondoMark({this.size = 36, this.color, this.dotColor, super.key});

  final double size;
  final Color? color;

  /// The dot in a colour of its own; the ring's when null.
  final Color? dotColor;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: RondoMarkPainter(
      color ?? AppPalette.from(context).onAccent,
      dotColor: dotColor,
    ),
  );
}

/// Paints the mark into a square; the tray icons are rendered with it too
/// (`test/tool/render_tray_icons_test.dart`).
class RondoMarkPainter extends CustomPainter {
  const RondoMarkPainter(this.color, {this.dotColor});

  final Color color;
  final Color? dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 100;
    canvas
      ..save()
      ..scale(scale);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    final ring = Path()
      ..moveTo(50, 18)
      ..arcTo(
        Rect.fromCircle(center: const Offset(50, 50), radius: 32),
        -math.pi / 2,
        -3 * math.pi / 2,
        false,
      );
    canvas
      ..drawPath(ring, stroke)
      ..drawCircle(const Offset(76, 24), 12, Paint()..color = dotColor ?? color)
      ..restore();
  }

  @override
  bool shouldRepaint(RondoMarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dotColor != dotColor;
}

/// The mark in an accent tile: the app's in-app logo (`ice-brand`).
class RondoLogoTile extends StatelessWidget {
  const RondoLogoTile({this.size = 72, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: p.accent,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      alignment: Alignment.center,
      child: RondoMark(size: size * 0.625, color: p.onAccent),
    );
  }
}

/// The "Rondo" wordmark: Manrope Bold, −0.01em.
class Wordmark extends StatelessWidget {
  const Wordmark({this.size = 34, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Text(
    'Rondo',
    style: TextStyle(
      fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: -size * 0.01,
      height: 1.45,
      color: AppPalette.from(context).text,
    ),
  );
}
