import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/navigation/auth_gate.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/gallery_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/home_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/library_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/placeholder_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/sign_in_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/welcome_layout.dart';
import 'package:jplayer/src/presentation/desktop/shell/bare_window.dart';
import 'package:jplayer/src/presentation/desktop/shell/desktop_shell.dart';

/// The desktop's own routes. Paths carry everything a page needs, so back and
/// forward can replay them.
///
/// Every route builds the same page, the shell, with other content. A nested
/// navigator would hold the keyboard focus inside the content.
///
/// Before sign-in, [gate] keeps the window on the splash, Sign in or Select
/// library; after it, those send on to [start].
GoRouter deskRouter({
  required AuthGateNotifier gate,
  String start = '/home',
}) {
  late final GoRouter router;

  GoRoute route(String path, Widget Function(BuildContext context) content) =>
      GoRoute(
        path: path,
        pageBuilder: (context, state) => NoTransitionPage(
          key: const ValueKey('shell'),
          child: DesktopShell(
            router: router,
            location: state.uri.path,
            child: KeyedSubtree(
              key: ValueKey(state.uri.toString()),
              child: Builder(builder: content),
            ),
          ),
        ),
      );

  GoRoute page(String path, String Function(S s) title, DeskIcons icon) =>
      route(
        path,
        (context) =>
            DeskPlaceholderPage(title: title(S.of(context)), icon: icon),
      );

  GoRoute bare(String path, Widget Function(BuildContext context) content) =>
      GoRoute(
        path: path,
        pageBuilder: (context, state) => NoTransitionPage(
          key: ValueKey(path),
          child: DeskBareWindow(child: Builder(builder: content)),
        ),
      );

  return router = GoRouter(
    initialLocation: '/',
    refreshListenable: gate,
    redirect: (context, state) =>
        gate.value.redirect(state.matchedLocation, start: start),
    routes: [
      bare('/', (_) => const DeskSplashPage()),
      bare('/login', (_) => const DeskSignInPage()),
      bare('/library', (_) => const DeskLibraryPage()),
      bare(
        '/add-server',
        (context) => DeskSignInPage(
          adding: true,
          onCancel: () =>
              router.canPop() ? router.pop() : router.go(DeskSection.home.path),
        ),
      ),
      route(DeskSection.home.path, (_) => const DeskHomePage()),
      for (final section in DeskSection.values)
        if (section != DeskSection.browse && section != DeskSection.home)
          page(section.path, section.label, section.icon),
      for (final view in DeskBrowse.values)
        page(view.path, view.label, DeskIcons.browse),
      for (final section in DeskSettingsSection.values)
        page(section.path, section.label, DeskIcons.settings),
      page('/search', (s) => s.searchPlaceholder, DeskIcons.search),
      route('/gallery', (_) => const DeskGalleryPage()),
    ],
  );
}
