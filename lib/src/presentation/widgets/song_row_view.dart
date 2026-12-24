import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class SongRowViewKeys {
  const SongRowViewKeys({
    required this.downloadedIcon,
    required this.downloadProgressIndicator,
  });

  final Key downloadedIcon;
  final Key downloadProgressIndicator;
}

class SongRowView extends ConsumerWidget {
  const SongRowView({
    required this.song,
    this.isPlaying = false,
    this.onTap,
    this.onLikePressed,
    this.onRatingChanged,
    this.optionsBuilder,
    this.position,
    this.showCover,
    this.showAlbum = false,
    this.secondaryTextColor,
    this.playingColor,
    this.trailing,
    this.edgePadding,
    this.testKeys,
    this.subtitleOverride,
    this.showMore = true,
    this.compact = false,
    super.key,
  });

  /// Says something else under the title than the artist.
  final String? subtitleOverride;

  /// False: no ⋯ button; the menu opens by holding the row.
  final bool showMore;

  /// The rows of `ArtistSongs`: [compactHeight] high, the number in a column
  /// of 20 px, and the download mark on the right instead of before the
  /// artists.
  final bool compact;

  final LibraryItem song;
  final bool isPlaying;
  final Color? playingColor;
  final void Function(LibraryItem)? onTap;
  final void Function(LibraryItem)? onLikePressed;
  final FutureOr<void> Function(LibraryItem, int)? onRatingChanged;
  final List<ContextMenuAction> Function(BuildContext)? optionsBuilder;

  final int? position;

  final bool? showCover;

  final bool showAlbum;

  final Color? secondaryTextColor;

  final Widget? trailing;

  final double? edgePadding;

  final SongRowViewKeys? testKeys;

  static const double height = 62;

  /// A row with a number and only the title: an artist's most played.
  static const double numberedHeight = 54;

  static const double compactHeight = 52;

  /// "4:08", "1:02:10".
  String get formattedDuration {
    final length = song.duration.isNegative ? Duration.zero : song.duration;
    final seconds = '${length.inSeconds.remainder(60)}'.padLeft(2, '0');
    final minutes = length.inMinutes.remainder(60);
    if (length.inHours == 0) return '$minutes:$seconds';
    return '${length.inHours}:${'$minutes'.padLeft(2, '0')}:$seconds';
  }

  String get subtitleLabel {
    if (!showAlbum) return song.artistLabel;
    final album = song.albumName?.trim() ?? '';
    final year = song.productionYear;
    return [
      song.artistLabel,
      if (album.isNotEmpty) album,
      if (year != null && year > 0) year.toString(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  ImageProvider _coverImage(WidgetRef ref) =>
      ref.read(imageServiceProvider).itemImage(song);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final numbered = position != null;
    final cover = showCover ?? !numbered;
    final horizontal = edgePadding ?? 0;
    final secondary = secondaryTextColor ?? p.muted;
    final titleColor = isPlaying ? playingColor ?? p.accent : p.text;
    final isCached = ref.watch(
      forwardCacheProvider.select((ids) => ids.contains(song.id)),
    );
    final showRating =
        ref.watch(ratingsEnabledProvider) && song.userData.rating > 0;
    final subtitle = subtitleOverride ?? subtitleLabel;
    final badges = [
      if (isCached) _CachedBadge(size: 13, color: secondary),
      _SongDownloadState(song: song, testKeys: testKeys),
    ];

    void openMenu() {
      final image = _coverImage(ref);
      unawaited(
        showLongPressContextMenuSheet(
          context,
          actions: optionsBuilder!(context),
          header: ContextMenuHeader(
            title: song.name,
            subtitle: song.artistLabel,
            image: image,
          ),
        ),
      );
    }

    final titleText = Text(
      song.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (cover || compact ? RondoText.rowTitle : RondoText.menuRow)
          .copyWith(color: titleColor),
    );
    // The ⋯ button is 48 px high, which leaves this much of a compact row.
    final vertical = compact ? 2.0 : 4.0;
    final badgesInSubtitle = subtitle.isNotEmpty && !compact;

    return GestureDetector(
      onLongPress: optionsBuilder != null ? openMenu : null,
      onSecondaryTapUp: optionsBuilder != null
          ? (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: optionsBuilder!(context),
            )
          : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: compact
              ? compactHeight
              : cover
              ? height
              : numberedHeight,
        ),
        child: SimpleListTile(
          onTap: onTap != null ? () => onTap!(song) : null,
          hoverColor: p.text.withValues(alpha: 0.06),
          padding: EdgeInsets.fromLTRB(
            horizontal,
            vertical,
            optionsBuilder != null && showMore
                ? (horizontal - 12).clamp(0, double.infinity)
                : horizontal,
            vertical,
          ),
          leading: !numbered && !cover
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (numbered)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: compact ? 20 : 22,
                        ),
                        child: isPlaying
                            ? RondoIcon(
                                RondoIcons.chart,
                                size: 20,
                                color: titleColor,
                                semanticLabel: S.maybeOf(context)?.playingNow,
                              )
                            : Text(
                                '$position',
                                maxLines: 1,
                                style: RondoText.body.copyWith(
                                  fontSize: 15,
                                  color: secondary,
                                ),
                              ),
                      ),
                    if (numbered && cover) const SizedBox(width: 10),
                    if (cover)
                      CoverArt(size: 46, radius: 8, image: _coverImage(ref)),
                  ],
                ),
          leadingToTitle: compact ? 12 : 14,
          title: Row(
            children: [
              Flexible(child: titleText),
              if (showRating) ...[
                const SizedBox(width: 8),
                RatingStars(
                  rating: song.userData.rating,
                  size: 12,
                  emptyColor: p.track,
                ),
              ],
            ],
          ),
          subtitle: subtitle.isEmpty
              ? null
              : Row(
                  children: [
                    if (badgesInSubtitle) ...badges,
                    Flexible(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.caption.copyWith(color: secondary),
                      ),
                    ),
                  ],
                ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!badgesInSubtitle) ...badges,
              if ((numbered && !cover) ||
                  (cover && !showMore && trailing == null)) ...[
                if (song.userData.isFavorite)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, right: 4),
                    child: RondoIcon(
                      RondoIcons.heartFilled,
                      size: 16,
                      color: p.favourite,
                      semanticLabel: S.maybeOf(context)?.favourite,
                    ),
                  ),
                const SizedBox(width: 8),
                Text(
                  formattedDuration,
                  style: RondoText.label.copyWith(
                    fontWeight: FontWeight.w400,
                    color: secondary,
                  ),
                ),
              ],
              ?trailing,
              if (optionsBuilder != null && showMore)
                ContextMenuButton(
                  actionsBuilder: optionsBuilder!,
                  header: ContextMenuHeader(
                    title: song.name,
                    subtitle: song.artistLabel,
                    image: _coverImage(ref),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The arrow of a saved song, or the ring of one being saved.
class _SongDownloadState extends ConsumerWidget {
  const _SongDownloadState({required this.song, required this.testKeys});

  final LibraryItem song;
  final SongRowViewKeys? testKeys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved =
        ref.watch(isSongDownloadedProvider(song.id)).valueOrNull ?? false;
    final task = ref.watch(songDownloadTaskProvider(song.id));
    Widget mark() => Padding(
      padding: const EdgeInsets.only(right: 5),
      child: DownloadedIcon(key: testKeys?.downloadedIcon, size: 14),
    );
    if (task == null) return saved ? mark() : const SizedBox.shrink();
    return ValueListenableBuilder<DownloadStatus>(
      valueListenable: task.status,
      builder: (context, status, _) {
        if (saved || status == DownloadStatus.completed) return mark();
        if (!task.isDownloadingNow) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(right: 5),
          child: ValueListenableBuilder<double?>(
            valueListenable: task.progress,
            builder: (context, progress, _) => SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(
                key: testKeys?.downloadProgressIndicator,
                value: progress,
                backgroundColor: AppPalette.from(context).ringTrack,
                strokeWidth: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CachedBadge extends StatefulWidget {
  const _CachedBadge({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  State<_CachedBadge> createState() => _CachedBadgeState();
}

class _CachedBadgeState extends State<_CachedBadge> {
  var _isHovered = false;

  void _setHovered(bool value) {
    if (_isHovered == value) return;
    setState(() => _isHovered = value);
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Cached track',
    child: MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: AnimatedOpacity(
        opacity: _isHovered ? 1 : 0.65,
        duration: const Duration(milliseconds: 120),
        child: Padding(
          padding: const EdgeInsets.only(right: 5),
          child: Icon(
            Icons.cloud_done_outlined,
            size: widget.size,
            color: widget.color,
          ),
        ),
      ),
    ),
  );
}
