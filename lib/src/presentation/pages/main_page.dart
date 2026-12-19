import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/widgets/app_update.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({
    required this.shell,
    super.key,
  });

  final StatefulNavigationShell shell;

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  /// Branch index for each tab, in the design's order: Home, Browse,
  /// Downloads, Settings. The router keeps Settings before Downloads.
  static const _branchOfTab = [0, 1, 3, 2];

  /// Heights of the mini player and tab bar, which the keyboard covers.
  double _playerHeight = 0;
  double _tabBarHeight = 0;
  final _coveredBelow = ValueNotifier<double>(0);

  void _updateCovered() => _coveredBelow.value = _playerHeight + _tabBarHeight;

  @override
  void dispose() {
    _coveredBelow.dispose();
    super.dispose();
  }

  List<RondoTab> _tabs(S s) => [
    RondoTab(icon: RondoIcons.home, label: s.tabHome),
    RondoTab(icon: RondoIcons.disc, label: s.tabBrowse),
    RondoTab(icon: RondoIcons.download, label: s.tabDownloads),
    RondoTab(icon: RondoIcons.sliders, label: s.tabSettings),
  ];

  void _navigateToItem(int index) {
    ref.read(lyricsVisibleProvider.notifier).state = false;
    if (index == 1) ref.read(browseTabSelectedProvider.notifier).state++;
    widget.shell.goBranch(
      index,
      initialLocation: index == widget.shell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.shell.currentIndex;
    final isOffline = ref.watch(isOfflineProvider);
    final manualOffline = ref.watch(manualOfflineProvider);
    final pluginNotice = ref.watch(visiblePluginNoticeProvider);
    final updateNotice = ref.watch(
      appUpdateProvider.select((update) => update.showBanner),
    );
    final hasBanner =
        isOffline || manualOffline || updateNotice || pluginNotice != null;
    final banner = isOffline
        ? const OfflineBanner()
        : manualOffline
        ? const ManualOfflineBanner()
        : updateNotice
        ? const AppUpdateBanner()
        : pluginNotice != null
        ? PluginNoticeBanner(notice: pluginNotice)
        : null;

    final selected = _branchOfTab.indexOf(currentIndex).clamp(0, 3);
    if (TabletLayout.of(context)) {
      // Tablet landscape: the rail on the left, the player bar under the
      // pages (`design/tablet/`).
      _tabBarHeight = 0;
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabletNavRail(
              items: [
                for (final tab in _tabs(S.of(context)))
                  TabletRailItem(icon: tab.icon, label: tab.label),
              ],
              selected: selected,
              onSelected: (tab) => _navigateToItem(_branchOfTab[tab]),
            ),
            Expanded(
              child: Column(
                children: [
                  ?banner,
                  Expanded(
                    child: KeyboardOverlap(
                      coveredBelow: _coveredBelow,
                      removeTop: hasBanner,
                      child: AppUpdateHost(child: widget.shell),
                    ),
                  ),
                  SizeReporter(
                    onHeight: (height) {
                      _playerHeight = height;
                      _updateCovered();
                    },
                    child: const BottomPlayer(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      // The keyboard covers the mini player and tab bar; pages make room
      // for the rest of it (KeyboardOverlap).
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          ?banner,
          Expanded(
            child: KeyboardOverlap(
              coveredBelow: _coveredBelow,
              removeTop: hasBanner,
              child: AppUpdateHost(child: widget.shell),
            ),
          ),
          SizeReporter(
            onHeight: (height) {
              _playerHeight = height;
              _updateCovered();
            },
            child: const BottomPlayer(),
          ),
        ],
      ),
      bottomNavigationBar: SizeReporter(
        onHeight: (height) {
          _tabBarHeight = height;
          _updateCovered();
        },
        child: RondoTabBar(
          tabs: _tabs(S.of(context)),
          selected: selected,
          onSelected: (tab) => _navigateToItem(_branchOfTab[tab]),
        ),
      ),
    );
  }
}
