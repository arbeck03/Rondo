import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/presentation/pages/settings/about_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/connection_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/home_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/integrations_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/interface_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/player_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/servers_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

export 'settings_section.dart';

Widget settingsSectionBody(SettingsSection section) => switch (section) {
  SettingsSection.servers => const ServersSettings(),
  SettingsSection.connection => const ConnectionSettings(),
  SettingsSection.home => const HomeSettings(),
  SettingsSection.interface => const InterfaceSettings(),
  SettingsSection.player => const PlayerSettings(),
  SettingsSection.integrations => const IntegrationsSettings(),
  SettingsSection.about => const AboutSettings(),
};

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsSection _selected = SettingsSection.servers;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    final p = AppPalette.from(context);

    return Scaffold(
      backgroundColor: p.background,
      body: Padding(
        padding: EdgeInsets.only(top: padding.top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenTitle('Settings'),
            Expanded(
              child: device.isMobile
                  ? _sectionLinks(context, device)
                  : _masterDetail(const EdgeInsets.only(bottom: 26), 300),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLinks(BuildContext context, DeviceType device) => ListView(
    padding: const EdgeInsets.only(bottom: 22),
    children: [
      for (final section in SettingsSection.values)
        SettingsTile(
          icon: section.icon,
          title: section.title,
          subtitle: section.summary(mobile: device.isMobile),
          onTap: () => context.pushNamed(
            Routes.settingsSection.name,
            pathParameters: {'section': section.name},
          ),
        ),
    ],
  );

  Widget _masterDetail(EdgeInsets contentPadding, double listWidth) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: listWidth,
        child: ListView(
          padding: EdgeInsets.only(
            left: contentPadding.left,
            top: 8,
            bottom: contentPadding.bottom,
          ),
          children: [
            for (final section in SettingsSection.values)
              SettingsTile(
                icon: section.icon,
                title: section.title,
                value: section == _selected ? '•' : null,
                onTap: () => setState(() => _selected = section),
              ),
          ],
        ),
      ),
      const SizedBox(width: 24),
      Expanded(
        child: SingleChildScrollView(
          key: ValueKey(_selected),
          padding: EdgeInsets.only(
            right: contentPadding.right,
            bottom: contentPadding.bottom,
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: settingsSectionBody(_selected),
          ),
        ),
      ),
    ],
  );
}

class SettingsSectionPage extends StatelessWidget {
  const SettingsSectionPage({required this.section, super.key});

  final SettingsSection section;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return ScrollablePageScaffold(
      useGradientBackground: false,
      backgroundColor: p.background,
      navigationBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                padding: EdgeInsets.zero,
                icon: RondoIcon(RondoIcons.back, size: 22, color: p.text),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    section.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                      color: p.text,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
        ),
      ),
      contentPadding: const EdgeInsets.only(bottom: 30),
      slivers: [SliverToBoxAdapter(child: settingsSectionBody(section))],
    );
  }
}
