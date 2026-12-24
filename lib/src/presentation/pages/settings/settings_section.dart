import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';

enum SettingsSection {
  servers(RondoIcons.server),
  sound(RondoIcons.volume),
  quality(RondoIcons.wifi),
  storage(RondoIcons.download),
  look(RondoIcons.eye),
  home(RondoIcons.homeOutline),
  connections(RondoIcons.plug),
  privacy(RondoIcons.lock),
  about(RondoIcons.info);

  const SettingsSection(this.icon);

  final RondoIcons icon;

  String title(S s) => switch (this) {
    servers => s.servers,
    sound => s.sound,
    quality => s.qualityAndData,
    storage => s.storage,
    look => s.look,
    home => s.homeSection,
    connections => s.connections,
    privacy => s.privacy,
    about => s.about,
  };

  /// The large title of the page itself.
  /// About has the app's name for one.
  String? pageTitle(S s) => switch (this) {
    privacy => s.whoRondoTalksTo,
    about => null,
    _ => title(s),
  };

  /// What the page says under its title.
  String? note(S s) => switch (this) {
    connections => s.connectionsNote,
    home => s.homeRowsNote,
    privacy => s.fullListNote,
    _ => null,
  };

  static SettingsSection? byName(String? name) =>
      name == null ? null : values.asNameMap()[name];
}
