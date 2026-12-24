import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/about_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/check_up_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/connections_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/desktop_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/home_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/look_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/privacy_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/quality_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/servers_section.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_index.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/sound_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Settings: a search field and the pages on the left, the chosen page or
/// what the search finds beside them.
class DeskSettingsPage extends StatefulWidget {
  const DeskSettingsPage({required this.section, super.key});

  final DeskSettingsSection section;

  @override
  State<DeskSettingsPage> createState() => _DeskSettingsPageState();
}

class _DeskSettingsPageState extends State<DeskSettingsPage> {
  final _search = TextEditingController();

  @override
  void didUpdateWidget(DeskSettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section != widget.section) _search.clear();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _body() => switch (widget.section) {
    DeskSettingsSection.servers => const ServersSection(),
    DeskSettingsSection.sound => const SoundSection(),
    DeskSettingsSection.quality => const QualitySection(),
    DeskSettingsSection.look => const LookSection(),
    DeskSettingsSection.home => const HomeSection(),
    DeskSettingsSection.connections => const ConnectionsSection(),
    DeskSettingsSection.desktop => const DesktopSection(),
    DeskSettingsSection.privacy => const PrivacySection(),
    DeskSettingsSection.checkUp => const CheckUpSection(),
    DeskSettingsSection.about => const AboutSection(),
  };

  Widget _title(String text) => Semantics(
    header: true,
    child: Text(
      text,
      style: DeskText.pageTitle.copyWith(
        fontSize: 28,
        letterSpacing: -0.84,
        height: 40 / 28,
        color: AppPalette.from(context).text,
      ),
    ),
  );

  void _open(DeskSettingsSection section) {
    _search.clear();
    context.go(section.path);
  }

  Widget _found(S s, String query) {
    final palette = AppPalette.from(context);
    final found = findSettings(s, query);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(s.searchSettings),
        const SizedBox(height: 14),
        if (found.isEmpty)
          Text(
            s.noSettingsFound(query.trim()),
            style: DeskText.body.copyWith(
              fontWeight: FontWeight.w400,
              color: palette.muted,
            ),
          )
        else
          DeskSettingsGroup(
            children: [
              for (final entry in found)
                DeskSettingsRow(
                  title: entry.title,
                  subtitle: entry.section.label(s),
                  trailing: DeskIcon(
                    DeskIcons.chevronRight,
                    size: 19,
                    color: palette.muted,
                  ),
                  onPressed: () => _open(entry.section),
                ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final section = widget.section;
    final wide =
        MediaQuery.sizeOf(context).width >= DeskMetrics.panelOverlayBelow;
    return SingleChildScrollView(
      key: PageStorageKey(section),
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
        DeskMetrics.contentBottom,
      ),
      child: ListenableBuilder(
        listenable: _search,
        builder: (context, _) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: wide ? 48 : 32,
          children: [
            SizedBox(
              width: 212,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      s.tabSettings,
                      style: DeskText.pageTitle.copyWith(color: palette.text),
                    ),
                  ),
                  const SizedBox(height: 18),
                  DeskFilterField(
                    controller: _search,
                    hint: s.searchSettings,
                    height: 40,
                    onChanged: (_) {},
                    onSubmitted: (query) {
                      final found = findSettings(s, query);
                      if (found.isNotEmpty) _open(found.first.section);
                    },
                  ),
                  const SizedBox(height: 12),
                  for (final item in DeskSettingsSection.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: _NavItem(
                        section: item,
                        current: item == section && _search.text.isEmpty,
                        onPressed: () => _open(item),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: _search.text.trim().isNotEmpty
                      ? _found(s, _search.text)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _title(section.label(s)),
                            if (switch (section) {
                                  DeskSettingsSection.connections =>
                                    s.connectionsIntro,
                                  DeskSettingsSection.privacy => s.privacyIntro,
                                  _ => null,
                                }
                                case final intro?)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  intro,
                                  style: DeskText.body.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: palette.muted,
                                  ),
                                ),
                              ),
                            SizedBox(
                              height: section == DeskSettingsSection.home
                                  ? 6
                                  : 14,
                            ),
                            _body(),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.current,
    required this.onPressed,
  });

  final DeskSettingsSection section;
  final bool current;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final label = section.label(S.of(context));
    return DeskPressable(
      label: label,
      selected: current,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        // All ten pages stay above the player bar in the smallest window.
        height: MediaQuery.sizeOf(context).height < 760 ? 38 : 42,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: current
              ? palette.surface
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
              size: 19,
              color: current ? palette.text : palette.muted,
            ),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.menu.copyWith(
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
