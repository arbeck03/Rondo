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

/// The seek line, the times and the buttons of the player on a phone, the
/// same under the cover and the lyrics (`NowEdge`, `Lyrics`).
class PlayerDeck extends StatelessWidget {
  const PlayerDeck({
    required this.playing,
    required this.extras,
    this.onQuality,
    super.key,
  });

  final ValueListenable<bool> playing;
  final Map<String, dynamic>? extras;
  final VoidCallback? onQuality;

  /// The touch area of the line reaches this far above and below its 28.
  static const reach = 10.0;
  static const _line = 28.0;
  static const _side = 28.0;
  static const _buttons = 64.0;

  @override
  Widget build(BuildContext context) {
    final times = MediaQuery.textScalerOf(
      context,
    ).scale(12 * RondoText.caption.height!).ceilToDouble();
    return SizedBox(
      height: reach + _line + times + 10 + _buttons,
      child: Stack(
        children: [
          const Positioned(
            top: 0,
            left: _side,
            right: _side,
            height: _line + 2 * reach,
            child: PositionSlider.bar(trackHeight: 4),
          ),
          // The words' touch area is higher than they are; the buttons,
          // drawn later, take what is theirs.
          Positioned(
            top: reach + _line,
            left: _side,
            right: _side,
            child: PositionLabels.bar(
              fontSize: 12,
              middle: HeardQuality(extras, onTap: onQuality, fontSize: 12),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _buttons,
            child: LayoutBuilder(
              builder: (context, constraints) => Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ((constraints.maxWidth - 272) / 2).clamp(0, 16),
                ),
                child: PlayerTransport(
                  playing: playing,
                  playIcon: 44,
                  skipIcon: 32,
                  modeIcon: 20,
                  playBox: _buttons,
                  skipBox: 56,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The codec and bitrate being heard, in plain muted text.
class HeardQuality extends ConsumerWidget {
  const HeardQuality(this.extras, {this.onTap, this.fontSize, super.key});

  final Map<String, dynamic>? extras;
  final VoidCallback? onTap;

  /// That of a caption when null.
  final double? fontSize;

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
            fontSize: fontSize,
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
    this.modeIcon = 23,
    this.playBox = 76,
    this.skipBox = 64,
    super.key,
  });

  final ValueListenable<bool> playing;

  /// The size of the play shape: 58 on the player, 46 under the lyrics.
  final double playIcon;

  /// The size of the skip shapes: 44 on the player, 34 under the lyrics.
  final double skipIcon;

  /// The size of the shuffle and repeat shapes.
  final double modeIcon;

  /// The touch areas of play and of the skips.
  final double playBox;
  final double skipBox;

  double get _width => 2 * 48 + 2 * skipBox + playBox;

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
            size: modeIcon,
            color: shuffle ? palette.accent : palette.text,
            onTap: () => controls.setShuffle(enabled: !shuffle),
          ),
        ),
        PlayerIconButton(
          icon: RondoIcons.previous,
          size: skipIcon,
          box: skipBox,
          tooltip: s.previousTrack,
          color: palette.text,
          onTap: controls.previous,
        ),
        PlayPauseShape(playing: playing, size: playIcon, box: playBox),
        PlayerIconButton(
          icon: RondoIcons.next,
          size: skipIcon,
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
            size: modeIcon,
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
    // On a page too narrow for the five they shrink together.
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
