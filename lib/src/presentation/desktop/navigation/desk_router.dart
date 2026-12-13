import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/gallery_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/placeholder_page.dart';
import 'package:jplayer/src/presentation/desktop/shell/desktop_shell.dart';

/// The desktop's own routes. Paths carry everything a page needs, so back and
/// forward can replay them.
///
/// Every route builds the same page, the shell, with other content. A nested
/// navigator would hold the keyboard focus inside the content.
GoRouter deskRouter({String initialLocation = '/home'}) {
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

  return router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      for (final section in DeskSection.values)
        if (section != DeskSection.browse)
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
