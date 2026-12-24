import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';

class PositionLabels extends ConsumerWidget {
  const PositionLabels({
    this.fontSize = 13,
    this.middle,
    super.key,
  }) : _followsBar = false;

  const PositionLabels.bar({
    this.fontSize = 13,
    this.middle,
    super.key,
  }) : _followsBar = true;

  final bool _followsBar;

  final double fontSize;
  final Widget? middle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (positionSeconds, total) = _followsBar
        ? ref.watch(
            barProgressProvider.select(
              (progress) => (progress.position.inSeconds, progress.duration),
            ),
          )
        : ref.watch(
            playbackProvider.select(
              (state) => (
                state.position.isNegative ? 0 : state.position.inSeconds,
                state.totalDuration ?? Duration.zero,
              ),
            ),
          );
    final position = Duration(seconds: positionSeconds);
    final remaining = total - position;
    final style = RondoText.caption.copyWith(
      fontSize: fontSize,
      color: AppPalette.from(context).muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The times keep their full width; what is between them gives way.
          // Not in the way of the seek line's touch area.
          IgnorePointer(
            child: Text(
              formatPlaybackTime(position),
              maxLines: 1,
              style: style,
            ),
          ),
          Expanded(child: Center(child: middle)),
          IgnorePointer(
            child: Text(
              '−${formatPlaybackTime(remaining)}',
              maxLines: 1,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
