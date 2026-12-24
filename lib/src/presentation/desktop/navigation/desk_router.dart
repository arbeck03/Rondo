import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/navigation/auth_gate.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_album_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_artist_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/album_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/artist_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_item.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/genre_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/playlist_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/downloads_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/favourite_songs_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/favourites_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/gallery_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/home_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/journal_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/library_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/placeholder_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/search_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_page.dart';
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
/// library; after it, those send on to [start], read when it is needed.
GoRouter deskRouter({
  required AuthGateNotifier gate,
  String Function()? start,
}) {
  late final GoRouter router;

  GoRoute stateRoute(
    String path,
    Widget Function(BuildContext context, GoRouterState state) content,
  ) => GoRoute(
    path: path,
    pageBuilder: (context, state) => NoTransitionPage(
      key: const ValueKey('shell'),
      child: DesktopShell(
        router: router,
        location: state.uri.path,
        child: KeyedSubtree(
          key: ValueKey(state.uri.toString()),
          child: Builder(builder: (context) => content(context, state)),
        ),
      ),
    ),
  );

  GoRoute route(String path, Widget Function(BuildContext context) content) =>
      stateRoute(path, (context, _) => content(context));

  /// An item's page, by id; the item it was opened with shows at once.
  GoRoute detail(
    String path,
    ItemKind kind,
    Widget Function(LibraryItem item) page,
  ) => stateRoute(
    path,
    (context, state) => DetailFrame(
      kind: kind,
      id: state.pathParameters['id']!,
      initial: state.extra is LibraryItem ? state.extra! as LibraryItem : null,
      builder: (context, item) => page(item),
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
    redirect: (context, state) => gate.value.redirect(
      state.matchedLocation,
      start: start?.call() ?? '/home',
    ),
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
      route(DeskSection.favourites.path, (_) => const DeskFavouritesPage()),
      route(likedSongsPath, (_) => const DeskFavouriteSongsPage()),
      route(DeskSection.downloads.path, (_) => const DeskDownloadsPage()),
      route(DeskSection.stats.path, (_) => const DeskJournalPage()),
      for (final section in DeskSection.values)
        if (section != DeskSection.browse &&
            section != DeskSection.home &&
            section != DeskSection.favourites &&
            section != DeskSection.downloads &&
            section != DeskSection.stats)
          page(section.path, section.label, section.icon),
      for (final view in DeskBrowse.values)
        route(
          view.path,
          (_) => DeskBrowsePage(view: ItemList.values.byName(view.name)),
        ),
      for (final section in DeskSettingsSection.values)
        route(section.path, (_) => DeskSettingsPage(section: section)),
      stateRoute(
        '/search',
        (context, state) =>
            DeskSearchPage(query: state.uri.queryParameters['q'] ?? ''),
      ),
      stateRoute(
        onTheWayPath,
        (context, state) => const DeskOnTheWayPage(),
      ),
      stateRoute(
        '/catalog/artist/:source/:id',
        (context, state) => DeskCatalogueArtistPage(
          source: state.pathParameters['source']!,
          id: state.pathParameters['id']!,
          initial: state.extra is CatalogArtist
              ? state.extra! as CatalogArtist
              : null,
        ),
      ),
      stateRoute(
        '/catalog/album/:source/:id',
        (context, state) => DeskCatalogueAlbumPage(
          source: state.pathParameters['source']!,
          id: state.pathParameters['id']!,
          initial: state.extra is CatalogAlbum
              ? state.extra! as CatalogAlbum
              : null,
        ),
      ),
      detail(
        '/album/:id',
        ItemKind.album,
        (item) => DeskAlbumPage(album: item),
      ),
      detail(
        '/artist/:id',
        ItemKind.artist,
        (item) => DeskArtistPage(artist: item),
      ),
      detail(
        '/playlist/:id',
        ItemKind.playlist,
        (item) => DeskPlaylistPage(playlist: item),
      ),
      detail(
        '/genre/:id',
        ItemKind.genre,
        (item) => DeskGenrePage(genre: item),
      ),
      route('/gallery', (_) => const DeskGalleryPage()),
    ],
  );
}
