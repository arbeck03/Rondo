import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/audio/quality_extras.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/position_labels.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;

/// An icon button of the player: a plain shape; dimmed when [onTap] is null.
class PlayerIconButton extends StatelessWidget {
  const PlayerIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    this.onTap,
    this.size = 22,
    this.box = 48,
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

/// The seek line with elapsed and remaining time and, between them, what is
/// being heard ("FLAC 1011 kbps"), which opens [onQuality] (`Now`).
class PlayerSeek extends StatelessWidget {
  const PlayerSeek({
    required this.extras,
    this.onQuality,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  /// The current song's extras, for the quality line.
  final Map<String, dynamic>? extras;
  final VoidCallback? onQuality;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 32, child: PositionSlider.bar()),
        PositionLabels.bar(
          middle: HeardQuality(extras, onTap: onQuality),
        ),
      ],
    ),
  );
}

/// The codec and bitrate being heard, in plain muted text.
class HeardQuality extends ConsumerWidget {
  const HeardQuality(this.extras, {this.onTap, super.key});

  final Map<String, dynamic>? extras;
  final VoidCallback? onTap;

  static String labelOf(Map<String, dynamic>? extras) {
    final heard = QualityExtras.heard(extras);
    return [
      ?heard.codec?.toUpperCase(),
      if (heard.bitRate case final rate?) '${(rate / 1000).round()} kbps',
    ].join(' ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = ref.watch(settingProvider(AppSetting.playerQuality))
        ? labelOf(extras)
        : '';
    if (label.isEmpty) return const SizedBox.shrink();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        // The words sit right under the line; the target reaches lower.
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.topCenter,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: RondoText.caption.copyWith(
            color: AppPalette.from(context).muted,
          ),
        ),
      ),
    );
  }
}

/// Shuffle, previous, play or pause, next and repeat: plain shapes, never
/// with a box or a circle behind them.
class PlayerTransport extends ConsumerWidget {
  const PlayerTransport({
    required this.playing,
    this.playIcon = 58,
    this.skipIcon = 44,
    super.key,
  });

  final ValueListenable<bool> playing;

  /// The size of the play shape: 58 on the player, 46 under the lyrics.
  final double playIcon;

  /// The size of the skip shapes: 44 on the player, 34 under the lyrics.
  final double skipIcon;

  static const double _width = 300;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final controls = ref.read(barControlsProvider);
    final shuffle = ref.watch(barShuffleProvider);
    final repeat = ref.watch(barRepeatProvider);

    final buttons = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Semantics(
          toggled: shuffle,
          child: PlayerIconButton(
            icon: RondoIcons.shuffle,
            tooltip: s.shuffle,
            size: 23,
            color: shuffle ? palette.accent : palette.text,
            onTap: () => controls.setShuffle(enabled: !shuffle),
          ),
        ),
        PlayerIconButton(
          icon: RondoIcons.previous,
          size: skipIcon,
          box: 64,
          tooltip: s.previousTrack,
          color: palette.text,
          onTap: controls.previous,
        ),
        PlayPauseShape(playing: playing, size: playIcon),
        PlayerIconButton(
          icon: RondoIcons.next,
          size: skipIcon,
          box: 64,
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
            size: 23,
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
    // The five need 300; on a narrower page they shrink together.
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= _width
          ? buttons
          : FittedBox(
              child: SizedBox(width: _width, child: buttons),
            ),
    );
  }
}

/// Play or pause, as a plain shape of [size] in a [box] target.
class PlayPauseShape extends ConsumerWidget {
  const PlayPauseShape({
    required this.playing,
    this.size = 58,
    this.box = 76,
    super.key,
  });

  final ValueListenable<bool> playing;
  final double size;
  final double box;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: playing,
      builder: (context, isPlaying, _) => Semantics(
        button: true,
        label: isPlaying ? s.pause : s.play,
        excludeSemantics: true,
        onTap: ref.read(barControlsProvider).togglePlay,
        child: PlayerIconButton(
          icon: isPlaying ? RondoIcons.pause : RondoIcons.play,
          size: size,
          box: box,
          tooltip: isPlaying ? s.pause : s.play,
          color: AppPalette.from(context).text,
          onTap: ref.read(barControlsProvider).togglePlay,
        ),
      ),
    );
  }
}
