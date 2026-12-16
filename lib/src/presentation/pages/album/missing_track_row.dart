import 'package:flutter/material.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/marquee_text.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:responsive_builder/responsive_builder.dart';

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
    final theme = Theme.of(context);
    final p = AppPalette.from(context);
    final isMobile =
        getDeviceType(MediaQuery.sizeOf(context)) == DeviceScreenType.mobile;
    final isTablet =
        getDeviceType(MediaQuery.sizeOf(context)) == DeviceScreenType.tablet;
    // Styled as a library song row (SongRowView), so the album reads as one
    // list whatever the library holds.
    final secondary = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final artist = track.artistName ?? '';
    final duration = track.duration > Duration.zero
        ? _duration(track.duration)
        : '';
    const titleStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );
    return SimpleListTile(
      onTap: onTap,
      hoverColor: theme.colorScheme.onSurface.withValues(alpha: 0.06),
      padding: EdgeInsets.fromLTRB(edgePadding, 8, 4, 8),
      leading: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 18),
          child: Text('$position', textAlign: TextAlign.end),
        ),
      ),
      leadingToTitle: isMobile ? 12 : 16,
      title: isMobile
          ? MarqueeText(track.title, bounce: true, style: titleStyle)
          : Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: titleStyle.copyWith(fontSize: isTablet ? 18 : 14),
            ),
      subtitle: Text(
        artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: isTablet ? 16 : 12,
          height: 1.2,
          color: secondary,
        ),
      ),
      trailing: Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            duration,
            style: TextStyle(fontSize: isTablet ? 14 : 12, color: secondary),
          ),
          SizedBox.square(
            dimension: 44,
            child: Center(child: _icon(p)),
          ),
        ],
      ),
    );
  }

  /// Only while a song is being fetched or a preview plays; a song row has
  /// nothing there either.
  Widget? _icon(AppPalette p) => switch (status) {
    MissingTrackStatus.loading => SizedBox.square(
      dimension: 16,
      child: CircularProgressIndicator(strokeWidth: 2, color: p.accent),
    ),
    MissingTrackStatus.playing when !fullPlayback => RondoIcon(
      RondoIcons.pause,
      size: 20,
      color: p.accent,
    ),
    _ => null,
  };

  static String _duration(Duration value) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(value.inMinutes.remainder(60));
    final seconds = twoDigits(value.inSeconds.remainder(60));
    final hours = value.inHours > 0 ? '${twoDigits(value.inHours)}:' : '';
    return '$hours$minutes:$seconds';
  }
}
