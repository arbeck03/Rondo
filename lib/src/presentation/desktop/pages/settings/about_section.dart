import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/settings/changelog_sheet.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// `D-SetAbout`'s lower half: the app, its licence and source, the
/// changelog and the queue cache. There is no Privacy group: Rondo collects
/// no analytics or crash reports.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final build = appInfo.buildNumber;
    final version = build.isEmpty
        ? s.versionLabel(appInfo.version)
        : s.versionLabel('${appInfo.version} ($build)');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          label: AppIdentity.name,
          children: [
            DeskSettingsRow(
              leading: RondoMark(size: 22, color: palette.accent),
              title: AppIdentity.name,
              subtitle: [version, s.forkOfJellyBox, 'AGPL-3.0'].join(' · '),
              trailing: DeskRowButton(
                label: s.sourceCode,
                onPressed: () => unawaited(
                  launchUrl(
                    Uri.parse(AppIdentity.projectUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.app,
          children: [
            DeskSettingsRow(
              title: s.changelog,
              trailing: DeskRowButton(
                label: s.open,
                onPressed: () => unawaited(_showChangelog(context)),
              ),
            ),
            DeskSettingsRow(
              title: s.queueCache,
              trailing: DeskRowButton(
                label: s.open,
                onPressed: () => unawaited(_showQueueCache(context)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Future<void> _showChangelog(BuildContext context) {
    final s = S.of(context);
    return showDeskDialog<void>(
      context,
      builder: (context) {
        final palette = AppPalette.from(context);
        return DeskDialog(
          title: s.changelog,
          width: 560,
          actions: [
            PillButton(
              label: s.close,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.6,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, release) in changelog.indexed) ...[
                    Padding(
                      padding: EdgeInsets.only(top: index == 0 ? 0 : 18),
                      child: Text(
                        index == 0
                            ? '${AppIdentity.name} ${release.version}'
                            : s.versionLabel(release.version),
                        style: DeskText.overline.copyWith(
                          color: palette.accent,
                        ),
                      ),
                    ),
                    for (final note in release.notes)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '• $note',
                          style: DeskText.menu.copyWith(
                            fontWeight: FontWeight.w500,
                            height: 1.45,
                            color: palette.text,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> _showQueueCache(BuildContext context) =>
      showDeskDialog<void>(
        context,
        builder: (context) {
          final palette = AppPalette.from(context);
          return Center(
            child: Container(
              width: 640,
              height: 600,
              margin: const EdgeInsets.all(24),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(DeskRadius.dialog),
                border: Border.all(color: palette.divider),
                boxShadow: DeskShadow.floating(palette),
              ),
              child: const QueueCachePage(),
            ),
          );
        },
      );
}
