import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/circle_play_button.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/horizontal_scroll_region.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class ReleaseCardStrip extends StatelessWidget {
  const ReleaseCardStrip({
    required this.title,
    required this.items,
    required this.device,
    required this.onItemTap,
    this.onPlayPressed,
    this.optionsBuilder,
    this.onRetry,
    this.horizontalPadding = 0,
    super.key,
  });

  /// Card width on a phone (`HomeV1`): the next card peeks in.
  static const mobileCardWidth = 252.0;
  static const columnWidth = 340.0;

  final String title;
  final AsyncValue<List<LibraryItem>> items;
  final DeviceType device;
  final void Function(LibraryItem) onItemTap;
  final Future<void> Function(LibraryItem)? onPlayPressed;
  final List<ContextMenuAction> Function(BuildContext, LibraryItem)?
  optionsBuilder;
  final VoidCallback? onRetry;
  final double horizontalPadding;

  /// One row on a phone, two on wider screens.
  int get _rows => device.isMobile ? 1 : 2;

  double get _spacing => 14;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = items.when(
      data: (list) => list.isEmpty
          ? null
          : _strip(context, list.length, (i) => _card(list[i])),
      error: (error, stackTrace) => _message(theme, showRetry: true),
      loading: () =>
          _strip(context, (device.isMobile ? 3 : 6) * _rows, (_) => _shimmer()),
    );

    if (content == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title, horizontalPadding: horizontalPadding),
        content,
      ],
    );
  }

  Widget _card(LibraryItem item) => ReleaseCard(
    item: item,
    onTap: onItemTap,
    onPlayPressed: onPlayPressed,
    optionsBuilder: optionsBuilder,
  );

  Widget _shimmer() => const Align(
    alignment: Alignment.centerLeft,
    child: ShimmerBox(
      width: ReleaseCard.coverSize,
      height: ReleaseCard.coverSize,
      radius: ReleaseCard.radius,
    ),
  );

  Widget _strip(
    BuildContext context,
    int count,
    Widget Function(int) builder,
  ) {
    final rows = _rows;
    final height = ReleaseCard.heightFor(MediaQuery.textScalerOf(context));
    final pages = (count / rows).ceil();
    Widget page(int page) => Column(
      spacing: _spacing,
      children: [
        for (
          var index = page * rows;
          index < (page + 1) * rows && index < count;
          index++
        )
          SizedBox(height: height, child: builder(index)),
      ],
    );
    Widget spaced(Widget child) => Padding(
      padding: EdgeInsets.only(right: _spacing),
      child: child,
    );

    return SizedBox(
      height: height * rows + _spacing * (rows - 1),
      child: device.isMobile
          ? ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: max(0, horizontalPadding - _spacing),
              ),
              itemCount: pages,
              itemBuilder: (context, index) => spaced(
                SizedBox(width: mobileCardWidth, child: page(index)),
              ),
            )
          : HorizontalScrollRegion(
              controlsInset: horizontalPadding / 2,
              builder: (context, controller) => ListView.builder(
                controller: controller,
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                scrollCacheExtent: const ScrollCacheExtent.pixels(columnWidth),
                padding: EdgeInsets.only(
                  left: horizontalPadding,
                  right: max(0, horizontalPadding - _spacing),
                ),
                itemCount: pages,
                itemBuilder: (context, index) =>
                    spaced(SizedBox(width: columnWidth, child: page(index))),
              ),
            ),
    );
  }

  Widget _message(ThemeData theme, {bool showRetry = false}) => Padding(
    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
    child: Row(
      children: [
        Flexible(
          child: Text(
            'Could not load this section.',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ),
        if (showRetry && onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}

class ReleaseCard extends ConsumerStatefulWidget {
  const ReleaseCard({
    required this.item,
    this.onTap,
    this.onPlayPressed,
    this.optionsBuilder,
    super.key,
  });

  final LibraryItem item;
  final void Function(LibraryItem)? onTap;
  final Future<void> Function(LibraryItem)? onPlayPressed;
  final List<ContextMenuAction> Function(BuildContext, LibraryItem)?
  optionsBuilder;

  static const coverSize = 84.0;
  static const radius = 12.0;

  static final TextStyle _title = RondoText.rowTitle.copyWith(height: 1.3);
  static final TextStyle _caption = RondoText.caption.copyWith(height: 1.45);
  static const _gap = 2.0;

  /// The cover, or more when larger text needs it: two lines of the name,
  /// the artist and the date.
  static double heightFor(TextScaler text) {
    // A line of text is laid out in whole pixels.
    double line(TextStyle style) =>
        text.scale(style.fontSize! * style.height!).ceilToDouble();
    return max(coverSize, 2 * line(_title) + _gap + 2 * line(_caption));
  }

  @override
  ConsumerState<ReleaseCard> createState() => _ReleaseCardState();
}

class _ReleaseCardState extends ConsumerState<ReleaseCard> {
  var _isHovered = false;
  var _isPlayLoading = false;

  LibraryItem get _item => widget.item;

  bool get _isSourcePlaying => switch (ref.watch(queueSourceStatus(_item.id))) {
    PlaybackStatus.playing || PlaybackStatus.buffering => true,
    _ => false,
  };

  List<ContextMenuAction>? _actions(BuildContext context) =>
      widget.optionsBuilder?.call(context, _item);

  Future<void> _onPlayPressed() async {
    final onPlayPressed = widget.onPlayPressed;
    if (onPlayPressed == null || _isPlayLoading) return;
    final toggled = toggleQueueSource(ref, _item.id);
    if (toggled != null) return toggled;
    setState(() => _isPlayLoading = true);
    try {
      await onPlayPressed(_item);
    } finally {
      if (mounted) setState(() => _isPlayLoading = false);
    }
  }

  /// Only a whole date: a year alone says nothing new here. A date to come
  /// isn't one it was released on.
  String? get _released {
    final date = _item.originalReleaseDate;
    final now = ref.watch(clockProvider)();
    if (date == null || date.isAfter(now)) return null;
    final format = date.year == now.year ? 'd MMMM' : 'd MMMM y';
    return S.of(context).releasedOn(DateFormat(format, 'en_US').format(date));
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final hasMenu = widget.optionsBuilder != null;
    final caption = ReleaseCard._caption.copyWith(color: p.muted);
    final artist = _item.albumArtist ?? '';
    final released = _released;

    final card = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap == null ? null : () => widget.onTap!(_item),
      onLongPress: hasMenu
          ? () => showLongPressContextMenuSheet(
              context,
              actions: _actions(context)!,
            )
          : null,
      onSecondaryTapUp: hasMenu
          ? (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: _actions(context)!,
            )
          : null,
      child: Row(
        children: [
          _cover(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ReleaseCard._title.copyWith(
                    color: _isSourcePlaying ? p.accent : p.text,
                  ),
                ),
                const SizedBox(height: ReleaseCard._gap),
                if (artist.isNotEmpty)
                  Text(
                    artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: caption,
                  ),
                if (released != null)
                  Text(
                    released,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: caption,
                  ),
              ],
            ),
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
        scale: _isHovered ? 1.02 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: card,
      ),
    );
  }

  Widget? _playButton(double size) {
    if (widget.onPlayPressed == null) return null;
    final isPlayVisible = _isHovered || _isPlayLoading || _isSourcePlaying;
    return IgnorePointer(
      ignoring: !isPlayVisible,
      child: AnimatedOpacity(
        opacity: isPlayVisible ? 1 : 0,
        duration: const Duration(milliseconds: 150),
        child: CirclePlayButton(
          size: size * 0.42,
          isLoading: _isPlayLoading,
          isPlaying: _isSourcePlaying,
          onPressed: _onPlayPressed,
        ),
      ),
    );
  }

  Widget _cover() {
    final play = _playButton(ReleaseCard.coverSize);
    return SizedBox.square(
      dimension: ReleaseCard.coverSize,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(ReleaseCard.radius),
            child: Image(
              image: ref.watch(imageServiceProvider).itemImage(_item),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Image.asset(Images.album, fit: BoxFit.cover),
            ),
          ),
          if (play != null) Center(child: play),
        ],
      ),
    );
  }
}
