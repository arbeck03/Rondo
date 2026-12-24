import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';

/// The destinations of the sidebar, in the order of ⌘1–5.
enum DeskSection {
  home('/home', DeskIcons.home),
  browse('/browse/albums', DeskIcons.library),
  favourites('/favourites', DeskIcons.heart),
  downloads('/downloads', DeskIcons.download),
  stats('/stats', DeskIcons.journal);

  const DeskSection(this.path, this.icon);

  final String path;
  final DeskIcons icon;

  String get root => '/$name';

  String label(S s) => switch (this) {
    home => s.tabHome,
    browse => s.library,
    favourites => s.favourites,
    downloads => s.onThisComputer,
    stats => s.journal,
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
  playlists,
  songs,
  genres;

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
  servers(DeskIcons.server),
  sound(DeskIcons.volume),
  quality(DeskIcons.download),
  look(DeskIcons.eye),
  home(DeskIcons.home),
  connections(DeskIcons.plug),
  desktop(DeskIcons.monitor),
  privacy(DeskIcons.lock),
  checkUp(DeskIcons.pulse),
  about(DeskIcons.info);

  const DeskSettingsSection(this.icon);

  final DeskIcons icon;

  String get path => '/settings/$name';

  String label(S s) => switch (this) {
    servers => s.settingsServers,
    sound => s.settingsSound,
    quality => s.settingsQuality,
    look => s.look,
    home => s.settingsHome,
    connections => s.settingsConnections,
    desktop => s.settingsDesktop,
    privacy => s.privacy,
    checkUp => s.checkUp,
    about => s.settingsAbout,
  };
}

/// Where the sidebar shows a page as: an item's page sits under its Library
/// view.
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
