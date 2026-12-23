import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';

/// The 5 px line with a knob: volume, and the sleep timer's amount.
class LineSlider extends StatelessWidget {
  const LineSlider({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.onChangeEnd,
    this.semanticValue,
    this.color,
    this.min = 0,
    this.max = 1,
    this.divisions,
    super.key,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final String semanticLabel;

  /// Read instead of a percentage.
  final String? semanticValue;

  /// The text colour when null.
  final Color? color;
  final double min;
  final double max;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final tint = color ?? p.text;
    return MergeSemantics(
      child: Semantics(
        label: semanticLabel,
        child: SliderTheme(
          data: SliderThemeData(
            trackHeight: 5,
            activeTrackColor: tint,
            inactiveTrackColor: p.track,
            disabledActiveTrackColor: p.track,
            disabledInactiveTrackColor: p.track,
            thumbColor: tint,
            disabledThumbColor: p.muted,
            overlayShape: SliderComponentShape.noOverlay,
            tickMarkShape: SliderTickMarkShape.noTickMark,
            trackShape: const FullWidthSliderTrack(),
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 8,
              elevation: 0,
              pressedElevation: 0,
            ),
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            semanticFormatterCallback: (value) =>
                semanticValue ??
                '${((value - min) / (max - min) * 100).round()}%',
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ),
    );
  }
}
