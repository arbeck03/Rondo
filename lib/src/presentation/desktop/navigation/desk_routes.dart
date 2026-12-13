import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';

/// The destinations of the sidebar, in the order of ⌘1–5.
enum DeskSection {
  home('/home', DeskIcons.home),
  browse('/browse/albums', DeskIcons.browse),
  favourites('/favourites', DeskIcons.heart),
  downloads('/downloads', DeskIcons.download),
  stats('/stats', DeskIcons.stats);

  const DeskSection(this.path, this.icon);

  final String path;
  final DeskIcons icon;

  String get root => '/$name';

  String label(S s) => switch (this) {
    home => s.tabHome,
    browse => s.tabBrowse,
    favourites => s.favourites,
    downloads => s.tabDownloads,
    stats => s.stats,
  };
}

enum DeskBrowse {
  albums,
  artists,
  genres,
  playlists,
  songs;

  String get path => '/browse/$name';

  String label(S s) => switch (this) {
    albums => s.albums,
    artists => s.artists,
    genres => s.genres,
    playlists => s.playlists,
    songs => s.songs,
  };
}

enum DeskSettingsSection {
  servers,
  connection,
  home,
  interface,
  player,
  integrations,
  desktop,
  support,
  about;

  String get path => '/settings/$name';

  String label(S s) => switch (this) {
    servers => s.settingsServers,
    connection => s.settingsConnection,
    home => s.settingsHome,
    interface => s.settingsInterface,
    player => s.settingsPlayer,
    integrations => s.settingsIntegrations,
    desktop => s.settingsDesktop,
    support => s.settingsSupport,
    about => s.settingsAbout,
  };
}

/// Where the sidebar shows a page as: an item's page sits under its Browse
/// view, as on the boards.
String sidebarLocation(String location) {
  for (final (prefix, view) in const [
    ('/album/', DeskBrowse.albums),
    ('/artist/', DeskBrowse.artists),
    ('/playlist/', DeskBrowse.playlists),
    ('/genre/', DeskBrowse.genres),
  ]) {
    if (location.startsWith(prefix)) return view.path;
  }
  return location;
}
