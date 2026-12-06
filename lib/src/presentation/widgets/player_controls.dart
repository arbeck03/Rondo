import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/audio_quality_badge.dart';
import 'package:jplayer/src/presentation/widgets/position_labels.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;

/// A square icon button of the player; dimmed when [onTap] is null.
class PlayerIconButton extends StatelessWidget {
  const PlayerIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    this.onTap,
    this.size = 22,
    this.box = 44,
    super.key,
  });

  final RondoIcons icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onTap;
  final double size;
  final double box;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: tooltip,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(width: box, height: box),
    icon: RondoIcon(
      icon,
      size: size,
      color: onTap == null ? color.withValues(alpha: 0.4) : color,
    ),
  );
}

/// The seek bar with elapsed and remaining time and the quality chip
/// between them (`ice-N-Playing`, `ice-N-Landscape`).
class PlayerSeek extends StatelessWidget {
  const PlayerSeek({required this.extras, super.key});

  /// The current song's extras, for the quality chip.
  final Map<String, dynamic>? extras;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12, child: PositionSlider.bar()),
        const SizedBox(height: 6),
        Stack(
          alignment: Alignment.center,
          children: [
            const PositionLabels.bar(fontSize: 12),
            AudioQualityBadge.heard(extras),
          ],
        ),
      ],
    ),
  );
}

/// Shuffle, previous, play/pause, next and repeat.
///
/// Portrait uses a 76 px play square with 24 px corners and 56 px skip
/// buttons; landscape 64 px / 22 px and 52 px.
class PlayerTransport extends ConsumerWidget {
  const PlayerTransport({
    required this.playing,
    this.playSize = 76,
    this.playRadius = 24,
    this.skipBox = 56,
    super.key,
  });

  final ValueListenable<bool> playing;
  final double playSize;
  final double playRadius;
  final double skipBox;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final controls = ref.read(barControlsProvider);
    final shuffle = ref.watch(barShuffleProvider);
    final repeat = ref.watch(barRepeatProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Semantics(
          toggled: shuffle,
          child: PlayerIconButton(
            icon: RondoIcons.shuffle,
            tooltip: s.shuffle,
            color: shuffle ? palette.accent : palette.text,
            onTap: () => controls.setShuffle(enabled: !shuffle),
          ),
        ),
        PlayerIconButton(
          icon: RondoIcons.previous,
          size: 32,
          box: skipBox,
          tooltip: s.previousTrack,
          color: palette.text,
          onTap: controls.previous,
        ),
        ValueListenableBuilder<bool>(
          valueListenable: playing,
          builder: (context, isPlaying, _) => Semantics(
            button: true,
            label: isPlaying ? s.pause : s.play,
            excludeSemantics: true,
            onTap: controls.togglePlay,
            child: Material(
              color: palette.accent,
              borderRadius: BorderRadius.circular(playRadius),
              child: InkWell(
                onTap: controls.togglePlay,
                borderRadius: BorderRadius.circular(playRadius),
                child: SizedBox.square(
                  dimension: playSize,
                  child: Center(
                    child: RondoIcon(
                      isPlaying ? RondoIcons.pause : RondoIcons.play,
                      size: 32,
                      color: palette.onAccent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        PlayerIconButton(
          icon: RondoIcons.next,
          size: 32,
          box: skipBox,
          tooltip: s.nextTrack,
          color: palette.text,
          onTap: controls.next,
        ),
        Semantics(
          toggled: repeat != LoopMode.off,
          child: PlayerIconButton(
            icon: repeat == LoopMode.one
                ? RondoIcons.repeatOne
                : RondoIcons.repeat,
            tooltip: s.repeat,
            color: repeat == LoopMode.off ? palette.text : palette.accent,
            onTap: () => controls.setRepeat(switch (repeat) {
              LoopMode.off => LoopMode.all,
              LoopMode.all => LoopMode.one,
              LoopMode.one => LoopMode.off,
            }),
          ),
        ),
      ],
    );
  }
}
