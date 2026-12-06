import 'package:flutter/material.dart';

class BlurredCoverArt extends StatelessWidget {
  const BlurredCoverArt({
    required this.image,
    required this.width,
    required this.height,
    this.overlay,
    this.background,
    this.blurStart = 0.35,
    this.sigma = 40,
    super.key,
  });

  final ImageProvider image;
  final double width;
  final double height;
  final Widget? overlay;
  final Color? background;
  final double blurStart;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    final background =
        this.background ?? Theme.of(context).scaffoldBackgroundColor;
    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(image: image, fit: BoxFit.cover, gaplessPlayback: true),
              if (overlay != null) overlay!,
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      background.withValues(alpha: 0),
                      background.withValues(alpha: 0.6),
                      background,
                    ],
                    stops: [blurStart, (blurStart + 1) / 2, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
