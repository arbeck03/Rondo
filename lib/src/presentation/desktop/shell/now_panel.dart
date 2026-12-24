import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/info_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/lyrics_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/queue_tab.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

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

/// The side panel of Stage view, apart from the window's: it opens on the
/// lyrics.
final stagePanelProvider = NotifierProvider<NowPanelNotifier, NowTab?>(
  () => NowPanelNotifier(initial: NowTab.lyrics),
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
    standard: 420,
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
    this.provider,
    this.color,
    this.floating = false,
    super.key,
  });

  final NowTab tab;

  /// The panel's fill; the palette's surface when null. Stage view gives
  /// it the stage's colour.
  final Color? color;

  /// Over the content instead of beside it: outlined, with a shadow.
  final bool floating;

  /// Whose tab it shows: the window's ([nowPanelProvider]) by default, or
  /// Stage view's.
  final NotifierProvider<NowPanelNotifier, NowTab?>? provider;

  /// With the margins, as [nowPanelWidthProvider] gives it.
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final panel = ref.read((provider ?? nowPanelProvider).notifier);

    return Semantics(
      container: true,
      label: s.nowPanel,
      explicitChildNodes: true,
      child: Container(
        width: width - 2 * DeskMetrics.floatGap,
        decoration: BoxDecoration(
          color: color ?? palette.surface,
          borderRadius: BorderRadius.circular(DeskRadius.panel),
          border: floating ? Border.all(color: palette.divider) : null,
          boxShadow: floating ? DeskShadow.floating(palette) : null,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: DeskSegmented(
                      expand: true,
                      value: tab,
                      onChanged: panel.show,
                      segments: {
                        NowTab.queue: s.queue,
                        NowTab.lyrics: s.lyrics,
                        NowTab.info: s.songInfo,
                      },
                    ),
                  ),
                  DeskIconButton(
                    icon: DeskIcons.close,
                    label: s.closePanel,
                    size: 32,
                    iconSize: 16,
                    onPressed: panel.close,
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: DeskMotion.quick,
                switchInCurve: DeskMotion.curve,
                switchOutCurve: DeskMotion.curve,
                // Each tab fills the panel from the top: the default stack
                // centres a short one (song info) in the middle.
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
              ),
            ),
          ],
        ),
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
      hint: 'Drag to resize',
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
