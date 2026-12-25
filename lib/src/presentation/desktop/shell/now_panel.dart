import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/info_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/lyrics_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/queue_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/player_bar.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

enum NowTab { queue, lyrics, info }

/// The open tab of the Now panel; null while it is closed.
class NowPanelNotifier extends Notifier<NowTab?> {
  NowPanelNotifier({this.initial});

  /// The tab open at the start.
  final NowTab? initial;

  @override
  NowTab? build() => initial;

  void toggle(NowTab tab) => state = state == tab ? null : tab;

  void show(NowTab tab) => state = tab;

  void close() => state = null;
}

final nowPanelProvider = NotifierProvider<NowPanelNotifier, NowTab?>(
  NowPanelNotifier.new,
);

/// What the full-window player shows beside the cover, apart from the
/// window's panel: it opens on the queue.
final stagePanelProvider = NotifierProvider<NowPanelNotifier, NowTab?>(
  () => NowPanelNotifier(initial: NowTab.queue),
);

/// The Now panel's width with its margins, as the user dragged it; kept
/// between runs. Stage view keeps its own ([stagePanelWidthProvider]).
class NowPanelWidthNotifier extends Notifier<double> {
  NowPanelWidthNotifier({
    String key = 'desktop.nowPanelWidth',
    double standard = DeskMetrics.nowPanelWidth,
    double max = DeskMetrics.nowPanelMax,
  }) : _key = key,
       _standard = standard,
       _max = max;

  final String _key;
  final double _standard;
  final double _max;

  @override
  double build() {
    unawaited(_load());
    return _standard;
  }

  Future<void> _load() async {
    final saved = (await ref.read(sharedPreferencesProvider.future)).getDouble(
      _key,
    );
    if (saved != null) state = _clamp(saved);
  }

  double _clamp(double width) => width.clamp(DeskMetrics.nowPanelMin, _max);

  /// While dragging; [save] once the drag ends.
  void resize(double width) => state = _clamp(width);

  Future<void> save() async => (await ref.read(
    sharedPreferencesProvider.future,
  )).setDouble(_key, state);

  Future<void> reset() async {
    state = _standard;
    await save();
  }
}

final nowPanelWidthProvider = NotifierProvider<NowPanelWidthNotifier, double>(
  NowPanelWidthNotifier.new,
);

/// The widest Stage view's panel may be: the stage keeps the rest.
const stagePanelMax = 1100.0;

/// Stage view's panel width, apart from the window's: lyrics on the stage
/// are often wanted wide.
final stagePanelWidthProvider = NotifierProvider<NowPanelWidthNotifier, double>(
  () => NowPanelWidthNotifier(
    key: 'desktop.stagePanelWidth',
    standard: 624,
    max: stagePanelMax,
  ),
);

/// The widest the Now panel may be in a window [windowWidth] wide: a
/// docked panel leaves the content room, a floating one leaves the sidebar.
double nowPanelMaxFor(double windowWidth) {
  final docked = windowWidth >= DeskMetrics.panelOverlayBelow;
  final room =
      windowWidth -
      DeskMetrics.sidebarFor(windowWidth) -
      (docked ? DeskMetrics.contentMin : 120);
  return room.clamp(DeskMetrics.nowPanelMin, DeskMetrics.nowPanelMax);
}

class DeskNowPanel extends ConsumerWidget {
  const DeskNowPanel({
    required this.tab,
    required this.width,
    this.floating = false,
    super.key,
  });

  final NowTab tab;

  /// Over the content instead of beside it: outlined, with a shadow.
  final bool floating;

  /// With the margins, as [nowPanelWidthProvider] gives it.
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final panel = ref.read(nowPanelProvider.notifier);

    return Semantics(
      container: true,
      label: s.nowPanel,
      explicitChildNodes: true,
      child: Container(
        width: width - 2 * DeskMetrics.floatGap,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(DeskRadius.panel),
          border: floating ? Border.all(color: palette.divider) : null,
          boxShadow: floating ? DeskShadow.floating(palette) : null,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: NowTabs(tab: tab, onChanged: panel.show),
                  ),
                  DeskIconButton(
                    icon: DeskIcons.close,
                    label: s.closePanel,
                    iconSize: 18,
                    onPressed: panel.close,
                  ),
                ],
              ),
            ),
            Expanded(child: NowTabView(tab: tab)),
          ],
        ),
      ),
    );
  }
}

/// Queue, Lyrics, About: the parts of the side panel and of the full-window
/// player.
class NowTabs extends StatelessWidget {
  const NowTabs({
    required this.tab,
    required this.onChanged,
    this.height = 32,
    super.key,
  });

  final NowTab? tab;
  final ValueChanged<NowTab> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return DeskChips<NowTab?>(
      value: tab,
      height: height,
      onChanged: (value) => onChanged(value!),
      options: {
        NowTab.queue: s.queue,
        NowTab.lyrics: s.lyrics,
        NowTab.info: s.about,
      },
    );
  }
}

/// What a tab shows, 20 px in from the panel's sides.
class NowTabView extends StatelessWidget {
  const NowTabView({required this.tab, super.key});

  final NowTab tab;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: DeskMotion.quick,
    switchInCurve: DeskMotion.curve,
    switchOutCurve: DeskMotion.curve,
    // Each tab fills the panel from the top: the default stack centres a
    // short one in the middle.
    layoutBuilder: (current, previous) => Stack(
      fit: StackFit.expand,
      children: [...previous, ?current],
    ),
    child: KeyedSubtree(
      key: ValueKey(tab),
      child: switch (tab) {
        NowTab.queue => const DeskQueueTab(),
        NowTab.lyrics => const DeskLyricsTab(),
        NowTab.info => const DeskInfoTab(),
      },
    ),
  );
}

/// The song that plays, on top of the Queue and About tabs, with the time it
/// has left.
class NowSongRow extends ConsumerWidget {
  const NowSongRow({this.onSecondaryTap, super.key});

  final void Function(Offset position)? onSecondaryTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final song = ref.watch(barSongProvider);
    if (song == null) return const SizedBox.shrink();
    final progress = ref.watch(barProgressProvider);
    final total = progress.duration > Duration.zero
        ? progress.remaining
        : song.duration;
    return DeskMediaRow(
      title: song.name,
      subtitle: song.artistLabel,
      size: 52,
      playing: true,
      image: ref.watch(imageServiceProvider).itemImageOrNull(song, size: 156),
      onSecondaryTap: onSecondaryTap,
      trailing: Text(
        '-${playerTime(total)}',
        style: DeskText.time.copyWith(fontSize: 14, color: palette.muted),
      ),
    );
  }
}

/// The strip along the Now panel's left edge that resizes it: drag to
/// resize, double-click for the standard width.
class NowPanelResizeHandle extends ConsumerStatefulWidget {
  const NowPanelResizeHandle({
    required this.maxWidth,
    required this.onResizing,
    this.widthProvider,
    super.key,
  });

  final double maxWidth;

  /// Whose width it changes: [nowPanelWidthProvider] by default.
  final NotifierProvider<NowPanelWidthNotifier, double>? widthProvider;

  /// True while a drag is under way, so the content follows without easing.
  final ValueChanged<bool> onResizing;

  @override
  ConsumerState<NowPanelResizeHandle> createState() =>
      _NowPanelResizeHandleState();
}

class _NowPanelResizeHandleState extends ConsumerState<NowPanelResizeHandle> {
  var _hovered = false;
  var _dragging = false;
  double _startWidth = 0;
  double _startX = 0;

  void _end() {
    setState(() => _dragging = false);
    widget.onResizing(false);
    unawaited(ref.read(_width.notifier).save());
  }

  NotifierProvider<NowPanelWidthNotifier, double> get _width =>
      widget.widthProvider ?? nowPanelWidthProvider;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final notifier = ref.read(_width.notifier);
    final lit = _hovered || _dragging;
    return Semantics(
      label: S.of(context).nowPanel,
      hint: S.of(context).dragToResize,
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTap: () => unawaited(notifier.reset()),
          onHorizontalDragStart: (details) {
            _startWidth = ref.read(_width);
            _startX = details.globalPosition.dx;
            setState(() => _dragging = true);
            widget.onResizing(true);
          },
          onHorizontalDragUpdate: (details) => notifier.resize(
            (_startWidth - (details.globalPosition.dx - _startX)).clamp(
              DeskMetrics.nowPanelMin,
              widget.maxWidth,
            ),
          ),
          onHorizontalDragEnd: (_) => _end(),
          onHorizontalDragCancel: _end,
          child: Center(
            child: AnimatedContainer(
              duration: DeskMotion.quick,
              curve: DeskMotion.curve,
              width: 3,
              height: lit ? 56 : 32,
              decoration: BoxDecoration(
                color: lit
                    ? palette.muted.withValues(alpha: _dragging ? 0.8 : 0.5)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
