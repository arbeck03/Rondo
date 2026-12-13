import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/navigation/history.dart';
import 'package:jplayer/src/presentation/desktop/navigation/shortcuts.dart';
import 'package:jplayer/src/presentation/desktop/shell/now_panel.dart';
import 'package:jplayer/src/presentation/desktop/shell/player_bar.dart';
import 'package:jplayer/src/presentation/desktop/shell/sidebar.dart';
import 'package:jplayer/src/presentation/desktop/shell/stage_view.dart';
import 'package:jplayer/src/presentation/desktop/shell/title_bar.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The window around every signed-in page: title bar, sidebar, content, Now
/// panel and the floating player bar.
class DesktopShell extends ConsumerStatefulWidget {
  const DesktopShell({
    required this.router,
    required this.location,
    required this.child,
    super.key,
  });

  final GoRouter router;
  final String location;
  final Widget child;

  @override
  ConsumerState<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends ConsumerState<DesktopShell> {
  late final NavigationHistory _history;
  final _search = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'search');

  @override
  void initState() {
    super.initState();
    _history = NavigationHistory(widget.router);
  }

  @override
  void dispose() {
    _history.dispose();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _go(String path) => widget.router.go(path);

  void _submitSearch(String query) {
    if (query.trim().isEmpty) return;
    _go(Uri(path: '/search', queryParameters: {'q': query.trim()}).toString());
  }

  void _stepVolume(double by) {
    final volume = ref.read(volumeProvider);
    ref
        .read(volumeProvider.notifier)
        .setLevel((volume.effectiveLevel + by).clamp(0.0, 1.0));
  }

  /// Lyrics and Queue open the Now panel, or in Stage view the side of the
  /// cover.
  void _toggleSide(NowTab tab, StageSide side) {
    if (!ref.read(stageViewProvider)) {
      ref.read(nowPanelProvider.notifier).toggle(tab);
      return;
    }
    final current = ref.read(stageSideProvider.notifier);
    current.state = current.state == side ? StageSide.none : side;
  }

  Map<DeskAction, VoidCallback> get _handlers {
    final controls = ref.read(barControlsProvider);
    bool hasQueue() => ref.read(barHasQueueProvider);
    return {
      DeskAction.playPause: () {
        if (hasQueue()) controls.togglePlay();
      },
      DeskAction.previous: () {
        if (hasQueue()) controls.previous();
      },
      DeskAction.next: () {
        if (hasQueue()) controls.next();
      },
      DeskAction.volumeUp: () => _stepVolume(0.05),
      DeskAction.volumeDown: () => _stepVolume(-0.05),
      DeskAction.search: _searchFocus.requestFocus,
      DeskAction.lyrics: () => _toggleSide(NowTab.lyrics, StageSide.lyrics),
      DeskAction.queue: () => _toggleSide(NowTab.queue, StageSide.queue),
      DeskAction.stage: () {
        final stage = ref.read(stageViewProvider.notifier);
        stage.state = !stage.state;
      },
      // Only while Stage view is open, so Escape stays free elsewhere.
      if (ref.read(stageViewProvider))
        DeskAction.leaveStage: () =>
            ref.read(stageViewProvider.notifier).state = false,
      DeskAction.home: () => _go(DeskSection.home.path),
      DeskAction.browse: () => _go(DeskSection.browse.path),
      DeskAction.favourites: () => _go(DeskSection.favourites.path),
      DeskAction.downloads: () => _go(DeskSection.downloads.path),
      DeskAction.stats: () => _go(DeskSection.stats.path),
      DeskAction.settings: () => _go(DeskSettingsSection.servers.path),
      DeskAction.back: _history.back,
      DeskAction.forward: _history.forward,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final window = ref.watch(desktopWindowProvider);
    final tab = ref.watch(nowPanelProvider);
    final stage = ref.watch(stageViewProvider);
    final mac = isMacKeyboard;
    final overlay =
        MediaQuery.sizeOf(context).width < DeskMetrics.panelOverlayBelow;
    // The panel ends one gap above the player bar.
    const barSpace = DeskMetrics.playerBarHeight + 2 * DeskMetrics.floatGap;

    return Scaffold(
      backgroundColor: palette.background,
      body: DeskShortcuts(
        bindings: defaultShortcuts(mac: mac),
        handlers: _handlers,
        child: stage
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (window.style != TitleBarStyleKind.system)
                    DeskTitleBar.bare(window: window),
                  const Expanded(child: DeskStageView()),
                ],
              )
            : Column(
                children: [
                  DeskTitleBar(
                    window: window,
                    history: _history,
                    searchController: _search,
                    searchFocus: _searchFocus,
                    onSearch: _submitSearch,
                    shortcutHint: [if (mac) '⌘' else 'Ctrl', 'K'],
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: DeskSidebar(
                            location: widget.location,
                            onNavigate: _go,
                          ),
                        ),
                        Positioned(
                          left: DeskMetrics.sidebarWidth,
                          top: 0,
                          bottom: 0,
                          right: tab != null && !overlay
                              ? DeskMetrics.nowPanelWidth
                              : 0,
                          child: widget.child,
                        ),
                        if (tab != null)
                          Positioned(
                            right: DeskMetrics.floatGap,
                            top: DeskMetrics.floatGap,
                            bottom: barSpace,
                            child: DeskNowPanel(tab: tab),
                          ),
                        const Positioned(
                          left: DeskMetrics.sidebarWidth + DeskMetrics.floatGap,
                          right: DeskMetrics.floatGap,
                          bottom: DeskMetrics.floatGap,
                          child: DeskPlayerBar(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
