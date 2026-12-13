import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:url_launcher/url_launcher.dart';

/// `D-SetAbout`'s Support group: the app log and a GitHub issue. Email,
/// Discord and donations are left out of the desktop app.
class SupportSection extends StatelessWidget {
  const SupportSection({super.key});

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

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return DeskSettingsGroup(
      label: s.settingsSupport,
      note: s.supportNote,
      children: [
        DeskSettingsRow(
          title: s.sendAppLog,
          subtitle: s.sendAppLogHint,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              DeskRowButton(
                label: s.openFolder,
                onPressed: () => unawaited(_openLogFolder(context)),
              ),
              DeskRowButton(
                label: s.saveCopy,
                onPressed: () => unawaited(_saveLog(context)),
              ),
            ],
          ),
        ),
        DeskSettingsRow(
          title: s.createGithubIssue,
          subtitle: s.createGithubIssueHint,
          trailing: DeskRowButton(
            label: s.open,
            onPressed: () => unawaited(
              launchUrl(
                Uri.parse('${AppIdentity.projectUrl}/issues/new'),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
