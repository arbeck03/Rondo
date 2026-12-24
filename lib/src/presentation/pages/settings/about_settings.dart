import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/changelog_sheet.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/app_log.dart';
import 'package:jplayer/src/presentation/widgets/app_update.dart';
import 'package:url_launcher/url_launcher.dart';

/// `About`.
class AboutSettings extends ConsumerWidget {
  const AboutSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final updates = ref.watch(appUpdateProvider.select((u) => u.enabled));
    final build = appInfo.buildNumber;
    final version = build.isEmpty
        ? appInfo.version
        : s.versionBuild(appInfo.version, build);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RondoMark(size: 120, color: p.text, dot: p.text),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  'Rondo',
                  style: RondoText.screenTitle.copyWith(
                    fontSize: 52,
                    letterSpacing: -2.6,
                    height: 1,
                    color: p.text,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(version, style: RondoText.body.copyWith(color: p.muted)),
            ],
          ),
        ),
        if (updates) const AppUpdateSettings(),
        SheetRow(
          icon: RondoIcons.journal,
          label: s.whatChanged,
          onTap: () => unawaited(showChangelogSheet(context)),
        ),
        SheetRow(
          icon: RondoIcons.branch,
          label: s.sourceCode,
          subtitle: s.forkOf,
          onTap: () => unawaited(
            launchUrl(
              Uri.parse(AppIdentity.projectUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ),
        SheetRow(
          icon: RondoIcons.file,
          label: s.licences,
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Rondo',
            applicationVersion: version,
            useRootNavigator: true,
          ),
        ),
        SheetRow(
          icon: RondoIcons.share,
          label: s.sendAppLog,
          subtitle: s.sendAppLogText,
          subtitleLines: 3,
          onTap: () => unawaited(sendAppLog(context)),
        ),
        if (updates) ...[const SheetDivider(), const AppUpdateNotifySwitch()],
      ],
    );
  }
}
