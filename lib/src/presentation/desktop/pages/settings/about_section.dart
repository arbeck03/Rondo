import 'dart:async';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/core/update/update_check.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/settings/changelog_sheet.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// The app: its version and updates, what changed, where it comes from, and
/// what helps when something is wrong. Rondo collects no analytics or crash
/// reports.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  static Future<void> _openLogFolder(BuildContext context) async {
    final s = S.of(context);
    final log = DeviceLog.current;
    var opened = false;
    if (log != null) {
      await log.flush();
      opened = await launchUrl(
        Uri.directory((await log.directory).path),
      ).catchError((Object _) => false);
    }
    if (!opened && context.mounted) {
      showDeskToast(context, s.couldNotOpenFolder);
    }
  }

  /// Saves the log (and the one before it) as one file the user can attach
  /// to an issue or an email.
  static Future<void> _saveLog(BuildContext context) async {
    final s = S.of(context);
    final log = DeviceLog.current;
    if (log == null) return;
    await log.flush();
    final location = await getSaveLocation(
      suggestedName: 'rondo-log.txt',
      confirmButtonText: s.save,
    );
    if (location == null) return;
    try {
      final files = await log.files();
      final buffer = StringBuffer();
      // Oldest first, so the log reads in order.
      for (final file in files.reversed) {
        if (file.existsSync()) buffer.write(await file.readAsString());
      }
      await File(location.path).writeAsString(buffer.toString());
      if (context.mounted) showDeskToast(context, s.logSaved);
    } on Object catch (error) {
      if (context.mounted) showDeskToast(context, s.couldNotSaveLog('$error'));
    }
  }

  static void _launch(String url) => unawaited(
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final build = appInfo.buildNumber;
    final update = updateCheckAvailable ? ref.watch(updateCheckProvider) : null;
    final checker = updateCheckAvailable
        ? ref.read(updateCheckProvider.notifier)
        : null;
    final chevron = DeskIcon(
      DeskIcons.chevronRight,
      size: 18,
      color: palette.muted,
    );
    final external = DeskIcon(
      DeskIcons.external,
      size: 18,
      color: palette.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 20),
          child: Row(
            spacing: 20,
            children: [
              RondoMark(size: 76, color: palette.text),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      s.rondoForDesktop,
                      style: DeskText.sectionTitle.copyWith(
                        fontSize: 22,
                        color: palette.text,
                      ),
                    ),
                    Text(
                      [
                        if (build.isEmpty)
                          s.versionLabel(appInfo.version)
                        else
                          s.versionBuild(appInfo.version, build),
                        ?switch (update?.status) {
                          UpdateCheckStatus.checking => s.checking,
                          UpdateCheckStatus.upToDate => s.newestVersion,
                          UpdateCheckStatus.failed => s.couldNotCheckForUpdates,
                          UpdateCheckStatus.available => s.updateAvailable(
                            update!.update!.version,
                          ),
                          _ => null,
                        },
                      ].join('. '),
                      style: DeskText.body.copyWith(
                        fontWeight: FontWeight.w400,
                        height: 1.45,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (update != null)
                if (update.status == UpdateCheckStatus.available)
                  PillButton(
                    label: s.download,
                    style: PillStyle.primary,
                    height: 40,
                    onPressed: () => _launch('${update.update!.url}'),
                  )
                else
                  PillButton(
                    label: s.checkNow,
                    height: 40,
                    onPressed: update.status == UpdateCheckStatus.checking
                        ? null
                        : () => unawaited(checker!.check()),
                  ),
            ],
          ),
        ),
        DeskSettingsGroup(
          children: [
            if (update != null)
              DeskSettingsRow(
                title: s.tellAboutVersions,
                subtitle: s.tellAboutVersionsHint,
                trailing: DeskSwitch(
                  value: update.automatic,
                  label: s.tellAboutVersions,
                  onChanged: (on) =>
                      unawaited(checker!.setAutomatic(automatic: on)),
                ),
              ),
            DeskSettingsRow(
              title: s.whatChanged,
              trailing: chevron,
              onPressed: () => unawaited(_showChangelog(context)),
            ),
            DeskSettingsRow(
              title: s.sourceCode,
              subtitle: '${s.forkOfJellyBox}, AGPL-3.0',
              trailing: external,
              onPressed: () => _launch(AppIdentity.projectUrl),
            ),
            DeskSettingsRow(
              title: s.licences,
              trailing: chevron,
              onPressed: () => showLicensePage(
                context: context,
                applicationName: AppIdentity.name,
                applicationVersion: appInfo.version,
              ),
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.ifSomethingIsWrong,
          children: [
            DeskSettingsRow(
              title: s.appLog,
              subtitle: s.appLogHint,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  DeskRowButton(
                    label: s.saveCopy,
                    onPressed: () => unawaited(_saveLog(context)),
                  ),
                  DeskRowButton(
                    label: s.openFolder,
                    icon: DeskIcons.folder,
                    onPressed: () => unawaited(_openLogFolder(context)),
                  ),
                ],
              ),
            ),
            DeskSettingsRow(
              title: s.tellUsOnGithub,
              subtitle: s.tellUsOnGithubHint,
              trailing: DeskRowButton(
                label: s.newIssue,
                icon: DeskIcons.external,
                onPressed: () =>
                    _launch('${AppIdentity.projectUrl}/issues/new'),
              ),
            ),
            DeskSettingsRow(
              title: s.queueCache,
              trailing: chevron,
              onPressed: () => unawaited(_showQueueCache(context)),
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
