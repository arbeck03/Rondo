import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class ItemRowView extends ConsumerStatefulWidget {
  const ItemRowView({
    required this.item,
    this.onTap,
    this.onPlayPressed,
    this.optionsBuilder,
    this.edgePadding,
    this.subtitle,
    this.trailing,
    this.coverSize = 56,
    this.artwork,
    super.key,
  });

  final LibraryItem item;
  final void Function(LibraryItem)? onTap;
  final Future<void> Function(LibraryItem)? onPlayPressed;
  final List<ContextMenuAction> Function(BuildContext)? optionsBuilder;
  final double? edgePadding;

  /// Replaces the album's artist under the name.
  final String? subtitle;

  /// Replaces the ⋯ button; the menu then opens by holding the row.
  final Widget? trailing;
  final double coverSize;

  /// Drawn instead of the cover.
  final Widget? artwork;

  @override
  ConsumerState<ItemRowView> createState() => _ItemRowViewState();
}

class _ItemRowViewState extends ConsumerState<ItemRowView> {
  var _isPlayLoading = false;

  LibraryItem get item => widget.item;

  Future<void> _onPlayPressed() async {
    final onPlayPressed = widget.onPlayPressed;
    if (onPlayPressed == null || _isPlayLoading) return;
    final toggled = toggleQueueSource(ref, item.id);
    if (toggled != null) return toggled;
    setState(() => _isPlayLoading = true);
    try {
      await onPlayPressed(item);
    } finally {
      if (mounted) setState(() => _isPlayLoading = false);
    }
  }

  /// Genres have no server image; their menu shows the drawn cover.
  Widget? get _genreArtwork =>
      item.kind == ItemKind.genre ? GenreArt(name: item.name) : null;

  String? get _subtitle =>
      widget.subtitle ??
      (item.kind == ItemKind.album ? item.albumArtist : null);

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final size = widget.coverSize;
    final horizontal = widget.edgePadding ?? 0;
    final subtitle = _subtitle ?? '';
    final radius = item.kind == ItemKind.artist
        ? size / 2
        : size > 50
        ? 10.0
        : 8.0;
    final builder = widget.optionsBuilder;
    ContextMenuHeader header() => ContextMenuHeader(
      title: item.name,
      subtitle: _subtitle,
      image: ref.read(imageServiceProvider).itemImage(item),
      artwork: widget.artwork ?? _genreArtwork,
    );
    final playing = switch (ref.watch(queueSourceStatus(item.id))) {
      PlaybackStatus.playing || PlaybackStatus.buffering => true,
      _ => false,
    };

    return GestureDetector(
      onLongPress: builder != null
          ? () => showLongPressContextMenuSheet(
              context,
              actions: builder(context),
              header: header(),
            )
          : null,
      onSecondaryTapUp: builder != null
          ? (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: builder(context),
            )
          : null,
      child: SimpleListTile(
        onTap: widget.onTap != null ? () => widget.onTap!(item) : null,
        hoverColor: p.text.withValues(alpha: 0.06),
        padding: EdgeInsets.fromLTRB(
          horizontal,
          4,
          builder != null && widget.trailing == null
              ? (horizontal - 12).clamp(0, double.infinity)
              : horizontal,
          4,
        ),
        leading: Stack(
          children: [
            NowPlayingGlow(
              item: item,
              borderRadius: BorderRadius.circular(radius),
              blurRadius: 14,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: SizedBox.square(
                  dimension: size,
                  child:
                      widget.artwork ??
                      _genreArtwork ??
                      CoverArt(
                        size: size,
                        radius: radius,
                        image: ref.watch(imageServiceProvider).itemImage(item),
                      ),
                ),
              ),
            ),
            Positioned(
              top: 3,
              left: 3,
              child: DownloadBadgeIcon(item: item, size: 16),
            ),
          ],
        ),
        leadingToTitle: 14,
        title: Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: RondoText.rowTitle.copyWith(
            color: playing ? p.accent : p.text,
          ),
        ),
        subtitle: subtitle.isEmpty
            ? null
            : Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RondoText.caption.copyWith(color: p.muted),
              ),
        trailing:
            widget.trailing ??
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isPlayLoading)
                  SizedBox.square(
                    dimension: 48,
                    child: Center(child: WaitingRing(size: 20, color: p.text)),
                  )
                else if (widget.onPlayPressed != null)
                  PlayerIconButton(
                    icon: playing ? RondoIcons.pause : RondoIcons.play,
                    size: 20,
                    tooltip: playing
                        ? S.of(context).pause
                        : S.of(context).playNamed(item.name),
                    color: p.text,
                    onTap: () => unawaited(_onPlayPressed()),
                  ),
                if (builder != null)
                  ContextMenuButton(
                    actionsBuilder: builder,
                    header: header(),
                  ),
              ],
            ),
      ),
    );
  }
}
