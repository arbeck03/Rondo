import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/about_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/connection_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/desktop_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/home_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/integrations_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/interface_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/player_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/servers_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/support_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// `D-Set…`: "Settings", the list of sections, and the chosen one beside it.
class DeskSettingsPage extends StatelessWidget {
  const DeskSettingsPage({required this.section, super.key});

  final DeskSettingsSection section;

  Widget _body() => switch (section) {
    DeskSettingsSection.servers => const ServersSection(),
    DeskSettingsSection.connection => const ConnectionSection(),
    DeskSettingsSection.home => const HomeSection(),
    DeskSettingsSection.interface => const InterfaceSection(),
    DeskSettingsSection.player => const PlayerSection(),
    DeskSettingsSection.integrations => const IntegrationsSection(),
    DeskSettingsSection.desktop => const DesktopSection(),
    DeskSettingsSection.support => const SupportSection(),
    DeskSettingsSection.about => const AboutSection(),
  };

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return SingleChildScrollView(
      key: PageStorageKey(section),
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide,
        DeskMetrics.contentBottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 40,
        children: [
          SizedBox(
            width: 200,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  // The board's title sits 4 px lower; the list 6 px.
                  padding: const EdgeInsets.only(top: 4, bottom: 20),
                  child: Semantics(
                    header: true,
                    child: Text(
                      s.tabSettings,
                      style: DeskText.pageTitle.copyWith(color: palette.text),
                    ),
                  ),
                ),
                for (final item in DeskSettingsSection.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: _NavItem(section: item, current: item == section),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _body(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.section, required this.current});

  final DeskSettingsSection section;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final label = section.label(S.of(context));
    return DeskPressable(
      label: label,
      selected: current,
      onPressed: () => context.go(section.path),
      builder: (context, hovered) => Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: current
              ? palette.raised
              : hovered
              ? hoverFill(palette)
              : null,
          borderRadius: BorderRadius.circular(DeskRadius.button),
        ),
        child: Row(
          spacing: 12,
          children: [
            DeskIcon(
              section.icon,
              size: 18,
              color: current ? palette.text : palette.muted,
            ),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.menu.copyWith(
                  fontSize: 14,
                  fontWeight: current ? FontWeight.w700 : FontWeight.w600,
                  color: current ? palette.text : palette.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
