import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/play_queue_sync_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// "Continue from Pixel 8", on top of the home page while there is something
/// to go on with. Takes no room otherwise.
class ContinueCard extends ConsumerStatefulWidget {
  const ContinueCard({required this.horizontalPadding, super.key});

  final double horizontalPadding;

  @override
  ConsumerState<ContinueCard> createState() => _ContinueCardState();
}

class _ContinueCardState extends ConsumerState<ContinueCard> {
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
    final s = S.of(context);
    final offer = ref.watch(continueOfferProvider);
    if (offer == null) return const SizedBox.shrink();
    final p = AppPalette.from(context);
    final song = offer.song;
    final artist = song.artistLabel;
    final shape = BorderRadius.circular(20);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        widget.horizontalPadding,
        4,
        widget.horizontalPadding,
        12,
      ),
      child: Material(
        color: p.surface,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(_play(offer)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
            child: Row(
              children: [
                CoverArt(
                  size: 52,
                  image: ref
                      .read(imageServiceProvider)
                      .itemImageOrNull(song, size: 160),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.continueFrom(offer.device),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.caption.copyWith(color: p.muted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        song.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.rowTitle.copyWith(
                          color: p.text,
                        ),
                      ),
                      Text(
                        [
                          if (artist.isNotEmpty) artist,
                          _clock(offer.position),
                        ].join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.caption.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
                SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: _starting
                        ? SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: p.text,
                            ),
                          )
                        : RondoIcon(RondoIcons.play, size: 24, color: p.text),
                  ),
                ),
                RondoIconButton(
                  icon: RondoIcons.close,
                  label: s.dismiss,
                  size: 20,
                  color: p.muted,
                  onPressed: () => unawaited(
                    ref.read(playQueueSyncProvider).dismiss(offer),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
