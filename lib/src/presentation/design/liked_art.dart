import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The Liked songs cover, in the style of `GenreArt`: a dark ground with
/// hearts rippling out from one filled heart.
///
/// The app shows the cover as `assets/images/liked_songs.jpg` (so that media
/// notifications can show it too); that file is this painting at 1024 px,
/// rendered by `test/presentation/design/liked_art_test.dart`.
class LikedArt extends StatelessWidget {
  const LikedArt({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(painter: LikedArtPainter(), child: SizedBox.expand()),
  );
}

class LikedArtPainter extends CustomPainter {
  const LikedArtPainter();

  static const ground = Color(0xFF2A0B18);
  static const tone = Color(0xFFFF4D6D);
  static const accent = Color(0xFFFFA3B8);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final s = size.shortestSide;
    canvas
      ..clipRect(rect)
      ..drawRect(rect, Paint()..color = ground);

    final centre = Offset(size.width * 0.68, size.height * 0.34);
    // A warm glow behind the heart.
    canvas.drawCircle(
      centre,
      s * 0.7,
      Paint()
        ..shader = ui.Gradient.radial(centre, s * 0.7, [
          tone.withValues(alpha: 0.35),
          tone.withValues(alpha: 0),
        ]),
    );
    // Ripples, like the rings of the genre covers.
    for (var i = 5; i >= 1; i--) {
      canvas.drawPath(
        heart(centre, s * (0.09 + i * 0.1)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.022
          ..strokeJoin = StrokeJoin.round
          ..color = (i.isEven ? accent : tone).withValues(
            alpha: 0.8 - i * 0.12,
          ),
      );
    }
    canvas.drawPath(
      heart(centre, s * 0.09),
      Paint()
        ..shader = ui.Gradient.linear(
          centre - Offset(0, s * 0.1),
          centre + Offset(0, s * 0.1),
          [accent, tone],
        ),
    );
  }

  /// A heart about `2 * radius` wide, centred on [centre].
  static Path heart(Offset centre, double radius) {
    final path = Path();
    for (var i = 0; i <= 120; i++) {
      final t = i / 120 * math.pi * 2;
      final x = 16 * math.pow(math.sin(t), 3);
      final y =
          13 * math.cos(t) -
          5 * math.cos(2 * t) -
          2 * math.cos(3 * t) -
          math.cos(4 * t);
      // The curve spans x ±16 and y −17…12; centre it vertically.
      final p = centre + Offset(x / 16 * radius, -(y + 2.5) / 16 * radius);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(LikedArtPainter oldDelegate) => false;
}
