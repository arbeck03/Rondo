import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';

/// The destinations of the sidebar, in the order of ⌘1–4. Liked songs is
/// a playlist under Browse, not a section of its own.
enum DeskSection {
  home('/home', DeskIcons.home),
  browse('/browse/albums', DeskIcons.browse),
  downloads('/downloads', DeskIcons.download),
  stats('/stats', DeskIcons.stats);

  const DeskSection(this.path, this.icon);

  final String path;
  final DeskIcons icon;

  String get root => '/$name';

  String label(S s) => switch (this) {
    home => s.tabHome,
    browse => s.tabBrowse,
    downloads => s.tabDownloads,
    stats => s.stats,
  };
}

/// Browse, on the tab chosen in Settings › Interface.
String browsePath(WidgetRef ref) =>
    DeskBrowse.values
        .asNameMap()[ref.read(defaultBrowseTabProvider).name]
        ?.path ??
    DeskSection.browse.path;

/// Where the window opens: Home or Browse, as chosen in Settings.
String startPath(WidgetRef ref) =>
    ref.read(defaultStartPageProvider) == StartPage.browse
    ? browsePath(ref)
    : DeskSection.home.path;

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

  DeskIcons get icon => switch (this) {
    servers => DeskIcons.server,
    connection => DeskIcons.chain,
    home => DeskIcons.home,
    interface => DeskIcons.browse,
    player => DeskIcons.playback,
    integrations => DeskIcons.openOut,
    desktop => DeskIcons.monitor,
    support => DeskIcons.chat,
    about => DeskIcons.info,
  };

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
    ('/favourites/songs', DeskBrowse.playlists),
  ]) {
    if (location.startsWith(prefix)) return view.path;
  }
  return location;
}
