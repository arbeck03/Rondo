import 'dart:async' show scheduleMicrotask, unawaited;
import 'dart:ui' show AppExitResponse;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/update/update_check.dart';
import 'package:jplayer/src/domain/providers/cast_failure_provider.dart';
import 'package:jplayer/src/domain/providers/outside_contacts_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/skip_recorder_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/input_mode.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/auth_gate.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_router.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/forget_servers.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/server_watch.dart';
import 'package:jplayer/src/presentation/desktop/system/system_host.dart';
import 'package:jplayer/src/presentation/desktop/system/window_scale.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/octo_settings.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

/// Onest until the Interface setting says otherwise.
final deskFontProvider = Provider<AppFont>(
  (ref) =>
      ref.watch(
        appSettingsProvider.select((s) => s.containsKey(AppSetting.appFont)),
      )
      ? ref.watch(appFontProvider)
      : AppFont.onest,
);

/// The app theme on [deskPalette].
final deskThemeProvider = Provider<ThemeData>(
  (ref) {
    final font = Themes.fontFamily(ref.watch(deskFontProvider));
    final theme = Themes.build(
      deskPalette(ref.watch(colorThemeProvider)),
      font,
    );
    // The shared tooltip names no font, so the system's would show.
    final tooltip = theme.tooltipTheme;
    return theme.copyWith(
      tooltipTheme: tooltip.copyWith(
        textStyle: tooltip.textStyle?.copyWith(fontFamily: font),
      ),
    );
  },
);

class DesktopApp extends ConsumerStatefulWidget {
  const DesktopApp({
    this.start,
    this.backgroundWork = true,
    this.system = false,
    super.key,
  });

  /// Where the window opens once signed in; by default the start page
  /// chosen in Settings › Interface.
  final String? start;

  /// Runs the phone's background work (forward cache, downloads sync,
  /// recommendations). Widget tests turn it off.
  final bool backgroundWork;

  /// The tray, window closing and notifications; only in the real app.
  final bool system;

  @override
  ConsumerState<DesktopApp> createState() => _DesktopAppState();
}

class _DesktopAppState extends ConsumerState<DesktopApp> {
  late final GoRouter _router;
  late final AppLifecycleListener _lifecycle;
  final ValueNotifier<AuthGate> _gate = AuthGateNotifier(AuthGate.unknown);
  var _playbackRestoreStarted = false;

  @override
  void initState() {
    super.initState();
    DeskInput.watch();
    _updateGate();
    _router = deskRouter(
      gate: _gate,
      start: () => widget.start ?? startPath(ref),
    );
    _lifecycle = AppLifecycleListener(
      onResume: _checkDay,
      onExitRequested: _onExit,
    );
    _router.routerDelegate.addListener(_checkDay);
    _checkDay();
  }

  void _updateGate() {
    final auth = ref.read(authProvider);
    final library = ref.read(currentLibraryProvider).valueOrNull;
    final signedIn = auth.hasError ? false : auth.valueOrNull;
    _gate.value = switch (signedIn) {
      null => AuthGate.unknown,
      false => AuthGate.signedOut,
      true when library == null => AuthGate.noLibrary,
      true => AuthGate.ready,
    };
    if (_gate.value == AuthGate.ready) _maybeRestorePlayback();
  }

  void _checkDay() => scheduleMicrotask(() {
    if (mounted) ref.read(currentDayProvider.notifier).check();
  });

  void _maybeRestorePlayback() {
    if (_playbackRestoreStarted) return;
    _playbackRestoreStarted = true;
    unawaited(_restorePlayback());
  }

  Future<void> _restorePlayback() async {
    try {
      await ref.read(authProvider.future);
    } on Object {
      return;
    }
    if (!mounted) return;
    await ref.read(playbackProvider.notifier).tryRestore();
  }

  Future<AppExitResponse> _onExit() async {
    if (widget.backgroundWork && ref.read(playbackProvider).status.isPlaying) {
      await ref
          .read(playQueueSyncProvider)
          .save()
          .timeout(const Duration(seconds: 2), onTimeout: () {});
    }
    await ref
        .read(playbackProvider.notifier)
        .reportExit()
        .timeout(const Duration(seconds: 3), onTimeout: () {});
    await ForgetServers.of(ref).forgetAll().timeout(
      const Duration(seconds: 5),
      onTimeout: () {},
    );
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.routerDelegate.removeListener(_checkDay);
    _router.dispose();
    _gate.dispose();
    super.dispose();
  }

  void _notice(String message, {VoidCallback? retry, bool problem = false}) {
    final overlay = _router.routerDelegate.navigatorKey.currentState?.overlay;
    if (overlay != null) {
      showDeskToast(
        overlay.context,
        message,
        onAction: retry,
        problem: problem || retry != null,
      );
    }
  }

  /// The same background work as on the phone.
  void _listenInBackground() => ref
    ..listen(forwardCacheProvider, (_, _) {})
    ..listen(outsideHostsProvider, (_, _) {})
    ..listen(infinitePlayProvider, (_, _) {})
    ..listen(serverWatchProvider, (_, _) {})
    ..listen(driftProvider, (_, _) {})
    ..listen(tripProvider, (_, _) {})
    ..listen(homeAgainProvider, (_, count) {
      if (count == null || count == 0) return;
      ref.read(homeAgainProvider.notifier).state = null;
      _notice(S.current.homeAgain(S.current.albumCount(count)));
    })
    ..listen(soundUpdatesProvider, (_, _) {})
    ..listen(skipRecorderProvider, (_, _) {})
    ..listen(recommenderProvider, (_, _) {})
    ..listen(downloadSyncProvider, (_, _) {})
    ..listen(offlineEditsSenderProvider, (_, _) {})
    // Known before the first menu asks which songs are saved.
    ..listen(savedSongIdsProvider, (_, _) {})
    ..listen(libraryKeeperProvider, (_, _) {})
    ..listen(playQueueSyncProvider, (_, _) {})
    ..listen(likesMovedProvider, (_, next) {
      if (next == 0) return;
      ref.read(likesMovedProvider.notifier).state = 0;
      _notice(
        S.current.likesMoved(next),
      );
    })
    ..listen(smartPlaylistPrefetchProvider, (_, _) {})
    ..listen(downloadProblemProvider, (_, next) {
      if (next == null) return;
      _notice(next);
      ref.read(downloadProblemProvider.notifier).state = null;
    })
    ..listen(castFailureProvider, (_, next) {
      if (next == null) return;
      _notice(next.message);
      ref.read(castFailureProvider.notifier).clear();
    })
    // Octo's messages; a refused login asks for the password again.
    ..listen(octoNoticeProvider, (_, next) {
      if (next == null) return;
      ref.read(octoNoticeProvider.notifier).state = null;
      _notice(next.message, retry: next.retry, problem: true);
      final context = _router.routerDelegate.navigatorKey.currentContext;
      if (next.message == octoPasswordMessage && context != null) {
        unawaited(
          showDeskForm<void>(
            context,
            builder: (_) => const OctoPasswordForm(),
          ),
        );
      }
    })
    // The daily update check (Settings › Desktop) says once when a newer
    // release is out.
    ..listen(updateCheckProvider, (previous, next) {
      if (next.status != UpdateCheckStatus.available ||
          previous?.status == UpdateCheckStatus.available) {
        return;
      }
      final context = _router.routerDelegate.navigatorKey.currentContext;
      if (context == null) return;
      _notice(S.of(context).updateAvailable(next.update!.version));
    });

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(authProvider, (_, _) => _updateGate())
      ..listen(currentLibraryProvider, (_, _) => _updateGate());
    if (widget.backgroundWork) _listenInBackground();

    final scale =
        ref.watch(desktopSettingsProvider.select((d) => d.scale)) / 100;
    final binding = WidgetsBinding.instance;
    final scales = binding is WindowScale;
    if (binding case final WindowScale window when window.scale != scale) {
      // The view may not change while it is being built.
      scheduleMicrotask(() => window.scale = scale);
    }

    return MaterialApp.router(
      title: 'Rondo',
      theme: ref.watch(deskThemeProvider),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        DefaultWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        S.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      routerConfig: _router,
      builder: (context, child) => MediaQuery(
        data: scales
            ? scaledMediaQuery(MediaQuery.of(context), scale)
            : MediaQuery.of(context),
        child: SongRowSize(
          dense: ref.watch(
            desktopSettingsProvider.select((d) => d.compactRows),
          ),
          child: DeskSystemHost(enabled: widget.system, child: child!),
        ),
      ),
    );
  }
}
