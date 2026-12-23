import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class NowPlayingQueueView extends ConsumerStatefulWidget {
  const NowPlayingQueueView({
    this.padding = EdgeInsets.zero,
    this.isActive = true,
    super.key,
  });

  /// Around the list; the rows themselves have no side padding.
  final EdgeInsets padding;

  final bool isActive;

  @override
  ConsumerState<NowPlayingQueueView> createState() =>
      _NowPlayingQueueViewState();
}

class _NowPlayingQueueViewState extends ConsumerState<NowPlayingQueueView> {
  final _scrollController = ScrollController();

  // Fixed heights, so the current song can be brought to the top without
  // building the rows before it. They grow with the text size.
  var _rowExtent = 62.0;
  var _currentExtent = 76.0;
  var _nextUpExtent = 54.0;
  var _switchExtent = 78.0;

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
    final scaler = MediaQuery.textScalerOf(context);
    double lines(double first, double second) =>
        (scaler.scale(first) + scaler.scale(second)) * 1.4;
    _rowExtent = math.max(62, lines(16, 13) + 12);
    _currentExtent = math.max(76, lines(18, 14) + 16);
    _nextUpExtent = math.max(54, scaler.scale(20) * 1.3 + 20);
    // Its two texts wrap when they are large.
    final wraps = scaler.scale(16) > 20;
    _switchExtent = math.max(
      78,
      lines(16, 13) * (wraps ? 2 : 1) + 34,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _revealCurrentSongOnNextFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealCurrentSong());

  double _extentOf(int index, int current, int? added) =>
      (index == current ? _currentExtent + _nextUpExtent : _rowExtent) +
      (index == added ? _switchExtent : 0);

  /// Puts the song playing now at the top, with what comes next under it;
  /// the songs before it are a scroll away.
  void _revealCurrentSong() {
    if (!mounted || !_scrollController.hasClients) return;
    final songs = ref.read(barQueueProvider);
    final current = ref.read(barQueueIndexProvider) ?? 0;
    final added = infinitePlayStart(songs, ref.read(infinitePlayProvider));
    // A little further, past the space under the cover before it.
    var offset = current > 0 ? 4.0 : 0.0;
    for (var i = 0; i < current && i < songs.length; i++) {
      offset += _extentOf(i, current, added);
    }
    final scroll = _scrollController.position;
    _scrollController.jumpTo(offset.clamp(0.0, scroll.maxScrollExtent));
  }

  Future<void> _toggleFavourite(LibraryItem song) async {
    final saved = await ref.read(barControlsProvider).toggleFavourite(song);
    if (!saved) _showOfflineNotice();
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
    final current = ref.watch(barQueueIndexProvider) ?? -1;
    final added = infinitePlayStart(songs, ref.watch(infinitePlayProvider));
    final keys = _itemKeys(songs);
    // Rondo only adds songs to a queue that plays from this phone.
    final showsSwitch = !ref.watch(playingElsewhereProvider);
    final infinite = showsSwitch
        ? SizedBox(height: _switchExtent, child: const _InfiniteSwitch())
        : null;

    return ReorderableListView.builder(
      scrollController: _scrollController,
      padding: widget.padding,
      itemExtentBuilder: (index, _) => index < songs.length
          ? _extentOf(index, current, showsSwitch ? added : null)
          : null,
      buildDefaultDragHandles: false,
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, dragged) => Transform.scale(
          scale: 1 + 0.04 * Curves.easeOut.transform(animation.value),
          child: dragged,
        ),
        child: child,
      ),
      onReorder: (from, to) => ref
          .read(playbackProvider.notifier)
          .moveInQueue(from, to > from ? to - 1 : to),
      itemCount: songs.length,
      footer: added == null ? infinite : null,
      itemBuilder: (context, index) {
        final song = songs[index];
        final isCurrent = index == current;
        final row = SizedBox(
          height: isCurrent ? _currentExtent : _rowExtent,
          child: _QueueRow(
            song: song,
            position: index,
            isCurrent: isCurrent,
            wasPlayed: index < current,
            onTap: () => ref.read(barControlsProvider).skipTo(index),
            onLikePressed: () => _toggleFavourite(song),
            onRemove: () =>
                ref.read(playbackProvider.notifier).removeFromQueue(index),
          ),
        );
        return Column(
          key: keys[index],
          children: [
            if (index == added && infinite != null) infinite,
            row,
            if (isCurrent)
              SizedBox(
                height: _nextUpExtent,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: index == songs.length - 1
                        ? null
                        : Semantics(
                            header: true,
                            child: Text(
                              S.of(context).nextUp,
                              style: RondoText.sectionTitle.copyWith(
                                color: AppPalette.from(context).text,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// "Infinite playback" between what was queued and what Rondo adds.
class _InfiniteSwitch extends ConsumerWidget {
  const _InfiniteSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    margin: const EdgeInsets.only(top: 10, bottom: 4),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: AppPalette.from(context).divider)),
    ),
    child: Material(
      type: MaterialType.transparency,
      child: SettingsSwitch(
        title: S.of(context).infinitePlayback,
        subtitle: S.of(context).infinitePlaybackHint,
        horizontalPadding: 0,
        value: ref.watch(settingProvider(AppSetting.infinitePlayback)),
        onChanged: (value) => ref
            .read(appSettingsProvider.notifier)
            .setValue(AppSetting.infinitePlayback, '$value'),
      ),
    ),
  );
}

class _QueueRow extends ConsumerWidget {
  const _QueueRow({
    required this.song,
    required this.position,
    required this.isCurrent,
    required this.wasPlayed,
    required this.onTap,
    required this.onLikePressed,
    required this.onRemove,
  });

  final LibraryItem song;
  final int position;
  final bool isCurrent;
  final bool wasPlayed;
  final VoidCallback onTap;
  final VoidCallback onLikePressed;
  final Future<void> Function() onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final liked = song.userData.isFavorite;
    final cover = isCurrent ? 56.0 : 46.0;
    final title = Text(
      song.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (isCurrent ? RondoText.itemTitle : RondoText.rowTitle).copyWith(
        height: 1.35,
        color: wasPlayed ? palette.muted : palette.text,
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onSecondaryTapUp: (details) => showContextMenu(
                context,
                position: details.globalPosition,
                actions: _menuActions(context, ref),
              ),
              child: Semantics(
                button: true,
                selected: isCurrent,
                child: InkWell(
                  onTap: onTap,
                  // The handle moves a song; holding it opens its menu.
                  onLongPress: () => unawaited(
                    showLongPressContextMenuSheet(
                      context,
                      actions: _menuActions(context, ref),
                      header: ContextMenuHeader(
                        title: song.name,
                        subtitle: song.artistLabel,
                        image: ref.read(imageServiceProvider).itemImage(song),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      CoverArt(
                        size: cover,
                        radius: isCurrent ? 12 : 8,
                        image: ref.read(imageServiceProvider).itemImage(song),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            title,
                            Row(
                              spacing: 6,
                              children: [
                                Flexible(
                                  child: Text(
                                    song.artistLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: RondoText.caption.copyWith(
                                      fontSize: isCurrent ? 14 : 13,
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
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (isCurrent)
            RondoIconButton(
              icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
              label: liked ? s.removeFavourite : s.addFavourite,
              size: 27,
              color: liked ? palette.favourite : palette.muted,
              onPressed: onLikePressed,
            )
          else
            ReorderableDragStartListener(
              index: position,
              child: Tooltip(
                message: s.dragToReorder(song.name),
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: RondoIcon(
                      RondoIcons.dragHandle,
                      size: 24,
                      color: palette.placeholder,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<ContextMenuAction> _menuActions(BuildContext context, WidgetRef ref) => [
    ...contextMenuActions(
      context,
      ref,
      song,
      scope: ContextMenuScope.queue,
      onLike: (_) async => onLikePressed(),
    ),
    ContextMenuAction(
      entry: ContextMenuEntry.removeFromQueue,
      icon: const Icon(Icons.remove_circle_outline),
      label: Text(S.of(context).removeFromQueue),
      run: onRemove,
    ),
  ];
}
