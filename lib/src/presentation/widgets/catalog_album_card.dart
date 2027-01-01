import 'package:flutter/material.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/presentation/themes/app_colors.dart';
import 'package:jplayer/src/presentation/widgets/album_view.dart';
import 'package:jplayer/src/presentation/widgets/catalog_actions.dart';
import 'package:jplayer/src/presentation/widgets/catalog_source_badge.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:optional_features/catalog.dart';

class CatalogAlbumCard extends StatefulWidget {
  const CatalogAlbumCard({
    required this.album,
    this.onTap,
    this.subtitle,
    this.showSource = false,
    super.key,
  });

  final CatalogAlbum album;
  final VoidCallback? onTap;
  final String? subtitle;

  /// Marks the cover with where the listing came from.
  final bool showSource;

  @override
  State<CatalogAlbumCard> createState() => _CatalogAlbumCardState();
}

class _CatalogAlbumCardState extends State<CatalogAlbumCard> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    final subtitle =
        widget.subtitle ?? widget.album.releaseDate?.year.toString() ?? '';
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.04 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: CatalogContextMenuRegion(
          target: LidarrAlbumTarget(widget.album),
          onTap: widget.onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AlbumView.coverTextSpacing,
            children: [
              Flexible(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.showSource) _sourcedCover() else _cover(),
                      const Positioned(
                        left: 6,
                        right: 6,
                        bottom: 6,
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: CatalogNotInLibraryBadge(onCover: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.album.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.2,
                      color: AppColors.from(context).secondaryText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cover() {
    final cover = widget.album.coverUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: cover == null
          ? Image.asset(Images.album, fit: BoxFit.cover)
          : Image(
              image: ArtworkCache.imageProvider(cover, maxPixels: 500),
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, _) => frame == null
                  ? Image.asset(Images.album, fit: BoxFit.cover)
                  : child,
              errorBuilder: (context, error, stackTrace) =>
                  Image.asset(Images.album, fit: BoxFit.cover),
            ),
    );
  }

  Widget _sourcedCover() => Stack(
    fit: StackFit.expand,
    children: [
      _cover(),
      Positioned(
        top: 8,
        right: 8,
        child: CatalogSourceBadge(source: widget.album.source, size: 24),
      ),
    ],
  );
}
