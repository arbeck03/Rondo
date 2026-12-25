import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/offline/library_keeper.dart';
import 'package:jplayer/src/domain/providers/library_keeper_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';

/// Offers to put songs back into a playlist that lost them when their files
/// were replaced on the server.
class DeskReplacedSongs extends ConsumerWidget {
  const DeskReplacedSongs({
    required this.playlistId,
    required this.onRepaired,
    super.key,
  });

  final String playlistId;
  final VoidCallback onRepaired;

  Future<void> _repair(
    BuildContext context,
    WidgetRef ref,
    PlaylistRepair repair,
  ) async {
    final done = await ref.read(libraryKeeperProvider).repair(repair);
    if (!context.mounted) return;
    if (done) return onRepaired();
    showDeskToast(context, S.current.couldNotChangePlaylist, problem: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repair = ref.watch(
      playlistRepairsProvider.select((repairs) => repairs[playlistId]),
    );
    if (repair == null) return const SizedBox.shrink();
    final count = repair.replacements.length;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: DeskNotice(
        icon: DeskIcons.lines,
        message: count == 1
            ? 'A song left when its file was replaced on the server.'
            : '$count songs left when their files were replaced on the server.',
        actionLabel: 'Put back',
        onAction: () => unawaited(_repair(context, ref, repair)),
        onClose: () =>
            unawaited(ref.read(libraryKeeperProvider).dismiss(repair)),
      ),
    );
  }
}
