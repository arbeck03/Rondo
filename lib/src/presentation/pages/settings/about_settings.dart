import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/changelog_sheet.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/app_update.dart';
import 'package:url_launcher/url_launcher.dart';

/// The About page (`ice-T-About`): logo, name and version, the app
/// actions (changelog, queue cache), updates, then the licence line and a
/// link to the source code. The design's Privacy group is left out: Rondo
/// collects no analytics or crash reports.
class AboutSettings extends ConsumerWidget {
  const AboutSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _AppIdentityHeader(),
        const SettingsGroupHeader('App'),
        AboutActionButton(
          icon: RondoIcons.bell,
          label: 'Changelog',
          onPressed: () => unawaited(showChangelogSheet(context)),
        ),
        AboutActionButton(
          icon: RondoIcons.server,
          label: 'Queue cache',
          onPressed: () => context.pushNamed(Routes.queueCache.name),
        ),
        if (ref.watch(appUpdateProvider.select((u) => u.enabled))) ...[
          const SettingsGroupHeader('Updates'),
          const AppUpdateSettings(),
        ],
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Text(
            'A fork of JellyBox Player · AGPL-3.0',
            textAlign: TextAlign.center,
            style: RondoText.caption.copyWith(color: p.muted, height: 1.5),
          ),
        ),
        AboutActionButton(
          icon: RondoIcons.external,
          label: 'Source code',
          flat: true,
          onPressed: () => unawaited(
            launchUrl(
              Uri.parse(AppIdentity.projectUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ),
      ],
    );
  }
}

/// The 56 px logo tile, "Rondo" and the version, centred in 120 px.
class _AppIdentityHeader extends StatelessWidget {
  const _AppIdentityHeader();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final build = appInfo.buildNumber;
    final version = build.isEmpty
        ? 'Version ${appInfo.version}'
        : 'Version ${appInfo.version} ($build)';
    return SizedBox(
      height: 120,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          const RondoLogoTile(size: 56),
          const Wordmark(size: 22),
          Text(
            version,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.45,
              color: p.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// A full-width 48 px action of the About page: raised, or [flat] in the
/// accent colour for links.
class AboutActionButton extends StatelessWidget {
  const AboutActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.flat = false,
    super.key,
  });

  final RondoIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final fg = flat ? p.accent : p.text;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: flat ? Colors.transparent : p.raised,
          foregroundColor: fg,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          textStyle: RondoText.button.copyWith(
            fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RondoIcon(icon, size: 18, color: fg),
            const SizedBox(width: 8),
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}
