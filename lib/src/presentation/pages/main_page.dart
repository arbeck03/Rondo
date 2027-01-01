import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_frame.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/widgets/app_update.dart';
import 'package:jplayer/src/presentation/widgets/letter_host.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({
    required this.shell,
    this.location = '',
    super.key,
  });

  final StatefulNavigationShell shell;

  /// The path of the open page.
  final String location;

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  /// The place after the tabs on a tablet.
  static const _downloadsItem = 3;
  static const _journalItem = 4;

  /// Height of the tablet's player bar, which the keyboard covers.
  final _coveredBelow = ValueNotifier<double>(0);

  @override
  void dispose() {
    _coveredBelow.dispose();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => rondoBarExtent.value = 0,
    );
    super.dispose();
  }

  List<RondoTab> _tabs(S s) => [
    RondoTab(icon: RondoIcons.home, label: s.tabHome),
    RondoTab(icon: RondoIcons.library, label: s.tabLibrary),
    RondoTab(icon: RondoIcons.search, label: s.tabSearch),
  ];

  void _navigateToItem(int index) {
    ref.read(lyricsVisibleProvider.notifier).state = false;
    final reselected = index == widget.shell.currentIndex;
    if (!reselected) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    if (index == ShellBranch.search.index && reselected) {
      ref.read(searchTabReselectedProvider.notifier).state++;
    }
    widget.shell.goBranch(index, initialLocation: reselected);
  }

  /// Android's back button on the first page of another tab goes to Home,
  /// and from there out of the app. The Search page handles its own.
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: widget.shell.currentIndex == ShellBranch.home.index,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) {
        FocusManager.instance.primaryFocus?.unfocus();
        widget.shell.goBranch(ShellBranch.home.index);
      }
    },
    child: _shell(context),
  );

  Widget _shell(BuildContext context) {
    final currentIndex = widget.shell.currentIndex;
    final isOffline = ref.watch(isOfflineProvider);
    final manualOffline = ref.watch(manualOfflineProvider);
    final pluginNotice = ref.watch(visiblePluginNoticeProvider);
    final updateNotice = ref.watch(
      appUpdateProvider.select((update) => update.showBanner),
    );
    final signedOut = ref
        .watch(accountsProvider)
        .where(
          (account) =>
              account.needsReauth &&
              account.serverId != ref.watch(currentServerIdProvider),
        )
        .firstOrNull;
    final banner = isOffline
        ? const OfflineBanner()
        : manualOffline
        ? const ManualOfflineBanner()
        : signedOut != null
        ? SignedOutBanner(account: signedOut)
        : updateNotice
        ? const AppUpdateBanner()
        : pluginNotice != null
        ? PluginNoticeBanner(notice: pluginNotice)
        : null;
    final hasBanner = banner != null;
    final notice = banner == null
        ? null
        : SafeArea(
            bottom: false,
            minimum: const EdgeInsets.only(top: 8),
            child: banner,
          );

    if (TabletLayout.of(context)) {
      final onDownloads = widget.location.contains(
        '/${Routes.downloads.path}',
      );
      final onJournal =
          widget.location.contains('/${Routes.journal.path}') ||
          widget.location.contains('/${Routes.year.path}');
      final strings = S.of(context);
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: TabletFrame(
          items: [
            for (final tab in _tabs(strings))
              TabletRailItem(icon: tab.icon, label: tab.label),
            TabletRailItem(
              icon: RondoIcons.download,
              label: strings.onThisPhone,
            ),
            TabletRailItem(icon: RondoIcons.journal, label: strings.journal),
          ],
          selected: onDownloads
              ? _downloadsItem
              : onJournal
              ? _journalItem
              : currentIndex,
          onSelected: (index) => switch (index) {
            _downloadsItem => context.goNamed(Routes.downloads.name),
            _journalItem => context.goNamed(
              ShellBranch.home.nameOf(Routes.journal),
            ),
            _ => _navigateToItem(index),
          },
          page: Column(
            children: [
              ?notice,
              Expanded(
                child: KeyboardOverlap(
                  coveredBelow: _coveredBelow,
                  removeTop: hasBanner,
                  child: AppUpdateHost(
                    child: LetterHost(child: widget.shell),
                  ),
                ),
              ),
            ],
          ),
          player: SizeReporter(
            onHeight: (height) {
              _coveredBelow.value = height;
              if (mounted) rondoBarExtent.value = height;
            },
            child: const BottomPlayer(),
          ),
        ),
      );
    }

    // The bar floats over the pages, which get its height as bottom padding
    // and scroll behind it. The keyboard covers the bar.
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: Column(
              children: [
                ?notice,
                Expanded(
                  child: BarOverlap(
                    barExtent: rondoBarExtent,
                    removeTop: hasBanner,
                    child: AppUpdateHost(
                      child: LetterHost(child: widget.shell),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Stack(
              children: [
                const Positioned.fill(child: RondoBarFade()),
                Padding(
                  padding: const EdgeInsets.only(top: RondoBarFade.above),
                  child: SizeReporter(
                    onHeight: (height) {
                      if (!mounted) return;
                      rondoBarExtent.value = height;
                    },
                    child: RondoBar(
                      player: const BottomPlayer(),
                      tabs: RondoTabs(
                        tabs: _tabs(S.of(context)),
                        selected: currentIndex,
                        onSelected: _navigateToItem,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
