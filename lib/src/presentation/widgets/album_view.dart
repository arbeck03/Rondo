import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/presentation/design/cover_tile.dart';
import 'package:jplayer/src/presentation/design/genre_art.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/circle_play_button.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/download_badge_icon.dart';
import 'package:jplayer/src/presentation/widgets/now_playing_glow.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class AlbumView extends ConsumerStatefulWidget {
  const AlbumView({
    required this.album,
    this.onTap,
    this.onPlayPressed,
    this.optionsBuilder,
    this.mainTextStyle,
    this.subTextStyle,
    this.showArtist = true,
    this.subtitle,
    this.trailing,
    this.alignTextStart = true,
    this.radius = 10,
    this.coverOverride,
    this.showDownloadBadge = true,
    this.markPlaying = false,
    super.key,
  });

  static const coverTextSpacing = 8.0;
  static const titleFontSize = 15.0;
  static const subtitleFontSize = 13.0;
  static const lineHeight = 1.35;

  final LibraryItem album;
  final bool showArtist;
  final void Function(LibraryItem)? onTap;
  final Future<void> Function(LibraryItem)? onPlayPressed;
  final List<ContextMenuAction> Function(BuildContext)? optionsBuilder;
  final TextStyle? mainTextStyle;
  final TextStyle? subTextStyle;

  final String? subtitle;

  final Widget? trailing;
  final bool alignTextStart;
  final double radius;

  final Widget? coverOverride;

  final bool showDownloadBadge;

  /// The name is in the accent colour while this plays.
  final bool markPlaying;

  @override
  ConsumerState<AlbumView> createState() => _AlbumViewState();
}

class _AlbumViewState extends ConsumerState<AlbumView> {
  var _isHovered = false;
  var _isPlayLoading = false;

  ImageProvider get _libraryImage =>
      ref.watch(imageServiceProvider).itemImage(widget.album);

  String get _subtitleText =>
      widget.subtitle ??
      (widget.showArtist ? (widget.album.albumArtist ?? '') : '');

  Future<void> _onPlayPressed() async {
    final onPlayPressed = widget.onPlayPressed;
    if (onPlayPressed == null || _isPlayLoading) return;
    final toggled = toggleQueueSource(ref, widget.album.id);
    if (toggled != null) return toggled;
    setState(() => _isPlayLoading = true);
    try {
      await onPlayPressed(widget.album);
    } finally {
      if (mounted) setState(() => _isPlayLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSourcePlaying = switch (ref.watch(
      queueSourceStatus(widget.album.id),
    )) {
      PlaybackStatus.playing || PlaybackStatus.buffering => true,
      _ => false,
    };
    final card = GestureDetector(
      onLongPress: (widget.optionsBuilder != null)
          ? () => showLongPressContextMenuSheet(
              context,
              actions: widget.optionsBuilder!(context),
            )
          : null,
      onTap: (widget.onTap != null)
          ? () => widget.onTap!.call(widget.album)
          : null,
      onSecondaryTapUp: widget.optionsBuilder != null
          ? (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: widget.optionsBuilder!(context),
            )
          : null,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: widget.alignTextStart
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        spacing: AlbumView.coverTextSpacing,
        children: [
          Flexible(
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NowPlayingGlow(
                    item: widget.album,
                    borderRadius: BorderRadius.circular(widget.radius),
                    child:
                        widget.coverOverride ??
                        ClipRRect(
                          borderRadius: BorderRadius.circular(widget.radius),
                          child: widget.album.kind == ItemKind.genre
                              ? GenreArt(name: widget.album.name)
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    final dim = constraints.maxWidth.isFinite
                                        ? constraints.maxWidth
                                        : 200.0;
                                    final image = sizedCoverProvider(
                                      _libraryImage,
                                      logicalSize: dim,
                                      devicePixelRatio:
                                          MediaQuery.devicePixelRatioOf(
                                            context,
                                          ),
                                    );
                                    return Image(
                                      image: image,
                                      fit: BoxFit.cover,
                                      gaplessPlayback: true,
                                      // While a cover loads (a missing one
                                      // waits on a Deezer lookup) the grey
                                      // disc shows, not the bare background.
                                      frameBuilder:
                                          (context, child, frame, _) =>
                                              frame == null
                                              ? Image.asset(
                                                  Images.album,
                                                  fit: BoxFit.cover,
                                                )
                                              : child,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Image.asset(
                                                Images.album,
                                                fit: BoxFit.cover,
                                              ),
                                    );
                                  },
                                ),
                        ),
                  ),
                  if (widget.showDownloadBadge)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: DownloadBadgeIcon(item: widget.album),
                    ),
                  if (widget.onPlayPressed != null)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: _playButton(32, isSourcePlaying),
                    ),
                ],
              ),
            ),
          ),
          if (widget.trailing != null)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: widget.alignTextStart
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [_titleText(isSourcePlaying), _subtitleWidget()],
                  ),
                ),
                widget.trailing!,
              ],
            )
          else
            Column(
              crossAxisAlignment: widget.alignTextStart
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [_titleText(isSourcePlaying), _subtitleWidget()],
            ),
        ],
      ),
    );

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.04 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: card,
      ),
    );
  }

  Widget _titleText(bool isSourcePlaying) => Text(
    widget.album.name,
    style: TextStyle(
      fontSize: AlbumView.titleFontSize,
      fontWeight: FontWeight.w600,
      height: AlbumView.lineHeight,
      color: widget.markPlaying && isSourcePlaying
          ? AppPalette.from(context).accent
          : AppPalette.from(context).text,
      overflow: TextOverflow.ellipsis,
    ).merge(widget.mainTextStyle),
    maxLines: 1,
  );

  Widget _subtitleWidget() => Text(
    _subtitleText,
    style: TextStyle(
      fontSize: AlbumView.subtitleFontSize,
      fontWeight: FontWeight.w400,
      height: AlbumView.lineHeight,
      color: AppPalette.from(context).muted,
      overflow: TextOverflow.ellipsis,
    ).merge(widget.subTextStyle),
    maxLines: 1,
  );

  Widget _playButton(double size, bool isSourcePlaying) {
    final isVisible = _isHovered || _isPlayLoading || isSourcePlaying;

    return IgnorePointer(
      ignoring: !isVisible,
      child: AnimatedOpacity(
        opacity: isVisible ? 1 : 0,
        duration: const Duration(milliseconds: 150),
        child: CirclePlayButton(
          size: size,
          isLoading: _isPlayLoading,
          isPlaying: isSourcePlaying,
          onPressed: _onPlayPressed,
        ),
      ),
    );
  }
}
