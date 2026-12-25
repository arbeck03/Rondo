import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/offline/library_keeper.dart';
import 'package:jplayer/src/domain/providers/library_keeper_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';

/// Offers to put songs back into a playlist that lost them when their files
/// were replaced on the server. Takes no room when there are none.
class ReplacedSongsBanner extends ConsumerStatefulWidget {
  const ReplacedSongsBanner({
    required this.playlistId,
    required this.onRepaired,
    super.key,
  });

  final String playlistId;
  final VoidCallback onRepaired;

  @override
  ConsumerState<ReplacedSongsBanner> createState() =>
      _ReplacedSongsBannerState();
}

class _ReplacedSongsBannerState extends ConsumerState<ReplacedSongsBanner> {
  var _working = false;

  Future<void> _repair(PlaylistRepair repair) async {
    if (_working) return;
    setState(() => _working = true);
    final s = S.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final done = await ref.read(libraryKeeperProvider).repair(repair);
    if (mounted) setState(() => _working = false);
    if (done) {
      if (mounted) widget.onRepaired();
      return;
    }
    messenger?.showSnackBar(
      SnackBar(content: Text(s.couldNotChangePlaylist)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repair = ref.watch(
      playlistRepairsProvider.select((repairs) => repairs[widget.playlistId]),
    );
    if (repair == null) return const SizedBox.shrink();
    final s = S.of(context);
    return NoticeBanner(
      icon: RondoIcons.refresh,
      title: s.songsReplaced(repair.replacements.length),
      actions: _working
          ? const []
          : [
              (label: s.putBack, onTap: () => _repair(repair)),
              (
                label: s.ignore,
                onTap: () => ref.read(libraryKeeperProvider).dismiss(repair),
              ),
            ],
    );
  }
}
