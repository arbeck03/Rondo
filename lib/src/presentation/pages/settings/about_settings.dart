
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/presentation/pages/settings/send_log_button.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';

class AboutSettings extends ConsumerWidget {
  const AboutSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        const SettingsGroupHeader('App'),
        const SendLogButton(),
        if (kDebugMode) ...[
          TextButton.icon(
            onPressed: () => context.pushNamed(Routes.palette.name),
            style: settingsButtonStyle(),
            icon: const Icon(JPlayer.music),
            label: const Text('Palette settings'),
          ),
          TextButton.icon(
            onPressed: () => context.pushNamed(Routes.queueCache.name),
            style: settingsButtonStyle(),
            icon: const Icon(JPlayer.download),
            label: const Text('Queue cache'),
          ),
        ],
        _versionLabel(context),
      ],
    );
  }

  Widget _versionLabel(BuildContext context) {
    final build = appInfo.buildNumber;
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 20),
      child: Text(
        build.isEmpty
            ? 'Version ${appInfo.version}'
            : 'Version ${appInfo.version} ($build)',
        style: TextStyle(
          fontSize: 12,
          height: 1.2,
          color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
