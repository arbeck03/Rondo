import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_toolbar.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// What the queue plays from ("Next from …"), apart so tests can set it.
final queueSourceProvider = Provider<LibraryItem?>(
  (ref) => ref.watch(playbackProvider.select((state) => state.album)),
);

/// The songs infinite playback added, apart so tests can set them.
final queueAddedProvider = Provider<Set<String>>(
  (ref) => ref.watch(infinitePlayProvider),
);

/// Sizes of the Queue tab, from the board.
abstract final class QueueMetrics {
  static const row = 52.0;
  static const header = 35.0;
  static const headerWithAction = 46.0;
  static const card = 71.0;
  static const footer = 61.0;
}

/// The Queue tab of the Now panel: what played, what plays now, what comes
/// next, and the songs infinite playback added.
class DeskQueueTab extends ConsumerStatefulWidget {
  const DeskQueueTab({super.key});

  @override
  ConsumerState<DeskQueueTab> createState() => _DeskQueueTabState();
}

class _DeskQueueTabState extends ConsumerState<DeskQueueTab> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealCurrent());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Opens on "Now playing", with what played above it.
  void _revealCurrent() {
    if (!mounted || !_scroll.hasClients) return;
    final current = ref.read(barQueueIndexProvider) ?? 0;
    if (current <= 0) return;
    final offset = QueueMetrics.header + current * QueueMetrics.row;
    _scroll.jumpTo(offset.clamp(0, _scroll.position.maxScrollExtent));
  }

  List<Key> _keys(List<LibraryItem> songs) {
    final seen = <String, int>{};
    return [
      for (final song in songs)
        ValueKey(
          '${song.id}#${seen.update(song.id, (n) => n + 1, ifAbsent: () => 0)}',
        ),
    ];
  }

  Future<void> _move(int from, int to) =>
      ref.read(playbackProvider.notifier).moveInQueue(from, to);

  Future<void> _clearUpcoming(LibraryItem playing) async {
    await ref
        .read(playbackProvider.notifier)
        .replaceUpcoming(const [], ref.read(queueSourceProvider) ?? playing);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final songs = ref.watch(barQueueProvider);
    final current = ref.watch(barQueueIndexProvider);
    final added = ref.watch(queueAddedProvider);
    final album = ref.watch(queueSourceProvider);
    final shuffle = ref.watch(barShuffleProvider);

    if (songs.isEmpty) {
      return DeskEmptyState(
        icon: DeskIcons.queue,
        title: s.queueEmpty,
        message: s.queueEmptyMessage,
      );
    }

    final playing = current ?? 0;
    final divider = infinitePlayStart(songs, added);
    final keys = _keys(songs);
    final upcomingEnd = divider ?? songs.length;
    final hasUpcoming = playing + 1 < upcomingEnd;
    final fromName = album?.name;

    Widget row(int index) {
      final song = songs[index];
      return _QueueRow(
        song: song,
        index: index,
        playing: index == playing,
        played: index < playing,
        added: divider != null && index >= divider,
        onPlay: () => unawaited(ref.read(barControlsProvider).skipTo(index)),
        extra: [
          if (index > 0)
            DeskMenuItem(
              label: s.moveUp,
              icon: DeskIcons.arrowUp,
              onSelected: () => unawaited(_move(index, index - 1)),
            ),
          if (index < songs.length - 1)
            DeskMenuItem(
              label: s.moveDown,
              icon: DeskIcons.arrowDown,
              onSelected: () => unawaited(_move(index, index + 1)),
            ),
          DeskMenuItem(
            label: s.removeFromQueue,
            icon: DeskIcons.close,
            onSelected: () => unawaited(
              ref.read(playbackProvider.notifier).removeFromQueue(index),
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        ReorderableListView.builder(
          scrollController: _scroll,
          padding: const EdgeInsets.fromLTRB(
            8,
            0,
            8,
            QueueMetrics.footer + 12,
          ),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, _, _) => Material(
            color: Colors.transparent,
            child: child,
          ),
          footer: divider == null
              ? const _InfiniteCard(key: ValueKey('infinite'))
              : null,
          itemCount: songs.length,
          onReorderItem: (from, to) => unawaited(_move(from, to)),
          itemBuilder: (context, index) => Column(
            key: keys[index],
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (index == 0 && playing > 0) _Header(s.queuePlayed),
              if (index == playing) _Header(s.queueNowPlaying),
              if (index == playing + 1 && hasUpcoming)
                _Header(
                  fromName == null || fromName.isEmpty
                      ? s.queueUpNext
                      : s.queueNextFrom(fromName),
                  action: _ClearButton(
                    onPressed: () => unawaited(_clearUpcoming(songs[playing])),
                  ),
                ),
              if (index == divider) const _InfiniteCard(),
              row(index),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: QueueMetrics.footer,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(DeskRadius.panel),
              ),
              border: Border(top: BorderSide(color: palette.divider)),
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: PillButton(
                    label: s.saveAsPlaylist,
                    icon: DeskIcons.save,
                    expand: true,
                    onPressed: () => unawaited(
                      showNewPlaylistDialog(
                        context,
                        ref,
                        songIds: [for (final song in songs) song.id],
                      ),
                    ),
                  ),
                ),
                DeskIconButton(
                  icon: DeskIcons.shuffle,
                  label: s.shuffleQueue,
                  iconSize: 18,
                  toggled: shuffle,
                  color: shuffle ? palette.onShuffle : palette.text,
                  background: shuffle ? palette.shuffle : palette.divider,
                  onPressed: () => unawaited(
                    ref.read(barControlsProvider).setShuffle(enabled: !shuffle),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.label, {this.action});

  final String label;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return SizedBox(
      height: action == null
          ? QueueMetrics.header
          : QueueMetrics.headerWithAction,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.overline.copyWith(color: palette.muted),
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return DeskPressable(
      label: s.clearUpcomingLabel,
      radius: 13,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: hovered ? palette.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: ExcludeSemantics(
          child: Text(
            s.clearUpcoming,
            style: DeskText.chip.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// The infinite playback switch, between the queue and the songs it added.
class _InfiniteCard extends ConsumerWidget {
  const _InfiniteCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final on = ref.watch(settingProvider(AppSetting.infinitePlayback));
    return Container(
      height: QueueMetrics.card - 12,
      margin: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(DeskRadius.menu),
      ),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.infinitePlayback,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.bodyStrong.copyWith(color: palette.text),
                  ),
                  Text(
                    s.infinitePlaybackHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
          ),
          DeskSwitch(
            value: on,
            label: s.infinitePlayback,
            onChanged: (value) => ref
                .read(appSettingsProvider.notifier)
                .setEnabled(AppSetting.infinitePlayback, value: value),
          ),
        ],
      ),
    );
  }
}

class _QueueRow extends ConsumerWidget {
  const _QueueRow({
    required this.song,
    required this.index,
    required this.playing,
    required this.played,
    required this.added,
    required this.onPlay,
    required this.extra,
  });

  final LibraryItem song;
  final int index;
  final bool playing;
  final bool played;
  final bool added;
  final VoidCallback onPlay;
  final List<DeskMenuEntry> extra;

  Future<void> _menu(BuildContext context, WidgetRef ref, Offset position) =>
      showItemMenu(
        context,
        ref,
        song,
        position: position,
        scope: ContextMenuScope.queue,
        onLike: (song) async {
          final saved = await ref
              .read(barControlsProvider)
              .toggleFavourite(song);
          if (!saved && context.mounted) {
            showDeskToast(context, S.of(context).needsConnection);
          }
        },
        extra: extra,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final images = ref.watch(imageServiceProvider);

    return Opacity(
      opacity: played ? 0.6 : (added ? 0.85 : 1),
      child: DeskPressable(
        label: '${song.name}, ${song.artistLabel}',
        selected: playing,
        onPressed: onPlay,
        onSecondaryTap: (position) => unawaited(_menu(context, ref, position)),
        builder: (context, hovered) => Container(
          height: QueueMetrics.row,
          padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
          decoration: BoxDecoration(
            color: playing || hovered ? palette.elevated : Colors.transparent,
            borderRadius: BorderRadius.circular(DeskRadius.button),
          ),
          child: Row(
            spacing: 10,
            children: [
              ReorderableDragStartListener(
                index: index,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Tooltip(
                    message: s.dragToReorder(song.name),
                    child: DeskIcon(
                      DeskIcons.grip,
                      size: 15,
                      color: palette.dim,
                    ),
                  ),
                ),
              ),
              DeskCover(
                size: 38,
                radius: DeskRadius.smallCover,
                image: images.itemImage(song),
              ),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.menu.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: playing ? palette.accent : palette.text,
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
                              style: DeskText.caption.copyWith(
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
              ),
              Builder(
                builder: (button) => DeskIconButton(
                  icon: DeskIcons.more,
                  label: s.optionsFor(song.name),
                  size: 28,
                  iconSize: 16,
                  onPressed: () {
                    final box = button.findRenderObject()! as RenderBox;
                    unawaited(
                      _menu(
                        context,
                        ref,
                        box.localToGlobal(box.size.bottomRight(Offset.zero)),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
