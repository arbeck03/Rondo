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
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/shell/player_bar.dart';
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
  static const row = 56.0;

  /// The song that plays has a larger cover.
  static const playing = 64.0;
  static const header = 40.0;
  static const next = 56.0;
  static const footer = 52.0;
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

    return Column(
      children: [
        Expanded(
          child: ReorderableListView.builder(
            scrollController: _scroll,
            padding: const EdgeInsets.fromLTRB(
              10,
              0,
              10,
              12,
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
                if (index == playing + 1 && hasUpcoming)
                  _Header(
                    fromName == null || fromName.isEmpty
                        ? s.queueUpNext
                        : s.queueNextFrom(fromName),
                    detail: _left(s, songs.sublist(playing + 1, upcomingEnd)),
                    action: QuietButton(
                      label: s.clearUpcoming,
                      tooltip: s.clearUpcomingLabel,
                      onPressed: () =>
                          unawaited(_clearUpcoming(songs[playing])),
                    ),
                  ),
                if (index == divider) const _InfiniteCard(),
                row(index),
              ],
            ),
          ),
        ),
        Container(
          height: QueueMetrics.footer,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.divider)),
          ),
          child: Row(
            children: [
              QuietButton(
                label: s.saveAsPlaylist,
                icon: DeskIcons.save,
                onPressed: () => unawaited(
                  showNewPlaylistDialog(
                    context,
                    ref,
                    songIds: [for (final song in songs) song.id],
                  ),
                ),
              ),
              const Spacer(),
              DeskIconButton(
                icon: DeskIcons.shuffle,
                label: s.shuffleQueue,
                iconSize: 18,
                toggled: shuffle,
                color: shuffle ? palette.accent : palette.text,
                onPressed: () => unawaited(
                  ref.read(barControlsProvider).setShuffle(enabled: !shuffle),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// "10 songs, 42 min left".
  static String _left(S s, List<LibraryItem> songs) => s.songsAndTimeLeft(
    s.songCount(songs.length),
    ItemText.length(
      s,
      songs.fold(Duration.zero, (total, song) => total + song.duration),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.label, {this.detail, this.action});

  final String label;
  final String? detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return SizedBox(
      height: detail == null ? QueueMetrics.header : QueueMetrics.next,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.sectionTitle.copyWith(
                        fontSize: 17,
                        letterSpacing: 0,
                        color: palette.text,
                      ),
                    ),
                  ),
                  if (detail case final detail?)
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ?action,
          ],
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
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 4),
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.divider)),
      ),
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    s.infinitePlayback,
                    style: DeskText.body.copyWith(color: palette.text),
                  ),
                  Text(
                    s.infinitePlaybackHint,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
          ),
          DeskSwitch(
            value: ref.watch(settingProvider(AppSetting.infinitePlayback)),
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

class _QueueRow extends ConsumerStatefulWidget {
  const _QueueRow({
    required this.song,
    required this.index,
    required this.playing,
    required this.played,
    required this.onPlay,
    required this.extra,
  });

  final LibraryItem song;
  final int index;
  final bool playing;
  final bool played;
  final VoidCallback onPlay;
  final List<DeskMenuEntry> extra;

  @override
  ConsumerState<_QueueRow> createState() => _QueueRowState();
}

class _QueueRowState extends ConsumerState<_QueueRow> {
  /// The pointer is over the row, or the focus is on something in it.
  var _over = false;
  var _focused = false;

  LibraryItem get song => widget.song;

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
        extra: widget.extra,
      );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final images = ref.watch(imageServiceProvider);
    final active = _over || _focused;
    final size = widget.playing ? 52.0 : 44.0;
    final progress = widget.playing ? ref.watch(barProgressProvider) : null;
    final time = progress != null && progress.duration > Duration.zero
        ? '-${playerTime(progress.remaining)}'
        : formatDuration(song.duration);

    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: Opacity(
          opacity: widget.played ? 0.6 : 1,
          child: Stack(
            children: [
              DeskPressable(
                label: '${song.name}, ${song.artistLabel}',
                selected: widget.playing,
                onPressed: widget.onPlay,
                onSecondaryTap: (position) =>
                    unawaited(_menu(context, ref, position)),
                builder: (context, hovered) => Container(
                  height: widget.playing
                      ? QueueMetrics.playing
                      : QueueMetrics.row,
                  padding: EdgeInsets.fromLTRB(10, 0, active ? 80 : 60, 0),
                  decoration: BoxDecoration(
                    color: active ? palette.raised : null,
                    borderRadius: BorderRadius.circular(DeskRadius.button),
                  ),
                  child: Row(
                    spacing: 14,
                    children: [
                      DeskCover(
                        size: size,
                        radius: widget.playing ? 10 : 8,
                        image: images.itemImageOrNull(song, size: 156),
                      ),
                      Expanded(
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 1,
                            children: [
                              Text(
                                song.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DeskText.body.copyWith(
                                  color: widget.playing
                                      ? palette.accent
                                      : palette.text,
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
                    ],
                  ),
                ),
              ),
              if (!active)
                Positioned(
                  right: 10,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Center(
                      child: Text(
                        time,
                        style: DeskText.time.copyWith(
                          fontSize: 14,
                          color: palette.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              // In the place of the time while the row is in use: the grip
              // that moves it and its menu.
              Positioned(
                right: 6,
                top: 0,
                bottom: 0,
                child: Opacity(
                  opacity: active ? 1 : 0,
                  alwaysIncludeSemantics: true,
                  child: Row(
                    spacing: 6,
                    children: [
                      ReorderableDragStartListener(
                        index: widget.index,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Tooltip(
                            message: s.dragToReorder(song.name),
                            child: SizedBox(
                              width: 30,
                              height: 32,
                              child: Center(
                                child: DeskIcon(
                                  DeskIcons.drag,
                                  size: 18,
                                  color: palette.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Builder(
                        builder: (button) => DeskIconButton(
                          icon: DeskIcons.more,
                          label: s.optionsFor(song.name),
                          size: 32,
                          iconSize: 18,
                          onPressed: () {
                            final box = button.findRenderObject()! as RenderBox;
                            unawaited(
                              _menu(
                                context,
                                ref,
                                box.localToGlobal(
                                  box.size.bottomRight(Offset.zero),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
