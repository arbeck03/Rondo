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
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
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
    if (TabletLayout.of(context)) return _tabletLayout(p, padding);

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

  /// Tablet landscape (`design/tablet/Settings.dc.html`): the sections on
  /// the left, the open one on the right under its name.
  Widget _tabletLayout(AppPalette p, EdgeInsets padding) => Scaffold(
    backgroundColor: p.background,
    body: TabletTwoPane(
      side: ListView(
        padding: EdgeInsets.fromLTRB(28, 24 + padding.top, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 0, 16),
            child: Semantics(
              header: true,
              child: Text(
                'Settings',
                style: RondoText.screenTitle.copyWith(
                  fontSize: 32,
                  height: 1.2,
                  color: p.text,
                ),
              ),
            ),
          ),
          for (final section in SettingsSection.values)
            _TabletSectionTile(
              title: section.title,
              subtitle: section.summary(mobile: false),
              selected: section == _selected,
              onTap: () => setState(() => _selected = section),
            ),
        ],
      ),
      content: SingleChildScrollView(
        key: ValueKey(_selected),
        padding: EdgeInsets.fromLTRB(16, 24 + padding.top, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 0, 12),
              child: Semantics(
                header: true,
                child: Text(
                  _selected.title,
                  style: RondoText.screenTitle.copyWith(
                    fontSize: 26,
                    height: 1.2,
                    color: p.text,
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: settingsSectionBody(_selected),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _sectionLinks(BuildContext context, DeviceType device) => ListView(
    padding: EdgeInsets.only(bottom: barInset(context)),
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

/// A section of the tablet settings list: name and summary, a chevron, the
/// open one on a raised, rounded background.
class _TabletSectionTile extends StatelessWidget {
  const _TabletSectionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? p.raised : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                          color: p.text,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                          color: p.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                RondoIcon(RondoIcons.chevronRight, size: 20, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
