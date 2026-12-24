import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';

/// Play or pause on a cover: the plain symbol, without a circle behind it.
class CirclePlayButton extends StatefulWidget {
  const CirclePlayButton({
    required this.size,
    this.onPressed,
    this.isLoading = false,
    this.isPlaying = false,
    super.key,
  });

  final double size;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isPlaying;

  @override
  State<CirclePlayButton> createState() => _CirclePlayButtonState();
}

class _CirclePlayButtonState extends State<CirclePlayButton> {
  var _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final size = widget.size;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.15 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: SizedBox.square(
          dimension: size,
          child: IconButton(
            onPressed: widget.isLoading ? null : widget.onPressed,
            tooltip: widget.isPlaying
                ? S.of(context).pause
                : S.of(context).play,
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: widget.isLoading
                ? WaitingRing(size: size * 0.7, color: Colors.white)
                : Icon(
                    widget.isPlaying ? Icons.pause : Icons.play_arrow_outlined,
                    size: size * 0.9,
                    // On a cover, in its own colours.
                    color: Colors.white,
                    shadows: const [
                      Shadow(blurRadius: 10),
                      Shadow(blurRadius: 3),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
