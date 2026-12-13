import 'dart:ui' show AppExitResponse;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_router.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Manrope until the Interface setting says otherwise.
final deskFontProvider = Provider<AppFont>(
  (ref) =>
      ref.watch(
        appSettingsProvider.select((s) => s.containsKey(AppSetting.appFont)),
      )
      ? ref.watch(appFontProvider)
      : AppFont.manrope,
);

class DesktopApp extends ConsumerStatefulWidget {
  const DesktopApp({this.initialLocation = '/home', super.key});

  final String initialLocation;

  @override
  ConsumerState<DesktopApp> createState() => _DesktopAppState();
}

class _DesktopAppState extends ConsumerState<DesktopApp> {
  late final GoRouter _router;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _router = deskRouter(initialLocation: widget.initialLocation);
    _lifecycle = AppLifecycleListener(onExitRequested: _onExit);
  }

  Future<AppExitResponse> _onExit() async {
    await ref
        .read(playbackProvider.notifier)
        .reportExit()
        .timeout(const Duration(seconds: 3), onTimeout: () {});
    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Rondo',
    theme: Themes.of(
      ref.watch(colorThemeProvider),
      font: ref.watch(deskFontProvider),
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
  );
}
