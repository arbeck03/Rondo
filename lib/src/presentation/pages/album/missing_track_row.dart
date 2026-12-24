import 'package:flutter/material.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

enum MissingTrackStatus { idle, loading, playing }

/// A song of the album that the library doesn't have, looking like the ones
/// it does. It plays through Octo when that is set up, else as a
/// preview when there is one; otherwise it is only listed.
class MissingTrackRow extends StatelessWidget {
  const MissingTrackRow({
    required this.track,
    required this.position,
    required this.edgePadding,
    required this.fullPlayback,
    this.status = MissingTrackStatus.idle,
    this.onTap,
    super.key,
  });

  final CatalogTrack track;
  final int position;
  final double edgePadding;

  /// Tapping plays the whole song, not a preview.
  final bool fullPlayback;
  final MissingTrackStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final artist = track.artistName ?? '';
    final time = track.duration > Duration.zero
        ? _duration(track.duration)
        : '';
    // Laid out as a library song row (SongRowView), so the album reads as
    // one list whatever the library holds.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: SongRowView.numberedHeight),
      child: SimpleListTile(
        onTap: onTap,
        hoverColor: p.text.withValues(alpha: 0.06),
        padding: EdgeInsets.fromLTRB(edgePadding, 4, edgePadding - 12, 4),
        leading: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 22),
          child: Text(
            '$position',
            style: RondoText.body.copyWith(fontSize: 15, color: p.muted),
          ),
        ),
        leadingToTitle: 14,
        title: Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: RondoText.menuRow.copyWith(color: p.text),
        ),
        subtitle: artist.isEmpty
            ? null
            : Text(
                artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RondoText.caption.copyWith(color: p.muted),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              style: RondoText.label.copyWith(
                fontWeight: FontWeight.w400,
                color: p.muted,
              ),
            ),
            SizedBox.square(dimension: 48, child: Center(child: _icon(p))),
          ],
        ),
      ),
    );
  }

  /// Only while a song is being fetched or a preview plays; a song row has
  /// nothing there either.
  Widget? _icon(AppPalette p) => switch (status) {
    MissingTrackStatus.loading => const WaitingRing(size: 16),
    MissingTrackStatus.playing when !fullPlayback => RondoIcon(
      RondoIcons.pause,
      size: 20,
      color: p.accent,
    ),
    _ => null,
  };

  static String _duration(Duration value) {
    final seconds = '${value.inSeconds.remainder(60)}'.padLeft(2, '0');
    final minutes = value.inMinutes.remainder(60);
    if (value.inHours == 0) return '$minutes:$seconds';
    return '${value.inHours}:${'$minutes'.padLeft(2, '0')}:$seconds';
  }
}
