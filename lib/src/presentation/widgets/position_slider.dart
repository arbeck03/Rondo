import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/smooth_position.dart';

class PositionSlider extends ConsumerStatefulWidget {
  const PositionSlider({this.trackHeight = 5, super.key}) : _followsBar = false;

  const PositionSlider.bar({this.trackHeight = 5, super.key})
    : _followsBar = true;

  final double trackHeight;

  final bool _followsBar;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PositionSliderState();
}

class _PositionSliderState extends ConsumerState<PositionSlider> {
  // final _sliderKey = GlobalKey(debugLabel: 'slider');
  // bool isUserInteracting = false;
  // double? temporaryUserPosition;

  @override
  Widget build(BuildContext context) {
    if (widget._followsBar) {
      final progress = ref.watch(barProgressProvider);
      return Offstage(
        offstage: progress.stopped,
        child: SeekBar(
          duration: progress.duration,
          position: progress.position,
          bufferedPosition: progress.buffered,
          playing: ref.watch(barPlayingProvider),
          trackHeight: widget.trackHeight,
          onChangeEnd: ref.read(barControlsProvider).seek,
        ),
      );
    }

    final playbackState = ref.watch(playbackProvider);

    return Offstage(
      offstage: playbackState.status == PlaybackStatus.stopped,
      child: SeekBar(
        duration: playbackState.totalDuration ?? Duration.zero,
        // Workaround for a bug where negative positions are passed which triggers an assert that stops the debugger
        // Tracked in #79
        position: playbackState.position >= Duration.zero
            ? playbackState.position
            : Duration.zero,
        bufferedPosition: playbackState.cacheProgress,
        playing: playbackState.status == PlaybackStatus.playing,
        trackHeight: widget.trackHeight,
        onChangeEnd: (value) => ref.read(playbackProvider.notifier).seek(value),
      ),
    );
    // return GestureDetector(
    //   onHorizontalDragDown: (details) {
    //     final sliderWidth = _sliderKey.currentContext?.size?.width;
    //     if (sliderWidth == null) return;
    //   },
    //   onHorizontalDragUpdate: (details) {
    //     final sliderWidth = _sliderKey.currentContext?.size?.width;
    //     if (sliderWidth == null) return;
    //   },
    //   behavior: HitTestBehavior.opaque,
    //   child: Slider(
    //     key: _sliderKey,
    //     value: isUserInteracting
    //         ? temporaryUserPosition!
    //         : min(playbackState.position.inSeconds.toDouble(), playbackState.totalDuration?.inSeconds.toDouble() ?? 0),
    //     max: playbackState.totalDuration?.inSeconds.toDouble() ?? 0,
    //     onChangeEnd: (value) {
    //       setState(() {
    //         isUserInteracting = false;
    //         temporaryUserPosition = null;
    //       });
    //       print("Seek to: ${value.toInt()}");
    //       ref.read(playbackProvider.notifier).seek(Duration(seconds: value.toInt()));
    //     },
    //     onChanged: (value) => {
    //       setState(() {
    //         temporaryUserPosition = value;
    //       }),
    //     },
    //     onChangeStart: (value) => {
    //       setState(() {
    //         isUserInteracting = true;
    //         temporaryUserPosition = value;
    //       }),
    //     },
    //   ),
    // );
  }
}

class SeekBar extends StatefulWidget {
  const SeekBar({
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    super.key,
    this.playing = false,
    this.trackHeight = 5,
    this.onChanged,
    this.onChangeEnd,
  });
  final Duration duration;
  final Duration position;
  final Duration bufferedPosition;
  final bool playing;
  final double trackHeight;
  final ValueChanged<Duration>? onChanged;
  final ValueChanged<Duration>? onChangeEnd;

  @override
  SeekBarState createState() => SeekBarState();
}

class SeekBarState extends State<SeekBar> {
  static const _hoverThumbRadius = 6.0;

  double? _dragValue;
  double? _pendingSeekValue;
  Timer? _pendingSeekTimer;
  double? _hoverX;
  late SliderThemeData _sliderThemeData;
  final _hoverTooltip = OverlayPortalController();
  final _hoverLink = LayerLink();

  @override
  void didUpdateWidget(SeekBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_pendingSeekValue != null &&
        (widget.position != oldWidget.position ||
            widget.duration != oldWidget.duration)) {
      _clearPendingSeek();
    }
  }

  @override
  void dispose() {
    _pendingSeekTimer?.cancel();
    super.dispose();
  }

  void _commitSeek(double value) {
    _pendingSeekTimer?.cancel();
    setState(() {
      _dragValue = null;
      _pendingSeekValue = value;
    });
    _pendingSeekTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted && _pendingSeekValue != null) {
        setState(() => _pendingSeekValue = null);
      }
    });
    widget.onChangeEnd?.call(Duration(milliseconds: value.round()));
  }

  void _clearPendingSeek() {
    _pendingSeekTimer?.cancel();
    _pendingSeekTimer = null;
    _pendingSeekValue = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final palette = AppPalette.from(context);
    _sliderThemeData = SliderTheme.of(context).copyWith(
      trackHeight: widget.trackHeight,
      activeTrackColor: palette.text,
      thumbColor: palette.text,
      overlayShape: SliderComponentShape.noOverlay,
      trackShape: const FullWidthSliderTrack(),
    );
  }

  void _onHover(PointerHoverEvent event) {
    setState(() => _hoverX = event.localPosition.dx);
    if (!_hoverTooltip.isShowing) _hoverTooltip.show();
  }

  void _onExit(PointerExitEvent _) {
    setState(() => _hoverX = null);
    if (_hoverTooltip.isShowing) _hoverTooltip.hide();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: _onHover,
      onExit: _onExit,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            SliderTheme(
              data: _sliderThemeData.copyWith(
                // Same thumb size as the top slider (invisible), so both
                // tracks have the same inset and end at the same pixel.
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: _hoverThumbRadius,
                  elevation: 0,
                  pressedElevation: 0,
                ),
                thumbColor: Colors.transparent,
                // What is already loaded shows a little lighter.
                activeTrackColor: Color.lerp(
                  AppPalette.from(context).track,
                  AppPalette.from(context).text,
                  0.16,
                ),
                inactiveTrackColor: AppPalette.from(context).track,
              ),
              child: ExcludeSemantics(
                child: Slider(
                  max: widget.duration.inMilliseconds.toDouble(),
                  value: min(
                    widget.bufferedPosition.inMilliseconds.toDouble(),
                    widget.duration.inMilliseconds.toDouble(),
                  ),
                  onChanged: (value) {
                    _clearPendingSeek();
                    setState(() {
                      _dragValue = value;
                    });
                    if (widget.onChanged != null) {
                      widget.onChanged!(Duration(milliseconds: value.round()));
                    }
                  },
                  onChangeEnd: _commitSeek,
                ),
              ),
            ),
            SliderTheme(
              data: _sliderThemeData.copyWith(
                inactiveTrackColor: Colors.transparent,
                // The line is plain; the knob shows while it is dragged.
                thumbShape: RoundSliderThumbShape(
                  enabledThumbRadius: _dragValue == null
                      ? 0
                      : _hoverThumbRadius,
                  elevation: 0,
                  pressedElevation: 0,
                ),
              ),
              child: SmoothPosition(
                position: widget.position,
                duration: widget.duration,
                playing:
                    widget.playing &&
                    _dragValue == null &&
                    _pendingSeekValue == null,
                builder: (context, position) => Slider(
                  max: widget.duration.inMilliseconds.toDouble(),
                  value: min(
                    _dragValue ??
                        _pendingSeekValue ??
                        position.inMicroseconds / 1000,
                    widget.duration.inMilliseconds.toDouble(),
                  ),
                  onChanged: (value) {
                    _clearPendingSeek();
                    setState(() {
                      _dragValue = value;
                    });
                    if (widget.onChanged != null) {
                      widget.onChanged!(Duration(milliseconds: value.round()));
                    }
                  },
                  onChangeEnd: _commitSeek,
                ),
              ),
            ),
            _hoverPreview(constraints.maxWidth),
          ],
        ),
      ),
    );
  }

  Widget _hoverPreview(double width) {
    final hoverX = _hoverX;
    final durationMs = widget.duration.inMilliseconds;
    const inset = 0.0;
    final trackWidth = width;
    final active = hoverX != null && durationMs > 0 && trackWidth > 0;

    final fraction = !active
        ? 0.0
        : _dragValue != null
        ? (_dragValue! / durationMs).clamp(0.0, 1.0)
        : ((hoverX - inset) / trackWidth).clamp(0.0, 1.0);
    final target = Duration(milliseconds: (durationMs * fraction).round());
    final colors = Theme.of(context).colorScheme;
    final thumbColor = _sliderThemeData.thumbColor ?? colors.primary;
    final showsGhost = active && _dragValue == null;

    return Positioned(
      left: inset + max(trackWidth, 0) * fraction - _hoverThumbRadius,
      width: _hoverThumbRadius * 2,
      top: 0,
      bottom: 0,
      child: IgnorePointer(
        child: Center(
          child: CompositedTransformTarget(
            link: _hoverLink,
            child: OverlayPortal(
              controller: _hoverTooltip,
              overlayChildBuilder: (context) => Align(
                alignment: Alignment.topLeft,
                child: CompositedTransformFollower(
                  link: _hoverLink,
                  targetAnchor: Alignment.topCenter,
                  followerAnchor: Alignment.bottomCenter,
                  offset: const Offset(0, -6),
                  child: IgnorePointer(
                    child: active
                        ? _HoverTimeBubble(label: formatPlaybackTime(target))
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              child: Container(
                width: _hoverThumbRadius * 2,
                height: _hoverThumbRadius * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: showsGhost
                      ? thumbColor.withValues(alpha: 0.45)
                      : Colors.transparent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded slider track that uses the whole width, so the line starts and
/// ends where the text above and below it does.
class FullWidthSliderTrack extends RoundedRectSliderTrackShape {
  const FullWidthSliderTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final height = sliderTheme.trackHeight ?? 5;
    return Rect.fromLTWH(
      offset.dx,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width,
      height,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 0,
  }) => super.paint(
    context,
    offset,
    parentBox: parentBox,
    sliderTheme: sliderTheme,
    enableAnimation: enableAnimation,
    textDirection: textDirection,
    thumbCenter: thumbCenter,
    secondaryOffset: secondaryOffset,
    isDiscrete: isDiscrete,
    isEnabled: isEnabled,
    additionalActiveTrackHeight: 0,
  );
}

class _HoverTimeBubble extends StatelessWidget {
  const _HoverTimeBubble({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: Themes.tooltipDecoration(context),
    child: Padding(
      padding: Themes.tooltipPadding,
      child: Text(
        label,
        style: Themes.tooltipTextStyle(context).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );
}
