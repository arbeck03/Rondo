import 'dart:async' show scheduleMicrotask, unawaited;
import 'dart:ui' show AppExitResponse;

import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/app_icon.dart';
import 'package:jplayer/src/core/platform/widget_tap.dart';
import 'package:jplayer/src/core/ui_scale.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/cast_failure_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/forward_cache_provider.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';
import 'package:jplayer/src/domain/providers/library_keeper_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_import_watcher.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/offline_edits_provider.dart';
import 'package:jplayer/src/domain/providers/outside_contacts_provider.dart';
import 'package:jplayer/src/domain/providers/play_queue_sync_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/domain/providers/save_later_provider.dart';
import 'package:jplayer/src/domain/providers/skip_recorder_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/system_volume_provider.dart';
import 'package:jplayer/src/presentation/pages/setup/setup_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/bar_messenger.dart';
import 'package:jplayer/src/presentation/widgets/landscape_player.dart';
import 'package:jplayer/src/presentation/widgets/octo_settings.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';
import 'package:jplayer/src/presentation/widgets/volume_hud.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/screen_factory.dart';

class App extends ConsumerStatefulWidget {
  const App({
    required this.screenFactory,
    this.initialRoute,
    super.key,
  });

  final ScreenFactory screenFactory;
  final String? initialRoute;

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> with WidgetsBindingObserver {
  late final GoRouter _router;
  final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final _authState = ValueNotifier<bool?>(null);
  LibraryItem? _selectedLibrary;
  AppLifecycleListener? _lifecycleListener;
  var _playbackRestoreStarted = false;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authProvider);
    _authState.value = auth.hasError ? false : auth.valueOrNull;
    _selectedLibrary = ref.read(currentLibraryProvider).valueOrNull;
    if (_selectedLibrary != null) {
      _maybeRestorePlayback();
    }
    initRoutes();
    WidgetsBinding.instance.addObserver(this);
    _watchDayRollover();
    WidgetTap.listen((target) => unawaited(_onWidgetTap(target)));
    ref.listenManual(outsideHostsProvider, (_, _) {}, fireImmediately: true);
    ref.listenManual(uiSizeProvider, (_, size) {
      if (WidgetsBinding.instance case final UiScale binding) {
        binding.uiScale = size / 100;
      }
    }, fireImmediately: true);
    ref.listenManual(
      launcherIconProvider,
      (_, theme) => unawaited(AppIcon.follow(theme)),
      fireImmediately: true,
    );
  }

  /// Opens the album of a home screen widget, or goes on with what was left
  /// halfway. Something that isn't there any more just opens the app.
  Future<void> _onWidgetTap(String target) async {
    final split = target.indexOf(':');
    final id = target.substring(split + 1);
    if (await ref.read(authProvider.future) != true || !mounted) return;
    if (target.substring(0, split) == 'resume') {
      final point = ref
          .read(jumpBackInProvider)
          .firstWhereOrNull((point) => point.item.id == id);
      if (point == null) return;
      try {
        await ref.read(setPlaybackProvider.notifier).resume(point);
      } on Object catch (error) {
        debugPrint('[HomeWidget] resume failed: $error');
      }
      return;
    }
    final album = (await ref.read(
      comesBackProvider.future,
    )).firstWhereOrNull((entry) => entry.album.id == id)?.album;
    if (album == null || !mounted) return;
    _router.goNamed(Routes.home.name);
    unawaited(
      _router.pushNamed(
        ShellBranch.home.nameOf(Routes.album),
        extra: {'album': album},
      ),
    );
  }

  void _checkDayRollover() {
    scheduleMicrotask(() {
      if (!mounted) return;
      ref.read(currentDayProvider.notifier).check();
    });
  }

  void _watchDayRollover() {
    _checkDayRollover();
    _lifecycleListener = AppLifecycleListener(
      onResume: _checkDayRollover,
      onExitRequested: _onExitRequested,
    );
    _router.routerDelegate.addListener(_checkDayRollover);
  }

  Future<AppExitResponse> _onExitRequested() async {
    await ref
        .read(playbackProvider.notifier)
        .reportExit()
        .timeout(const Duration(seconds: 3), onTimeout: () {});
    return AppExitResponse.exit;
  }

  void _maybeRestorePlayback() {
    if (_playbackRestoreStarted) return;
    _playbackRestoreStarted = true;
    unawaited(_restorePlaybackWhenAuthReady());
  }

  Future<void> _restorePlaybackWhenAuthReady() async {
    try {
      final authed = await ref.read(authProvider.future);
    } on Object catch (e) {
      return;
    }
    if (!mounted) return;
    final user = ref.read(currentUserProvider);
    final baseUrl = ref.read(baseUrlProvider);
    await ref.read(playbackProvider.notifier).tryRestore();
  }

  void initRoutes() {
    _router = GoRouter(
      initialLocation: '/',
      navigatorKey: _rootNavigatorKey,
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: widget.screenFactory.initialPage,
        ),
        GoRoute(
          path: Routes.login.path,
          name: Routes.login.name,
          pageBuilder: widget.screenFactory.loginPage,
        ),
        GoRoute(
          path: Routes.addServer.path,
          name: Routes.addServer.name,
          pageBuilder: widget.screenFactory.addServerPage,
        ),
        GoRoute(
          path: Routes.library.path,
          name: Routes.library.name,
          pageBuilder: widget.screenFactory.libraryPage,
        ),
        StatefulShellRoute.indexedStack(
          pageBuilder: widget.screenFactory.mainPage,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.home.path,
                  name: Routes.home.name,
                  pageBuilder: widget.screenFactory.homePage,
                  routes: [
                    ..._contentRoutes(ShellBranch.home),
                    _settingsRoute(),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.browse.path,
                  name: Routes.browse.name,
                  pageBuilder: widget.screenFactory.browsePage,
                  routes: [
                    ..._contentRoutes(ShellBranch.library),
                    GoRoute(
                      path: Routes.downloads.path,
                      name: Routes.downloads.name,
                      pageBuilder: widget.screenFactory.downloadsPage,
                      routes: [
                        GoRoute(
                          path: Routes.pack.path,
                          name: Routes.pack.name,
                          pageBuilder: widget.screenFactory.packPage,
                        ),
                        GoRoute(
                          path: Routes.saving.path,
                          name: Routes.saving.name,
                          pageBuilder: widget.screenFactory.savingPage,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.search.path,
                  name: Routes.search.name,
                  pageBuilder: widget.screenFactory.searchPage,
                  routes: _contentRoutes(ShellBranch.search),
                ),
              ],
            ),
          ],
        ),
      ],
      redirect: (context, router) async {
        final authenticated = _authState.value;
        final location = router.matchedLocation;
        final loginRoute = Routes.login.path;
        if (authenticated == null) return '/'; // If auth state is unknown
        if (!authenticated && location != loginRoute) return loginRoute;
        if (authenticated && (location == loginRoute || location == '/')) {
          final initialRoute = widget.initialRoute ?? '/';
          if (initialRoute != '/' && initialRoute != loginRoute) {
            return initialRoute;
          } else if (ref.read(setupUnderWayProvider)) {
            return Routes.library.path;
          } else if (_selectedLibrary != null) {
            return switch (ref.read(defaultStartPageProvider)) {
              StartPage.home => Routes.home.path,
              StartPage.browse => Routes.browse.path,
            };
          } else {
            return Routes.library.path;
          }
        }

        return null;
      },
      refreshListenable: _authState,
    );
  }

  /// The pages every tab can open, named for [branch].
  List<GoRoute> _contentRoutes(ShellBranch branch) {
    final screens = widget.screenFactory;
    GoRoute page(
      Routes route,
      GoRouterPageBuilder builder, [
      List<GoRoute> routes = const [],
    ]) => GoRoute(
      path: route.path,
      name: branch.nameOf(route),
      pageBuilder: builder,
      routes: routes,
    );
    return [
      page(Routes.album, screens.albumPage),
      page(Routes.artist, screens.artistPage),
      page(Routes.artistPopular, screens.artistPopularPage),
      page(Routes.artistDiscography, screens.artistDiscographyPage),
      page(Routes.catalogArtist, screens.catalogArtistPage),
      page(Routes.catalogAlbum, screens.catalogAlbumPage),
      page(Routes.playlist, screens.playlistPage),
      page(Routes.genre, screens.genrePage),
      page(Routes.generatedPlaylist, screens.generatedPlaylistPage),
      page(Routes.instantMix, screens.instantMixPage),
      page(Routes.onRepeat, screens.onRepeatPage),
      page(Routes.onTheWay, screens.onTheWayPage),
      page(Routes.stats, screens.statsPage),
      page(Routes.comesBack, screens.comesBackPage),
      page(Routes.playedAlbums, screens.playedAlbumsPage),
      page(Routes.journal, screens.journalPage),
      page(Routes.year, screens.yearPage),
      page(Routes.favourites, screens.favouritesPage, [
        page(Routes.favouriteSongs, screens.favouriteSongsPage),
      ]),
    ];
  }

  /// Settings open from Home and stay in its tab.
  GoRoute _settingsRoute() {
    final screens = widget.screenFactory;
    GoRoute page(Routes route, GoRouterPageBuilder builder) => GoRoute(
      path: route.path,
      name: route.name,
      pageBuilder: builder,
    );
    return GoRoute(
      path: Routes.settings.path,
      name: Routes.settings.name,
      pageBuilder: screens.settingsPage,
      routes: [
        page(Routes.settingsSection, screens.settingsSectionPage),
        page(Routes.palette, screens.palettePage),
        page(Routes.queueCache, screens.queueCachePage),
        page(Routes.health, screens.checkUpPage),
        page(Routes.healthList, screens.checkUpListPage),
        page(Routes.tasteProfile, screens.tasteProfilePage),
        page(Routes.devQueues, screens.devQueuesPage),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(authProvider, (previous, next) {
        if (next.hasError) {
          _authState.value = false;
        } else {
          _authState.value = next.value;
        }
      })
      ..listen(currentLibraryProvider, (previous, next) {
        _selectedLibrary = next.valueOrNull;
        if (next.valueOrNull != null) {
          _maybeRestorePlayback();
        }
      })
      ..listen(forwardCacheProvider, (_, _) {})
      ..listen(infinitePlayProvider, (_, _) {})
      ..listen(driftProvider, (_, _) {})
      ..listen(soundUpdatesProvider, (_, _) {})
      ..listen(skipRecorderProvider, (_, _) {})
      ..listen(recommenderProvider, (_, _) {})
      ..listen(downloadSyncProvider, (_, _) {})
      ..listen(saveLaterProvider, (_, _) {})
      ..listen(autoSaverProvider, (_, _) {})
      ..listen(homeAgainProvider, (_, count) {
        final context = _rootNavigatorKey.currentContext;
        if (count == null || context == null) return;
        final s = S.of(context);
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(s.homeAgain(s.albumCount(count)))),
        );
      })
      ..listen(offlineEditsSenderProvider, (_, _) {})
      ..listen(libraryKeeperProvider, (_, _) {})
      ..listen(playQueueSyncProvider, (_, _) {})
      ..listen(likesMovedProvider, (previous, next) {
        if (next == 0) return;
        ref.read(likesMovedProvider.notifier).state = 0;
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(
              S.current.likesMoved(next),
            ),
            duration: const Duration(seconds: 6),
          ),
        );
      })
      ..listen(smartPlaylistPrefetchProvider, (_, _) {})
      ..listen(onTheWayResumeProvider, (_, _) {})
      ..listen(downloadProblemProvider, (previous, next) {
        if (next == null) return;
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(next), duration: const Duration(seconds: 10)),
        );
        ref.read(downloadProblemProvider.notifier).state = null;
      })
      ..listen(castFailureProvider, (previous, next) {
        if (next == null) return;
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(next.message),
            duration: const Duration(seconds: 8),
          ),
        );
        ref.read(castFailureProvider.notifier).clear();
      })
      ..listen(octoNoticeProvider, (previous, next) {
        if (next == null) return;
        ref.read(octoNoticeProvider.notifier).state = null;
        final retry = next.retry;
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(next.message),
            // With an action it would otherwise stay until dismissed.
            persist: false,
            duration: Duration(seconds: retry == null ? 4 : 8),
            action: retry == null
                ? null
                : SnackBarAction(label: 'Retry', onPressed: retry),
          ),
        );
        final context = _rootNavigatorKey.currentContext;
        if (next.message == octoPasswordMessage && context != null) {
          unawaited(
            ServiceSheet.show(context, const OctoPasswordForm()),
          );
        }
      });

    return MaterialApp.router(
      theme: Themes.of(
        ref.watch(colorThemeProvider),
        font: ref.watch(appFontProvider),
      ),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        DefaultWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        S.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      routerConfig: _router,
      builder: (context, child) {
        final theme = Theme.of(context);

        SystemChrome.setSystemUIOverlayStyle(
          switch (theme.brightness) {
            Brightness.dark => SystemUiOverlayStyle.light,
            Brightness.light => SystemUiOverlayStyle.dark,
          },
        );

        final body = supportsLandscapePlayer
            // Over the pages, but its menus lead to them.
            ? InheritedGoRouter(
                goRouter: _router,
                child: LandscapePlayerScope(child: child!),
              )
            : child!;
        final app = BarMessenger(
          key: _scaffoldMessengerKey,
          child: !ref.watch(usesSystemVolumeProvider) && !kDebugMode
              ? body
              : Stack(
                  children: [
                    Positioned.fill(child: body),
                    const Positioned.fill(child: VolumeHud()),
                  ],
                ),
        );
        final size = ref.watch(uiSizeProvider);
        return MediaQuery(
          data: WidgetsBinding.instance is UiScale
              ? scaledMediaQuery(MediaQuery.of(context), size / 100)
              : MediaQuery.of(context),
          child: app,
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.routerDelegate.removeListener(_checkDayRollover);
    _lifecycleListener?.dispose();
    _authState.dispose();
    super.dispose();
  }
}
