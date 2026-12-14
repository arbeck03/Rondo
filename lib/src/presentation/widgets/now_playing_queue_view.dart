import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/presentation/widgets/rating_stars.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

const _dividerHeight = 40.0;

class NowPlayingQueueView extends ConsumerStatefulWidget {
  const NowPlayingQueueView({
    this.padding = EdgeInsets.zero,
    this.isActive = true,
    super.key,
  });

  final EdgeInsets padding;

  final bool isActive;

  @override
  ConsumerState<NowPlayingQueueView> createState() =>
      _NowPlayingQueueViewState();
}

class _NowPlayingQueueViewState extends ConsumerState<NowPlayingQueueView> {
  final _scrollController = ScrollController();
  var _itemExtent = 62.0;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _revealCurrentSongOnNextFrame();
  }

  @override
  void didUpdateWidget(NowPlayingQueueView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _revealCurrentSongOnNextFrame();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _itemExtent =
        DeviceType.fromScreenSize(
          MediaQuery.sizeOf(context),
        ).isMobile
        ? 60.0
        : 72.0;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _revealCurrentSongOnNextFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealCurrentSong());

  void _revealCurrentSong() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = ref.read(barQueueIndexProvider) ?? 0;
    final divider = infinitePlayStart(
      ref.read(barQueueProvider),
      ref.read(infinitePlayProvider),
    );
    final scroll = _scrollController.position;
    final centered =
        (position < 0 ? 0 : position) * _itemExtent +
        (divider != null && position >= divider ? _dividerHeight : 0) -
        (scroll.viewportDimension - _itemExtent) / 2;

    _scrollController.jumpTo(centered.clamp(0.0, scroll.maxScrollExtent));
  }

  Future<void> _toggleFavourite(LibraryItem song) async {
    final saved = await ref.read(barControlsProvider).toggleFavourite(song);
    if (!saved) _showOfflineNotice();
  }

  Future<void> _rate(LibraryItem song, int rating) async {
    final saved = await ref.read(barControlsProvider).rate(song, rating);
    if (saved) return;
    _showOfflineNotice();
    throw StateError('Rating not saved');
  }

  void _showOfflineNotice() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This action needs a connection')),
    );
  }

  List<Key> _itemKeys(List<LibraryItem> songs) {
    final seen = <String, int>{};
    return [
      for (final song in songs)
        ValueKey(
          '${song.id}#'
          '${seen.update(song.id, (count) => count + 1, ifAbsent: () => 0)}',
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final songs = ref.watch(barQueueProvider);
    final currentIndex = ref.watch(barQueueIndexProvider);
    final divider = infinitePlayStart(songs, ref.watch(infinitePlayProvider));

    final keys = _itemKeys(songs);

    return ReorderableListView.builder(
      scrollController: _scrollController,
      padding: widget.padding,
      itemExtentBuilder: (index, _) =>
          index == divider ? _itemExtent + _dividerHeight : _itemExtent,
      buildDefaultDragHandles: false,
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, dragged) {
          final lift = Curves.easeOut.transform(animation.value);
          return Transform.scale(
            scale: 1 + 0.04 * lift,
            child: dragged,
          );
        },
        child: child,
      ),
      onReorder: (from, to) {
        ref
            .read(playbackProvider.notifier)
            .moveInQueue(from, to > from ? to - 1 : to);
      },
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        final row = _QueueRow(
          key: index == divider ? null : keys[index],
          song: song,
          position: index,
          isPlaying: index == currentIndex,
          onTap: () => ref.read(barControlsProvider).skipTo(index),
          onLikePressed: () => _toggleFavourite(song),
          onRatingChanged: (rating) => _rate(song, rating),
          onRemove: () =>
              ref.read(playbackProvider.notifier).removeFromQueue(index),
        );
        if (index != divider) return row;
        return Column(
          key: keys[index],
          children: [
            const _InfinitePlayDivider(),
            SizedBox(height: _itemExtent, child: row),
          ],
        );
      },
    );
  }
}

/// "∞ Infinite playback" between the queue and the songs added for it.
class _InfinitePlayDivider extends StatelessWidget {
  const _InfinitePlayDivider();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final line = Expanded(child: Divider(height: 1, color: palette.divider));
    return SizedBox(
      height: _dividerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            line,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RondoIcon(
                    RondoIcons.infinity,
                    size: 16,
                    color: palette.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    S.of(context).infinitePlayback,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            line,
          ],
        ),
      ),
    );
  }
}

class _QueueRow extends ConsumerStatefulWidget {
  const _QueueRow({
    required this.song,
    required this.position,
    required this.isPlaying,
    required this.onTap,
    required this.onLikePressed,
    required this.onRatingChanged,
    required this.onRemove,
    super.key,
  });

  final LibraryItem song;
  final int position;
  final bool isPlaying;
  final VoidCallback onTap;
  final VoidCallback onLikePressed;
  final RatingChanged onRatingChanged;
  final Future<void> Function() onRemove;

  @override
  ConsumerState<_QueueRow> createState() => _QueueRowState();
}

class _QueueRowState extends ConsumerState<_QueueRow> {
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final song = widget.song;
    final liked = song.userData.isFavorite;
    final row = Material(
      color: widget.isPlaying ? palette.surface : Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 4, 0),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: widget.position,
                child: Tooltip(
                  message: s.dragToReorder(song.name),
                  child: SizedBox.square(
                    dimension: 36,
                    child: Center(
                      child: RondoIcon(
                        RondoIcons.dragHandle,
                        size: 20,
                        color: palette.muted,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              CoverArt(
                size: 44,
                image: ref.read(imageServiceProvider).itemImage(song),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        color: widget.isPlaying ? palette.accent : palette.text,
                      ),
                    ),
                    Row(
                      spacing: 6,
                      children: [
                        Flexible(
                          child: Text(
                            song.artistLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                              color: palette.muted,
                            ),
                          ),
                        ),
                        if (song.octoExternal)
                          const NotInLibraryBadge(fontSize: 9),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (!song.octoExternal)
                IconButton(
                  onPressed: widget.onLikePressed,
                  tooltip: liked ? s.removeFavourite : s.addFavourite,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  icon: RondoIcon(
                    liked ? RondoIcons.heartFilled : RondoIcons.heart,
                    size: 20,
                    color: liked ? palette.favourite : palette.muted,
                  ),
                ),
              _optionsButton(),
            ],
          ),
        ),
      ),
    );

    return GestureDetector(
      onSecondaryTapUp: (details) => showContextMenu(
        context,
        position: details.globalPosition,
        actions: _menuActions(context),
      ),
      child: ReorderableDelayedDragStartListener(
        index: widget.position,
        child: row,
      ),
    );
  }

  List<ContextMenuAction> _menuActions(BuildContext context) => [
    ...contextMenuActions(
      context,
      ref,
      widget.song,
      scope: ContextMenuScope.queue,
      onLike: (_) async => widget.onLikePressed(),
    ),
    ContextMenuAction(
      entry: ContextMenuEntry.removeFromQueue,
      icon: const Icon(Icons.remove_circle_outline),
      label: Text(S.of(context).removeFromQueue),
      run: widget.onRemove,
    ),
  ];

  Widget _optionsButton() => ContextMenuButton(
    actionsBuilder: _menuActions,
    header: ContextMenuHeader(
      title: widget.song.name,
      subtitle: widget.song.artistLabel,
      image: ref.read(imageServiceProvider).itemImage(widget.song),
    ),
  );
}
