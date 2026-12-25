import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/motion.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/navigation/history.dart';
import 'package:jplayer/src/presentation/desktop/navigation/shortcuts.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_toolbar.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/quick_search.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/search_dropdown.dart';
import 'package:jplayer/src/presentation/desktop/shell/mini_player.dart';
import 'package:jplayer/src/presentation/desktop/shell/now_panel.dart';
import 'package:jplayer/src/presentation/desktop/shell/player_bar.dart';
import 'package:jplayer/src/presentation/desktop/shell/sidebar.dart';
import 'package:jplayer/src/presentation/desktop/shell/stage_view.dart';
import 'package:jplayer/src/presentation/desktop/shell/title_bar.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/system_host.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The window around every signed-in page: title bar, sidebar, content, Now
/// panel and the player bar.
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

/// The Now panel comes in from the right edge and fades as it goes.
Widget _panelTransition(Widget child, Animation<double> animation) =>
    FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );

class _DesktopShellState extends ConsumerState<DesktopShell> {
  late final NavigationHistory _history;
  final _search = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'search');
  var _searchOpen = false;
  var _highlight = -1;

  /// The words the search panel shows finds for.
  var _typed = '';

  /// True while a menu opened from the search panel is up.
  var _searchMenu = false;

  /// True while the Now panel is dragged wider or narrower.
  var _resizingPanel = false;

  /// Around the page, so the focus can stay with it from page to page.
  final _page = FocusNode(debugLabel: 'page');

  @override
  void initState() {
    super.initState();
    _history = NavigationHistory(widget.router);
    _search.addListener(_onSearchText);
    _searchFocus
      ..onKeyEvent = _onSearchKey
      ..addListener(_onSearchFocus);
  }

  @override
  void didUpdateWidget(DesktopShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Whoever opened a page from the keyboard goes on inside the new one,
    // not at whatever had the focus before.
    if (oldWidget.location != widget.location &&
        (_page.hasFocus || widget.location.startsWith('/search'))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_page.hasFocus) _page.requestFocus();
      });
    }
    // The words belong to the results; the page brings them back on Back.
    if (oldWidget.location.startsWith('/search') &&
        !widget.location.startsWith('/search')) {
      scheduleMicrotask(() {
        if (!mounted || _searchOpen) return;
        ref.read(searchProvider.notifier).state = null;
        _search.clear();
      });
    }
  }

  void _onSearchFocus() {
    if (!mounted) return;
    final open = _searchFocus.hasFocus;
    if (open == _searchOpen || !open && _searchMenu) return;
    setState(() {
      _searchOpen = open;
      _typed = _search.text;
      _highlight = -1;
    });
  }

  @override
  void dispose() {
    _page.dispose();
    _searchFocus
      ..removeListener(_onSearchFocus)
      ..dispose();
    _history.dispose();
    _search.dispose();
    super.dispose();
  }

  /// The words changed: the panel shows what they find.
  void _onSearchText() {
    if (!mounted || !_searchOpen || _search.text == _typed) return;
    setState(() {
      _typed = _search.text;
      _highlight = -1;
    });
  }

  /// What the arrows walk in the search panel.
  List<Object> _quickEntries() {
    final query = _search.text;
    return DeskSearchDropdown.entriesOf(
      query.trim().isEmpty
          ? const []
          : ref.read(quickResultsProvider(query)).valueOrNull ?? const [],
      query.trim().isEmpty
          ? const []
          : ref.read(deskLyricsMatchesProvider(query)),
      ref.read(searchHistoryProvider),
      query,
    );
  }

  KeyEventResult _onSearchKey(FocusNode node, KeyEvent event) {
    if (!_searchOpen || event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _closeSearch();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      final entries = _quickEntries();
      if (entries.isEmpty) return KeyEventResult.ignored;
      final down = key == LogicalKeyboardKey.arrowDown;
      setState(() {
        _highlight = _highlight < 0
            ? (down ? 0 : entries.length - 1)
            : (_highlight + (down ? 1 : -1)) % entries.length;
      });
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (_highlight < 0) return KeyEventResult.ignored;
      final entries = _quickEntries();
      if (_highlight >= entries.length) return KeyEventResult.ignored;
      switch (entries[_highlight]) {
        case final String query:
          _runQuery(query);
        case final LibraryItem item:
          _openFromSearch(item);
        case final LyricsMatch match:
          _playFromSearch(match);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _keepSearchOpen(Future<void> Function() menu) async {
    _searchMenu = true;
    try {
      await menu();
    } finally {
      _searchMenu = false;
      if (mounted && _searchOpen) _searchFocus.requestFocus();
    }
  }

  /// The field with its words selected, so that typing starts a new search.
  void _openSearch() {
    if (ref.read(stageViewProvider)) {
      ref.read(stageViewProvider.notifier).state = false;
      // The window takes the focus again once Stage starts to close.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openSearch();
      });
      return;
    }
    _search.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _search.text.length,
    );
    _searchFocus.requestFocus();
    // At once: a busy window hands over several keys in one go, and a space
    // typed before the focus has moved would play or pause.
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  void _closeSearch() {
    _searchFocus.unfocus();
    if (!_searchOpen) return;
    setState(() {
      _searchOpen = false;
      _highlight = -1;
    });
  }

  void _fillQuery(String query) {
    _search.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _searchFocus.requestFocus();
    setState(() => _highlight = -1);
  }

  void _runQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _search.value = TextEditingValue(
      text: trimmed,
      selection: TextSelection.collapsed(offset: trimmed.length),
    );
    ref.read(searchProvider.notifier).state = trimmed;
    ref.read(searchHistoryProvider.notifier).addQuery(trimmed);
    _closeSearch();
    _go(Uri(path: '/search', queryParameters: {'q': trimmed}).toString());
  }

  void _openFromSearch(LibraryItem item) {
    if (_typed.trim().isNotEmpty) {
      ref.read(searchPicksProvider.notifier).add(_typed.trim(), item);
    }
    ref.read(searchHistoryProvider.notifier).addOpened(item);
    _closeSearch();
    openItem(context, item);
  }

  /// A line of lyrics plays the song from there.
  void _playFromSearch(LyricsMatch match) {
    ref.read(searchHistoryProvider.notifier).addOpened(match.song);
    _closeSearch();
    playSong(ref, match.song, [match.song], from: match.at);
  }

  void _go(String path) {
    ref.read(stageViewProvider.notifier).state = false;
    widget.router.go(path);
  }

  void _onClear() {
    if (_highlight != -1) setState(() => _highlight = -1);
  }

  void _stepScale(int by) => unawaited(
    ref.read(desktopSettingsProvider.notifier).stepScale(by),
  );

  void _stepVolume(double by) {
    final volume = ref.read(volumeProvider);
    ref
        .read(volumeProvider.notifier)
        .setLevel((volume.effectiveLevel + by).clamp(0.0, 1.0));
  }

  /// Lyrics and Queue open the Now panel, or in Stage view its own side
  /// panel.
  void _toggleSide(NowTab tab) => ref
      .read(
        (ref.read(stageViewProvider) ? stagePanelProvider : nowPanelProvider)
            .notifier,
      )
      .toggle(tab);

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
      DeskAction.search: _openSearch,
      DeskAction.newPlaylist: () {
        if (!ref.read(deskOfflineProvider)) {
          unawaited(showNewPlaylistDialog(context, ref));
        }
      },
      DeskAction.lyrics: () => _toggleSide(NowTab.lyrics),
      DeskAction.queue: () => _toggleSide(NowTab.queue),
      DeskAction.stage: () {
        final stage = ref.read(stageViewProvider.notifier);
        stage.state = !stage.state;
      },
      // Only while Stage view is open, so Escape stays free elsewhere.
      if (ref.read(stageViewProvider))
        DeskAction.leaveStage: () =>
            ref.read(stageViewProvider.notifier).state = false,
      DeskAction.home: () => _go(DeskSection.home.path),
      DeskAction.browse: () => _go(browsePath(ref)),
      DeskAction.favourites: () => _go(DeskSection.favourites.path),
      DeskAction.downloads: () => _go(DeskSection.downloads.path),
      DeskAction.stats: () => _go(DeskSection.stats.path),
      DeskAction.settings: () => _go(DeskSettingsSection.servers.path),
      DeskAction.larger: () => _stepScale(1),
      DeskAction.smaller: () => _stepScale(-1),
      DeskAction.usualSize: () => unawaited(
        ref.read(desktopSettingsProvider.notifier).setScale(100),
      ),
      DeskAction.back: _history.back,
      DeskAction.forward: _history.forward,
      DeskAction.mini: () {
        final mini = ref.read(miniPlayerProvider.notifier);
        mini.state = !mini.state;
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final window = ref.watch(desktopWindowProvider);
    // The Linux title bar setting changes the window's style.
    ref.watch(desktopSettingsProvider.select((d) => d.systemTitleBar));
    if (ref.watch(miniPlayerProvider)) {
      return Scaffold(
        body: DeskShortcuts(
          bindings: defaultShortcuts(mac: isMacKeyboard),
          handlers: _handlers,
          child: const DeskMiniPlayer(),
        ),
      );
    }
    final tab = ref.watch(nowPanelProvider);
    final stage = ref.watch(stageViewProvider);
    final mac = isMacKeyboard;
    ref.listen<String?>(searchProvider, (previous, next) {
      final text = next ?? '';
      if (_search.text == text) return;
      _search.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
    final windowWidth = MediaQuery.sizeOf(context).width;
    final overlay = windowWidth < DeskMetrics.panelOverlayBelow;
    final panelMax = nowPanelMaxFor(windowWidth);
    final panelWidth = ref
        .watch(nowPanelWidthProvider)
        .clamp(DeskMetrics.nowPanelMin, panelMax);
    // Opening and closing ease; a drag is followed as it goes.
    final panelMotion = _resizingPanel ? Duration.zero : DeskMotion.standard;
    final sidebarWidth = DeskMetrics.sidebarFor(windowWidth);

    return Scaffold(
      backgroundColor: palette.background,
      body: DeskShortcuts(
        bindings: defaultShortcuts(mac: mac),
        handlers: _handlers,
        // Stage view zooms in over the window and back out of it; the
        // window stays alive underneath, so closing Stage reveals it as it
        // was instead of building it again.
        child: _StageLayer(
          shown: stage,
          stage: const DeskStageView(),
          window: Column(
            children: [
              DeskTitleBar(
                window: window,
                history: _history,
                searchController: _search,
                searchFocus: _searchFocus,
                onSearch: _runQuery,
                onClear: _onClear,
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
                        rail: sidebarWidth == DeskMetrics.railWidth,
                      ),
                    ),
                    AnimatedPositioned(
                      duration: panelMotion,
                      curve: DeskMotion.curve,
                      left: sidebarWidth == DeskMetrics.railWidth
                          ? sidebarWidth - 4
                          : sidebarWidth,
                      top: 0,
                      bottom: 0,
                      right: tab != null && !overlay ? panelWidth : 0,
                      // Each page comes in with a short fade and rise.
                      child: _BottomFade(
                        child: FocusTraversalGroup(
                          child: Focus(
                            focusNode: _page,
                            skipTraversal: true,
                            child: DeskEntrance(
                              key: ValueKey(widget.location),
                              child: widget.child,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: DeskMetrics.floatGap,
                      top: 0,
                      bottom: DeskMetrics.floatGap,
                      child: AnimatedSwitcher(
                        duration: DeskMotion.standard,
                        switchInCurve: DeskMotion.curve,
                        switchOutCurve: DeskMotion.curve,
                        transitionBuilder: _panelTransition,
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.centerRight,
                          children: [...previous, ?current],
                        ),
                        child: tab == null
                            ? const SizedBox.shrink(
                                key: ValueKey(false),
                              )
                            : DeskNowPanel(
                                key: const ValueKey(true),
                                tab: tab,
                                width: panelWidth,
                                floating: overlay,
                              ),
                      ),
                    ),
                    if (tab != null)
                      Positioned(
                        right:
                            panelWidth -
                            DeskMetrics.floatGap -
                            DeskMetrics.floatGap / 2,
                        top: 0,
                        bottom: DeskMetrics.floatGap,
                        width: DeskMetrics.floatGap,
                        child: NowPanelResizeHandle(
                          maxWidth: panelMax,
                          onResizing: (on) =>
                              setState(() => _resizingPanel = on),
                        ),
                      ),
                    if (_searchOpen && !stage)
                      Positioned(
                        left:
                            DeskTitleBar.leadFor(window, windowWidth) +
                            DeskMetrics.searchInset,
                        top: 0,
                        bottom: DeskMetrics.floatGap,
                        child: Align(
                          alignment: Alignment.topLeft,
                          // Clicks in the panel count as clicks in the
                          // field, so it keeps the focus and the panel stays
                          // until the click lands.
                          child: TextFieldTapRegion(
                            child: DeskEntrance(
                              rise: 0,
                              scale: 0.97,
                              duration: DeskMotion.quick,
                              child: DeskSearchDropdown(
                                query: _typed,
                                highlighted: _highlight,
                                onRunQuery: _runQuery,
                                onFillQuery: _fillQuery,
                                onOpenItem: _openFromSearch,
                                onPlayMatch: _playFromSearch,
                                onClose: _closeSearch,
                                keepOpenWhile: _keepSearchOpen,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  DeskMetrics.floatGap,
                  0,
                  DeskMetrics.floatGap,
                  DeskMetrics.floatGap,
                ),
                child: DeskPlayerBar(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scrolling content fades into the page above the player bar.
class _BottomFade extends StatelessWidget {
  const _BottomFade({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = AppPalette.from(context).background;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: DeskMetrics.contentFade,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [page.withValues(alpha: 0), page],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Stage view over the window: Stage fades and settles in on top, and on
/// close fades back out over the window, which was kept (hidden and paused)
/// the whole time.
class _StageLayer extends StatefulWidget {
  const _StageLayer({
    required this.shown,
    required this.stage,
    required this.window,
  });

  final bool shown;
  final Widget stage;
  final Widget window;

  @override
  State<_StageLayer> createState() => _StageLayerState();
}

class _StageLayerState extends State<_StageLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: DeskMotion.standard,
    value: widget.shown ? 1 : 0,
  );
  late final Animation<double> _eased = CurvedAnimation(
    parent: _controller,
    curve: DeskMotion.curve,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1.03,
    end: 1,
  ).animate(_eased);

  @override
  void didUpdateWidget(_StageLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shown == oldWidget.shown) return;
    if (widget.shown) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Stack(
      fit: StackFit.expand,
      children: [
        // Not painted while Stage covers it all.
        Offstage(
          offstage: _controller.isCompleted,
          child: TickerMode(
            enabled: !widget.shown,
            child: ExcludeFocus(
              excluding: widget.shown,
              child: IgnorePointer(
                ignoring: widget.shown,
                child: widget.window,
              ),
            ),
          ),
        ),
        if (!_controller.isDismissed)
          FadeTransition(
            opacity: _eased,
            child: ScaleTransition(scale: _scale, child: widget.stage),
          ),
      ],
    ),
  );
}
