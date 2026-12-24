import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_frame.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:just_audio_background/just_audio_background.dart';

/// What the full player shows beside the controls on a tablet.
enum TabletPlayerPanel { lyrics, queue }

/// The player bar of the tablet layout (`TabletHome`): the song (opens the
/// player), previous, play and next, the seek line, and lyrics, play on and
/// the queue. The rest is on the full player.
class TabletPlayerBar extends ConsumerWidget {
  const TabletPlayerBar({
    required this.song,
    required this.cover,
    required this.playing,
    required this.onOpen,
    this.subtitle,
    this.subtitleColor,
    this.mark,
    super.key,
  });

  final MediaItem? song;
  final ImageProvider? cover;
  final ValueNotifier<bool> playing;

  /// Opens the full player, with [TabletPlayerPanel] beside it when given.
  final void Function(TabletPlayerPanel? panel) onOpen;

  /// Replaces the artist line, as when playing on another device.
  final String? subtitle;
  final Color? subtitleColor;

  /// Shown after the title, as the "Not in your library" badge.
  final Widget? mark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final insets = MediaQuery.viewPaddingOf(context);
    final controls = ref.read(barControlsProvider);
    final queueOn =
        ref.watch(tabletQueueShownProvider) && TabletLayout.queueFits(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        insets.left + 24,
        8,
        insets.right + 24,
        math.max(22, insets.bottom),
      ),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: TabletLayout.playerBarHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                spacing: 10,
                children: [
                  SizedBox(
                    width: (constraints.maxWidth * 0.27).clamp(180, 330),
                    child: _song(context, p),
                  ),
                  PlayerIconButton(
                    icon: RondoIcons.previous,
                    tooltip: s.previousTrack,
                    size: 28,
                    color: p.text,
                    onTap: controls.previous,
                  ),
                  PlayPauseShape(playing: playing, size: 34, box: 56),
                  PlayerIconButton(
                    icon: RondoIcons.next,
                    tooltip: s.nextTrack,
                    size: 28,
                    color: p.text,
                    onTap: controls.next,
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: _SeekRow(),
                    ),
                  ),
                  PlayerIconButton(
                    icon: RondoIcons.lyrics,
                    tooltip: s.lyrics,
                    size: 24,
                    color: p.text,
                    onTap: () => onOpen(TabletPlayerPanel.lyrics),
                  ),
                  PlaybackTargetMenuAnchor(
                    builder: (open) => PlayerIconButton(
                      icon: RondoIcons.device,
                      tooltip: s.playOn,
                      size: 24,
                      color:
                          ref.watch(playbackTargetProvider).kind !=
                              PlaybackTargetKind.local
                          ? p.accent
                          : p.text,
                      onTap: open,
                    ),
                  ),
                  Semantics(
                    toggled: queueOn,
                    child: PlayerIconButton(
                      icon: RondoIcons.queue,
                      tooltip: s.queue,
                      size: 24,
                      color: queueOn ? p.accent : p.text,
                      onTap: () => TabletLayout.queueFits(context)
                          ? ref.read(tabletQueueShownProvider.notifier).state =
                                !queueOn
                          : onOpen(TabletPlayerPanel.queue),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _song(BuildContext context, AppPalette p) => Semantics(
    button: true,
    label: S.of(context).openPlayer,
    child: InkWell(
      onTap: () => onOpen(null),
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.square(
              dimension: 60,
              child: cover == null
                  ? ColoredBox(color: p.raised)
                  : Image(
                      image: cover!,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (context, error, stackTrace) =>
                          ColoredBox(color: p.raised),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        song?.title ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.rowTitle.copyWith(
                          fontSize: 17,
                          height: 1.35,
                          color: p.text,
                        ),
                      ),
                    ),
                    if (mark case final mark?) ...[
                      const SizedBox(width: 6),
                      mark,
                    ],
                  ],
                ),
                Text(
                  subtitle ?? song?.artist ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.caption.copyWith(
                    fontSize: 14,
                    height: 1.35,
                    color: subtitleColor ?? p.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Elapsed time, the seek bar and the time left, in one row.
class _SeekRow extends ConsumerWidget {
  const _SeekRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final (positionSeconds, total) = ref.watch(
      barProgressProvider.select(
        (progress) => (progress.position.inSeconds, progress.duration),
      ),
    );
    final position = Duration(seconds: positionSeconds);
    final style = RondoText.caption.copyWith(
      fontSize: 14,
      color: p.muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      spacing: 14,
      children: [
        Text(formatPlaybackTime(position), style: style),
        const Expanded(
          child: SizedBox(height: 32, child: PositionSlider.bar()),
        ),
        Text('-${formatPlaybackTime(total - position)}', style: style),
      ],
    );
  }
}
