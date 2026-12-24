import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The big round button of Home: an open ring whose colours turn while it
/// plays, with the song's cover where the logo has its dot.
class DriftRing extends StatefulWidget {
  const DriftRing({
    required this.playing,
    required this.label,
    required this.onPressed,
    this.cover,
    this.size = 208,
    super.key,
  });

  final bool playing;
  final String label;
  final VoidCallback? onPressed;
  final ImageProvider? cover;
  final double size;

  @override
  State<DriftRing> createState() => _DriftRingState();
}

class _DriftRingState extends State<DriftRing>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(DriftRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final turning = widget.playing && !MediaQuery.disableAnimationsOf(context);
    if (turning == _turn.isAnimating) return;
    turning ? _turn.repeat() : _turn.stop();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final scale = widget.size / 208;
    return DeskPressable(
      onPressed: widget.onPressed,
      label: widget.label,
      tooltip: widget.label,
      radius: widget.size / 2,
      builder: (context, hovered) => SizedBox.square(
        dimension: widget.size,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _DriftPainter(_turn)),
              ),
            ),
            if (hovered)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(34 * scale),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.surface,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 143.5 * scale,
              top: 12.5 * scale,
              child: DeskCover(
                size: 52 * scale,
                circle: true,
                fallback: DeskIcons.disc,
                image: widget.cover,
              ),
            ),
            Center(
              child: DeskIcon(
                widget.playing ? DeskIcons.pause : DeskIcons.play,
                size: 62 * scale,
                color: palette.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriftPainter extends CustomPainter {
  const _DriftPainter(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  /// The gap of the logo: from 16 to 74 degrees, clockwise from the top.
  static const _gapStart = 16.0;
  static const _gapEnd = 74.0;
  static const _outer = 103.5;
  static const _inner = 82.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 208);
    const centre = Offset(104, 104);
    const width = _outer - _inner;
    const radius = (_outer + _inner) / 2;
    // The round ends reach into the arc's own length.
    const cap = width / 2 / radius;
    const rad = math.pi / 180;
    const start = (_gapEnd - 90) * rad + cap;
    const sweep = (360 - (_gapEnd - _gapStart)) * rad - 2 * cap;
    final rect = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: DeskArt.driftRing,
          transform: GradientRotation(-math.pi / 2 + turn.value * 2 * math.pi),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_DriftPainter oldDelegate) => false;
}

/// The ring by itself, standing still, as on the first start.
class DriftRingArt extends StatelessWidget {
  const DriftRingArt({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: _DriftPainter(AlwaysStoppedAnimation(0)),
            ),
          ),
          Positioned(
            left: size * 0.752,
            top: size * 0.1205,
            child: Container(
              width: size * 0.1275,
              height: size * 0.1275,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppPalette.from(context).text,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
