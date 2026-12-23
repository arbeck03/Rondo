import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/remote_access.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

class PluginNoticeBanner extends ConsumerWidget {
  const PluginNoticeBanner({required this.notice, super.key});

  final PluginNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message =
        notice.message ??
        'The JellyBox Relay plugin on this server is out of date. '
            'A server admin can update it under Dashboard → Plugins.';

    return NoticeBanner(
      icon: RondoIcons.server,
      title: message,
      actions: [
        (
          label: S.of(context).dismiss,
          onTap: () =>
              ref.read(dismissedPluginNoticeProvider.notifier).state = notice,
        ),
      ],
    );
  }
}
