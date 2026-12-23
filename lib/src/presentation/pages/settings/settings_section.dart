import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';

enum SettingsSection {
  servers('Servers', RondoIcons.server),
  connection('Connection', RondoIcons.wifi),
  home('Home', RondoIcons.home),
  interface('Interface', RondoIcons.eye),
  player('Player', RondoIcons.volume),
  integrations('Integrations', RondoIcons.plug),
  about('About', RondoIcons.info);

  const SettingsSection(this.title, this.icon);

  final String title;
  final RondoIcons icon;

  String summary({required bool mobile}) => switch (this) {
    servers => 'Accounts and addresses',
    connection => 'Streaming quality, cache, downloads',
    home => 'Rows and pins on the home page',
    interface => 'Start page, browse lists, colours',
    player => 'Landscape player and lyrics',
    integrations => 'Scrobbling and artwork',
    about => 'App log, version',
  };

  static SettingsSection? byName(String? name) =>
      name == null ? null : values.asNameMap()[name];
}
