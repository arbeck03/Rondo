import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/app_palette.dart';

/// The "saved on this phone" mark.
///
/// In a list row it is a bare, small arrow in the palette's `downloaded`
/// colour, so it sits quietly beside the duration. On artwork
/// ([onArtwork]) the arrow gets a small dark disc behind it so it reads on
/// any cover.
class DownloadedIcon extends StatelessWidget {
  const DownloadedIcon({this.size = 14, this.onArtwork = false, super.key});

  /// The size of the arrow (inline) or of the disc (on artwork).
  final double size;
  final bool onArtwork;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final glyph = RondoIcon(
      RondoIcons.download,
      size: onArtwork ? size * 0.62 : size,
      color: palette.downloaded,
      semanticLabel: 'Downloaded',
    );
    if (!onArtwork) return glyph;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.background.withValues(alpha: 0.78),
        shape: BoxShape.circle,
      ),
      child: glyph,
    );
  }
}
