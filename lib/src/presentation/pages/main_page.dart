import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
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
    final hasBanner = isOffline || manualOffline || pluginNotice != null;
    final banner = isOffline
        ? const OfflineBanner()
        : manualOffline
        ? const ManualOfflineBanner()
        : pluginNotice != null
        ? PluginNoticeBanner(notice: pluginNotice)
        : null;

    return Scaffold(
      // Pages resize for the keyboard themselves; the shell stays put and
      // the keyboard covers the tab bar and mini player.
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          ?banner,
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: hasBanner,
              child: widget.shell,
            ),
          ),
          const BottomPlayer(),
        ],
      ),
      bottomNavigationBar: RondoTabBar(
        tabs: _tabs(S.of(context)),
        selected: _branchOfTab.indexOf(currentIndex).clamp(0, 3),
        onSelected: (tab) => _navigateToItem(_branchOfTab[tab]),
      ),
    );
  }
}
