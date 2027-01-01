import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/rows.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Quantised decode size so thumbnails of similar dimensions share one decoded
/// bitmap in [ImageCache] instead of decoding full-resolution covers per tile.
int? coverCacheDimension(double logicalSize, double devicePixelRatio) {
  final px = (logicalSize * devicePixelRatio).ceil();
  if (px <= 0) return null;
  if (px <= 160) return 160;
  if (px <= 256) return 256;
  if (px <= 384) return 384;
  return null;
}

/// Wraps non-asset cover providers in [ResizeImage] when [logicalSize] is
/// smaller than typical server/external artwork dimensions.
ImageProvider sizedCoverProvider(
  ImageProvider provider, {
  required double logicalSize,
  required double devicePixelRatio,
}) {
  if (provider is AssetImage || provider is ResizeImage) return provider;
  final dim = coverCacheDimension(logicalSize, devicePixelRatio);
  if (dim == null) return provider;
  return ResizeImage(
    provider,
    width: dim,
    height: dim,
    policy: ResizeImagePolicy.fit,
  );
}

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
    final resolved = source == null
        ? null
        : sizedCoverProvider(
            source,
            logicalSize: size,
            devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: SizedBox.square(
        dimension: size,
        child: resolved == null
            ? placeholder
            : Image(
                image: resolved,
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
