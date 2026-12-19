import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:just_audio_background/just_audio_background.dart';

/// What the full player shows beside the controls on a tablet.
enum TabletPlayerPanel { lyrics, queue }

/// The player bar of the tablet layout (`PlayerBar.dc.html`), 88 px tall:
/// the song (opens the player), the transport over the seek bar, and like,
/// lyrics, queue, play on and sleep on the right.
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
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: SizedBox(
          height: TabletLayout.playerBarHeight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // 320 px sides on the board (1184 px wide); narrower bars
                // give the sides a quarter each.
                final side = (constraints.maxWidth * 0.27).clamp(200.0, 320.0);
                return Row(
                  children: [
                    SizedBox(width: side, child: _song(context, p)),
                    const SizedBox(width: 16),
                    Expanded(child: _centre(context, ref, p, s)),
                    const SizedBox(width: 16),
                    SizedBox(width: side, child: _actions(context, ref, p, s)),
                  ],
                );
              },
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
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox.square(
              dimension: 56,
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
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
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
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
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

  Widget _centre(
    BuildContext context,
    WidgetRef ref,
    AppPalette p,
    S s,
  ) {
    final controls = ref.read(barControlsProvider);
    final shuffle = ref.watch(barShuffleProvider);
    final repeat = ref.watch(barRepeatProvider);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              toggled: shuffle,
              child: PlayerIconButton(
                icon: RondoIcons.shuffle,
                tooltip: s.shuffle,
                size: 20,
                box: 40,
                color: shuffle ? p.accent : p.muted,
                onTap: () => controls.setShuffle(enabled: !shuffle),
              ),
            ),
            const SizedBox(width: 14),
            PlayerIconButton(
              icon: RondoIcons.previous,
              tooltip: s.previousTrack,
              size: 22,
              box: 40,
              color: p.text,
              onTap: controls.previous,
            ),
            const SizedBox(width: 14),
            ValueListenableBuilder<bool>(
              valueListenable: playing,
              builder: (context, isPlaying, _) => Semantics(
                button: true,
                label: isPlaying ? s.pause : s.play,
                excludeSemantics: true,
                onTap: controls.togglePlay,
                child: Material(
                  color: p.accent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: controls.togglePlay,
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox.square(
                      dimension: 44,
                      child: Center(
                        child: RondoIcon(
                          isPlaying ? RondoIcons.pause : RondoIcons.play,
                          size: 20,
                          color: p.onAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            PlayerIconButton(
              icon: RondoIcons.next,
              tooltip: s.nextTrack,
              size: 22,
              box: 40,
              color: p.text,
              onTap: controls.next,
            ),
            const SizedBox(width: 14),
            Semantics(
              toggled: repeat != LoopMode.off,
              child: PlayerIconButton(
                icon: repeat == LoopMode.one
                    ? RondoIcons.repeatOne
                    : RondoIcons.repeat,
                tooltip: s.repeat,
                size: 20,
                box: 40,
                color: repeat == LoopMode.off ? p.muted : p.accent,
                onTap: () => controls.setRepeat(switch (repeat) {
                  LoopMode.off => LoopMode.all,
                  LoopMode.all => LoopMode.one,
                  LoopMode.one => LoopMode.off,
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const _SeekRow(),
      ],
    );
  }

  Widget _actions(
    BuildContext context,
    WidgetRef ref,
    AppPalette p,
    S s,
  ) {
    final queueSong = ref.watch(barSongProvider);
    final liked = queueSong?.userData.isFavorite ?? false;
    final hasLyrics = ref.watch(currentSongHasLyricsProvider);
    final target = ref.watch(playbackTargetProvider);
    final sleeping = ref.watch(sleepTimerProvider) != null;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlayerIconButton(
            icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
            tooltip: liked ? s.removeFavourite : s.addFavourite,
            size: 20,
            color: liked ? p.favourite : p.muted,
            onTap: queueSong == null
                ? null
                : () => unawaited(_like(context, ref, queueSong)),
          ),
          const SizedBox(width: 2),
          PlayerIconButton(
            icon: RondoIcons.lyrics,
            tooltip: hasLyrics ? s.lyrics : s.noLyrics,
            size: 21,
            color: p.muted,
            onTap: () => onOpen(TabletPlayerPanel.lyrics),
          ),
          const SizedBox(width: 2),
          PlayerIconButton(
            icon: RondoIcons.queue,
            tooltip: s.queue,
            size: 21,
            color: p.muted,
            onTap: () => onOpen(TabletPlayerPanel.queue),
          ),
          const SizedBox(width: 2),
          PlaybackTargetMenuAnchor(
            builder: (open) => PlayerIconButton(
              icon: RondoIcons.device,
              tooltip: s.playOn,
              size: 21,
              color: target.kind != PlaybackTargetKind.local
                  ? p.accent
                  : p.muted,
              onTap: open,
            ),
          ),
          const SizedBox(width: 2),
          PlayerIconButton(
            icon: RondoIcons.moon,
            tooltip: s.sleep,
            size: 20,
            color: sleeping ? p.accent : p.muted,
            onTap: () => unawaited(showSleepTimerModal(context)),
          ),
        ],
      ),
    );
  }

  Future<void> _like(
    BuildContext context,
    WidgetRef ref,
    LibraryItem song,
  ) async {
    final saved = await ref.read(barControlsProvider).toggleFavourite(song);
    if (!saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This action needs a connection')),
      );
    }
  }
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
    final style = TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
      color: p.muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Row(
        children: [
          SizedBox(
            width: 38,
            child: Text(
              formatPlaybackTime(position),
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: SizedBox(height: 14, child: PositionSlider.bar()),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 38,
            child: Text(
              '-${formatPlaybackTime(total - position)}',
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
