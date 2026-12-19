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
/// between runs.
class NowPanelWidthNotifier extends Notifier<double> {
  static const _key = 'desktop.nowPanelWidth';

  @override
  double build() {
    unawaited(_load());
    return DeskMetrics.nowPanelWidth;
  }

  Future<void> _load() async {
    final saved = (await ref.read(sharedPreferencesProvider.future)).getDouble(
      _key,
    );
    if (saved != null) state = _clamp(saved);
  }

  static double _clamp(double width) =>
      width.clamp(DeskMetrics.nowPanelMin, DeskMetrics.nowPanelMax);

  /// While dragging; [save] once the drag ends.
  void resize(double width) => state = _clamp(width);

  Future<void> save() async => (await ref.read(
    sharedPreferencesProvider.future,
  )).setDouble(_key, state);

  Future<void> reset() async {
    state = DeskMetrics.nowPanelWidth;
    await save();
  }
}

final nowPanelWidthProvider = NotifierProvider<NowPanelWidthNotifier, double>(
  NowPanelWidthNotifier.new,
);

/// The widest the Now panel may be in a window [windowWidth] wide: a
/// docked panel leaves the content room, a floating one leaves the sidebar.
double nowPanelMaxFor(double windowWidth) {
  final docked = windowWidth >= DeskMetrics.panelOverlayBelow;
  final room =
      windowWidth -
      DeskMetrics.sidebarWidth -
      (docked ? DeskMetrics.contentMin : 120);
  return room.clamp(DeskMetrics.nowPanelMin, DeskMetrics.nowPanelMax);
}

class DeskNowPanel extends ConsumerWidget {
  const DeskNowPanel({
    required this.tab,
    required this.width,
    this.provider,
    super.key,
  });

  final NowTab tab;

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
          color: palette.surface,
          borderRadius: BorderRadius.circular(DeskRadius.panel),
          border: Border.all(color: palette.divider),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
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
    super.key,
  });

  final double maxWidth;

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
    unawaited(ref.read(nowPanelWidthProvider.notifier).save());
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final notifier = ref.read(nowPanelWidthProvider.notifier);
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
            _startWidth = ref.read(nowPanelWidthProvider);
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
