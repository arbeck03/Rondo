import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The On Repeat cover, a sibling of `LikedArt`: a dark ground with loops
/// circling one bright point, like a groove played over and over.
///
/// The app shows the cover as `assets/images/on_repeat.jpg` (so that media
/// notifications can show it too); that file is this painting at 1024 px,
/// rendered by `test/presentation/design/on_repeat_art_test.dart`.
class OnRepeatArt extends StatelessWidget {
  const OnRepeatArt({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(painter: OnRepeatArtPainter(), child: SizedBox.expand()),
  );
}

class OnRepeatArtPainter extends CustomPainter {
  const OnRepeatArtPainter();

  static const ground = Color(0xFF061C1E);
  static const tone = Color(0xFF22C3A6);
  static const accent = Color(0xFFA6F5E4);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final s = size.shortestSide;
    canvas
      ..clipRect(rect)
      ..drawRect(rect, Paint()..color = ground);

    // Mirrors the Liked cover: that one sits top right, this one bottom left.
    final centre = Offset(size.width * 0.36, size.height * 0.62);
    canvas.drawCircle(
      centre,
      s * 0.75,
      Paint()
        ..shader = ui.Gradient.radial(centre, s * 0.75, [
          tone.withValues(alpha: 0.32),
          tone.withValues(alpha: 0),
        ]),
    );

    // Loops: open arcs whose gaps turn a little further on each lap, so the
    // set reads as one spiral going round and round.
    const laps = 6;
    for (var i = laps; i >= 1; i--) {
      final radius = s * (0.08 + i * 0.085);
      final start = -math.pi / 2 + i * 0.55;
      const sweep = math.pi * 2 * 0.82;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.022
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = (i.isEven ? accent : tone).withValues(
          alpha: 0.85 - i * 0.11,
        );
      final path = Path()
        ..addArc(Rect.fromCircle(center: centre, radius: radius), start, sweep);
      if (i == 1) {
        // One chevron, on the innermost loop, pointing along it.
        final end = start + sweep;
        final out = Offset(math.cos(end), math.sin(end));
        final along = Offset(-math.sin(end), math.cos(end));
        final tip = centre + out * radius;
        final w = s * 0.032;
        path
          ..moveTo(
            tip.dx - along.dx * w + out.dx * w,
            tip.dy - along.dy * w + out.dy * w,
          )
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(
            tip.dx - along.dx * w - out.dx * w,
            tip.dy - along.dy * w - out.dy * w,
          );
      }
      canvas.drawPath(path, paint);
    }

    // The bright point everything circles.
    canvas.drawCircle(
      centre,
      s * 0.07,
      Paint()
        ..shader = ui.Gradient.linear(
          centre - Offset(0, s * 0.07),
          centre + Offset(0, s * 0.07),
          [accent, tone],
        ),
    );
  }

  @override
  bool shouldRepaint(OnRepeatArtPainter oldDelegate) => false;
}
