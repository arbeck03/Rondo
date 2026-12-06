import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/rows.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Square artwork with 10 px corners. Shows a raised placeholder with
/// [placeholderIcon] when [image] is null or fails to load.
class CoverArt extends StatelessWidget {
  const CoverArt({
    required this.size,
    this.image,
    this.radius,
    this.placeholderIcon = Icons.album_outlined,
    super.key,
  });

  final double size;
  final ImageProvider? image;

  /// Corner radius; 6 px for row thumbnails (≤ 56 px), 10 px otherwise.
  final double? radius;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final r = radius ?? (size <= 56 ? 6 : 10);
    final placeholder = ColoredBox(
      color: p.raised,
      child: Center(
        child: Icon(placeholderIcon, size: size * 0.4, color: p.muted),
      ),
    );
    final source = image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: SizedBox.square(
        dimension: size,
        child: source == null
            ? placeholder
            : Image(
                image: source,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => placeholder,
                frameBuilder: (_, child, frame, sync) =>
                    sync || frame != null ? child : placeholder,
              ),
      ),
    );
  }
}

/// An album or playlist card: artwork with two lines under it (13/700 and
/// 12/500 muted). 140 px in home carousels, the column width in grids.
class CoverTile extends StatelessWidget {
  const CoverTile({
    required this.title,
    this.subtitle,
    this.image,
    this.size = 140,
    this.onTap,
    this.onLongPress,
    this.placeholderIcon = Icons.album_outlined,
    super.key,
  });

  final String title;
  final String? subtitle;
  final ImageProvider? image;
  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    child: InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CoverArt(
            size: size,
            image: image,
            placeholderIcon: placeholderIcon,
          ),
          const SizedBox(height: 8),
          TitleLines(
            title: title,
            subtitle: subtitle,
            titleStyle: RondoText.chip,
          ),
        ],
      ),
    ),
  );
}
