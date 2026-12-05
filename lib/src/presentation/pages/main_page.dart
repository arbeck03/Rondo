import 'dart:async';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';
import 'package:updatify_flutter/updatify_flutter.dart';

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
  late ThemeData _theme;
  late DeviceType _device;
  late final AppLifecycleListener _lifecycle;
  bool _reviewRequesting = false;

  Set<(IconData, String)> get _menuItems => {
    (Icons.home_outlined, 'Home'),
    (JPlayer.play_circle_outlined, 'Browse'),
    (JPlayer.settings, 'Settings'),
    (JPlayer.download, 'Downloads'),
  };

  void _navigateToItem(int index) {
    ref.read(lyricsVisibleProvider.notifier).state = false;
    if (index == 1) ref.read(browseTabSelectedProvider.notifier).state++;
    widget.shell.goBranch(
      index,
      initialLocation: index == widget.shell.currentIndex,
    );
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _requestReviewIfDue);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_maybeShowUpdates()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  Future<void> _maybeShowUpdates() async {
    if (!mounted) return;
    await maybeShowUpdatifyPopup(
      context,
      projectId: updatifyProjectId,
      popupType: UpdatifyPopupType.bottomSheet,
      backgroundColor: AppColors.from(context).surface,
      title: changelogTitle,
      borderRadius: BorderRadius.circular(8),
    );
  }

  void _requestReviewIfDue() {
    if (ref.read(reviewPromptProvider)) unawaited(_requestReview());
  }

  Future<void> _requestReview() async {
    if (_reviewRequesting) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _reviewRequesting = true;
    final review = InAppReview.instance;
    try {
      if (!await review.isAvailable()) return;
      if (!mounted ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      await ref.read(reviewPromptProvider.notifier).markPrompted();
      await review.requestReview();
    } on PlatformException {
      return;
    } finally {
      _reviewRequesting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(reviewPromptProvider, (_, due) {
      if (due) unawaited(_requestReview());
    });
    final currentIndex = widget.shell.currentIndex;
    final isOffline = ref.watch(isOfflineProvider);
    final manualOffline = ref.watch(manualOfflineProvider);
    final pluginNotice = ref.watch(visiblePluginNoticeProvider);
    final update = ref.watch(visibleUpdateProvider);
    final hasBanner =
        isOffline || manualOffline || pluginNotice != null || update != null;
    final banner = isOffline
        ? const OfflineBanner()
        : manualOffline
        ? const ManualOfflineBanner()
        : pluginNotice != null
        ? PluginNoticeBanner(notice: pluginNotice)
        : update != null
        ? UpdateBanner(update: update)
        : null;

    return Scaffold(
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
      bottomNavigationBar: CupertinoTabBar(
        activeColor: _theme.colorScheme.primary,
        inactiveColor: _theme.colorScheme.onPrimary,
        iconSize: _device.isMobile ? 28 : 24,
        height: _device.isMobile ? 56 : 50,
        currentIndex: min(currentIndex, _menuItems.length - 1),
        onTap: _navigateToItem,
        items: List.generate(
          _menuItems.length,
          (index) => BottomNavigationBarItem(
            icon: Icon(_menuItems.elementAt(index).$1),
            label: _menuItems.elementAt(index).$2,
          ),
        ),
      ),
    );
  }
}
