import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';

/// The colours of a mix of Drift (board `Drift`), around the ring.
List<Color> driftColours(DriftStart start) => switch (start) {
  DriftStart.calm => const [
    Color(0xFF8FE3D0),
    Color(0xFF2C7F8C),
    Color(0xFF3A56B5),
    Color(0xFF7C7FE0),
  ],
  DriftStart.loud => const [
    Color(0xFFFF4D6A),
    Color(0xFFFF7A3D),
    Color(0xFFFBB917),
    Color(0xFFE0408F),
  ],
  DriftStart.forgotten => const [
    Color(0xFFF0C98B),
    Color(0xFFB5654A),
    Color(0xFF7A4A8C),
    Color(0xFFD9A441),
  ],
  DriftStart.neverPlayed => const [
    Color(0xFFB8F26B),
    Color(0xFF35B07A),
    Color(0xFF2B8FD0),
    Color(0xFFE8E36A),
  ],
  _ => const [
    Color(0xFF7FD6FF),
    Color(0xFF4B5BD6),
    Color(0xFFB44CC8),
    Color(0xFFFF7A59),
    Color(0xFFFBB917),
  ],
};

/// The large ring: [child] is its button, [cover] the round cover in the gap
/// at the upper right; without one the ring is closed. While [running] it
/// turns and its glow breathes, unless animations are reduced.
class DriftRing extends StatefulWidget {
  const DriftRing({
    required this.size,
    required this.colours,
    required this.running,
    required this.child,
    this.cover,
    super.key,
  });

  /// Drawn at this size on the board; everything else follows it.
  static const double boardSize = 300;

  final double size;
  final List<Color> colours;
  final bool running;
  final Widget? cover;
  final Widget child;

  @override
  State<DriftRing> createState() => _DriftRingState();
}

class _DriftRingState extends State<DriftRing> with TickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3500),
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: 1.07,
  ).animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  void _sync() {
    if (widget.running && !MediaQuery.disableAnimationsOf(context)) {
      if (_turn.isAnimating) return;
      unawaited(_turn.repeat().orCancel.catchError((Object _) {}));
      unawaited(
        _breath.repeat(reverse: true).orCancel.catchError((Object _) {}),
      );
    } else {
      _turn.stop();
      _breath.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(DriftRing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _turn.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.size / DriftRing.boardSize;
    final cover = widget.cover;
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -105 * k,
            top: -105 * k,
            width: 510 * k,
            height: 510 * k,
            child: IgnorePointer(
              child: ScaleTransition(
                scale: _scale,
                child: RepaintBoundary(
                  child: CustomPaint(painter: _GlowPainter(widget.colours)),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _RingPainter(
                  colours: widget.colours,
                  turn: _turn,
                  open: cover != null,
                ),
              ),
            ),
          ),
          Positioned.fill(
            left: 38 * k,
            top: 38 * k,
            right: 38 * k,
            bottom: 38 * k,
            child: widget.child,
          ),
          if (cover != null)
            Positioned(
              left: 210.6 * k,
              top: 15.4 * k,
              width: 74 * k,
              height: 74 * k,
              child: cover,
            ),
        ],
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter(this.colours);

  final List<Color> colours;

  static const _spots = [
    (Offset(0.36, 0.36), 0x66),
    (Offset(0.66, 0.42), 0x77),
    (Offset(0.60, 0.66), 0x66),
    (Offset(0.36, 0.64), 0x55),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (index, (at, alpha)) in _spots.indexed.toList().reversed) {
      final colour = colours[index % colours.length];
      final center = Offset(at.dx * size.width, at.dy * size.height);
      // A CSS circle reaches the farthest corner; these end at 38% of that.
      final corner = Offset(
        max(at.dx, 1 - at.dx) * size.width,
        max(at.dy, 1 - at.dy) * size.height,
      );
      final radius = corner.distance * 0.38;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [colour.withAlpha(alpha), colour.withAlpha(0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.colours != colours;
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.colours, required this.turn, required this.open})
    : super(repaint: turn);

  final List<Color> colours;
  final Animation<double> turn;
  final bool open;

  /// Where the ring stops and goes on around the cover, from the top.
  static const double _gapStart = 16 * pi / 180;
  static const double _gapEnd = 74 * pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / DriftRing.boardSize;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: 134.5 * k,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 29 * k
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [...colours, colours.first],
        transform: GradientRotation(turn.value * 2 * pi - pi / 2),
      ).createShader(Offset.zero & size);
    if (open) {
      canvas.drawArc(
        rect,
        _gapEnd - pi / 2,
        2 * pi - (_gapEnd - _gapStart),
        false,
        paint,
      );
    } else {
      canvas.drawOval(rect, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.colours != colours || old.open != open;
}

/// The small ring of a mix in the row under the large one.
class DriftMixRing extends StatelessWidget {
  const DriftMixRing({required this.colours, required this.child, super.key});

  static const double size = 72;

  final List<Color> colours;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _MixRingPainter(colours),
      child: Center(child: ClipOval(child: child)),
    ),
  );
}

class _MixRingPainter extends CustomPainter {
  const _MixRingPainter(this.colours);

  final List<Color> colours;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    size.width / 2 - 2.5,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..shader = SweepGradient(
        colors: [...colours, colours.first],
        transform: const GradientRotation(-pi / 2),
      ).createShader(Offset.zero & size),
  );

  @override
  bool shouldRepaint(_MixRingPainter old) => old.colours != colours;
}
