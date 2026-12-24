import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/library_selector_button.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// The server doesn't answer: saved music still plays.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final albums = ref.watch(downloadedAlbumsProvider).valueOrNull?.length ?? 0;
    return NoticeBanner(
      icon: RondoIcons.cloudOff,
      title: s.serverSilentNotice,
      message: albums == 0 ? s.savedStillPlays : s.albumsStillPlay(albums),
      actions: [
        if (ref.watch(accountsProvider).length > 1)
          (
            label: s.switchServer,
            onTap: () => unawaited(showMusicSwitcher(context)),
          ),
        (
          label: s.retry,
          onTap: () => ref.read(connectivityProvider.notifier).refresh(),
        ),
      ],
    );
  }
}
