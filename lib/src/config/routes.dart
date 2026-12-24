import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

enum Routes {
  login('/login'),
  addServer('/add-server'),
  library('/library'),
  settings('settings'),
  settingsSection('section/:section'),
  downloads('downloads'),
  pack('pack'),
  saving('saving'),
  health('check-up'),
  healthList('check-up-list'),
  home('/home'),
  browse('/browse'),
  album('album'),
  artist('artist'),
  artistPopular('artist-popular'),
  artistDiscography('artist-discography'),
  catalogArtist('catalog-artist'),
  catalogAlbum('catalog-album'),
  genre('genre'),
  palette('palette'),
  queueCache('queue-cache'),
  tasteProfile('taste-profile'),
  devQueues('dev-queues'),
  playlist('playlist'),
  favourites('favourites'),
  favouriteSongs('favourite-songs'),
  onRepeat('on-repeat'),
  onTheWay('on-the-way'),
  instantMix('instant-mix'),
  generatedPlaylist('generated-playlist'),
  stats('stats'),
  comesBack('comes-back'),
  playedAlbums('played/:order'),
  journal('journal'),
  year('year'),
  search('/search');

  const Routes(this.path);

  final String path;
}

/// The three tabs of the bar, in their order there. Each keeps its own
/// stack of pages.
enum ShellBranch {
  home(Routes.home),
  library(Routes.browse),
  search(Routes.search);

  const ShellBranch(this.root);

  final Routes root;

  /// The tab a [location] belongs to; Library for pages outside the tabs.
  static ShellBranch of(String location) => values.firstWhere(
    (branch) => location.startsWith(branch.root.path),
    orElse: () => library,
  );

  /// The name of a [contentRoutes] page inside this tab: a route name can
  /// exist only once.
  String nameOf(Routes route) => switch (this) {
    library => route.name,
    _ => '$name${route.name[0].toUpperCase()}${route.name.substring(1)}',
  };
}

/// The pages that open inside whichever tab they are reached from.
const contentRoutes = {
  Routes.album,
  Routes.artist,
  Routes.artistPopular,
  Routes.artistDiscography,
  Routes.catalogArtist,
  Routes.catalogAlbum,
  Routes.playlist,
  Routes.genre,
  Routes.generatedPlaylist,
  Routes.instantMix,
  Routes.onRepeat,
  Routes.onTheWay,
  Routes.stats,
  Routes.comesBack,
  Routes.playedAlbums,
  Routes.journal,
  Routes.year,
  Routes.favourites,
  Routes.favouriteSongs,
};

/// The name of [route] in the tab [context] is in.
String branchAwareName(BuildContext context, Routes route) =>
    contentRoutes.contains(route)
    ? ShellBranch.of(GoRouterState.of(context).matchedLocation).nameOf(route)
    : route.name;
