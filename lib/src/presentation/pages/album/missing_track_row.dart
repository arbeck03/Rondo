import 'package:flutter/material.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

enum MissingTrackStatus { idle, loading, playing }

/// A song of the album that the library doesn't have, shown faded among the
/// ones it does. It plays through Octo when that is set up, else as a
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

  static const notInLibrary = 'Not in your library';

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final faded = p.text.withValues(alpha: 0.45);
    final secondary = p.text.withValues(alpha: 0.35);
    final artist = track.artistName;
    final duration = track.duration > Duration.zero
        ? _duration(track.duration)
        : '';
    return SimpleListTile(
      onTap: onTap,
      hoverColor: p.text.withValues(alpha: 0.06),
      padding: EdgeInsets.fromLTRB(edgePadding, 8, 4, 8),
      leading: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 18),
          child: Text(
            '$position',
            textAlign: TextAlign.end,
            style: TextStyle(color: secondary),
          ),
        ),
      ),
      leadingToTitle: 12,
      title: Text(
        track.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: faded,
        ),
      ),
      subtitle: Text(
        artist == null || artist.isEmpty
            ? notInLibrary
            : '$notInLibrary · $artist',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          height: 1.2,
          color: secondary,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(duration, style: TextStyle(fontSize: 12, color: secondary)),
          SizedBox.square(
            dimension: 44,
            child: Center(child: _icon(p, secondary)),
          ),
        ],
      ),
    );
  }

  Widget _icon(AppPalette p, Color secondary) {
    if (status == MissingTrackStatus.loading) {
      return SizedBox.square(
        dimension: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: p.accent),
      );
    }
    if (onTap == null) {
      return RondoIcon(RondoIcons.cloud, size: 18, color: secondary);
    }
    return Tooltip(
      message: fullPlayback ? 'Play' : 'Play preview',
      child: RondoIcon(
        status == MissingTrackStatus.playing
            ? RondoIcons.pause
            : RondoIcons.playOutline,
        size: 20,
        color: status == MissingTrackStatus.playing ? p.accent : secondary,
      ),
    );
  }

  static String _duration(Duration value) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(value.inMinutes.remainder(60));
    final seconds = twoDigits(value.inSeconds.remainder(60));
    final hours = value.inHours > 0 ? '${twoDigits(value.inHours)}:' : '';
    return '$hours$minutes:$seconds';
  }
}
