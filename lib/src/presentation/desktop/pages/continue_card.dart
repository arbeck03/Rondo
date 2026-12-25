import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/play_queue_sync_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// "Continue from Pixel 8", on Home while another device has music to go on
/// with. Takes no room otherwise.
class DeskContinueCard extends ConsumerStatefulWidget {
  const DeskContinueCard({super.key});

  @override
  ConsumerState<DeskContinueCard> createState() => _DeskContinueCardState();
}

class _DeskContinueCardState extends ConsumerState<DeskContinueCard> {
  var _starting = false;

  Future<void> _play(ContinueOffer offer) async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      await ref.read(playQueueSyncProvider).accept(offer);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  static String _clock(Duration at) =>
      '${at.inMinutes}:${(at.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final offer = ref.watch(continueOfferProvider);
    if (offer == null) return const SizedBox.shrink();
    final palette = AppPalette.from(context);
    final song = offer.song;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(DeskRadius.card),
          border: Border.all(color: palette.raised),
        ),
        child: Row(
          spacing: 14,
          children: [
            DeskCover(
              size: 52,
              image: ref
                  .watch(imageServiceProvider)
                  .itemImageOrNull(song, size: 160),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    S.of(context).continueFrom(offer.device),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.chip.copyWith(color: palette.accent),
                  ),
                  Text(
                    [
                      song.name,
                      if (song.artistLabel.isNotEmpty) song.artistLabel,
                      _clock(offer.position),
                    ].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.menu.copyWith(
                      fontWeight: FontWeight.w700,
                      color: palette.text,
                    ),
                  ),
                ],
              ),
            ),
            PillButton(
              label: S.of(context).continueLabel,
              style: PillStyle.primary,
              height: 34,
              onPressed: _starting ? null : () => unawaited(_play(offer)),
            ),
            DeskIconButton(
              icon: DeskIcons.close,
              label: S.of(context).close,
              size: 34,
              iconSize: 15,
              color: palette.muted,
              onPressed: () =>
                  unawaited(ref.read(playQueueSyncProvider).dismiss(offer)),
            ),
          ],
        ),
      ),
    );
  }
}
