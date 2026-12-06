import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/app_palette.dart';
import 'package:jplayer/src/core/audio/quality_extras.dart';

class AudioQualityBadge extends StatelessWidget {
  const AudioQualityBadge({
    this.codec,
    this.bitRate,
    this.sampleRate,
    this.label,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 10,
    super.key,
  });

  factory AudioQualityBadge.heard(
    Map<String, dynamic>? extras, {
    Color? backgroundColor,
    Color? textColor,
    double fontSize = 10,
    Key? key,
  }) {
    final quality = QualityExtras.heard(extras);
    return AudioQualityBadge(
      codec: quality.codec,
      bitRate: quality.bitRate,
      sampleRate: quality.sampleRate,
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: fontSize,
      key: key,
    );
  }

  final String? codec;
  final int? bitRate;
  final int? sampleRate;
  final String? label;
  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final bitrateLabel = bitRate != null
        ? '${(bitRate! / 1000).round()}kbps'
        : null;
    final freqLabel = sampleRate != null
        ? '${(sampleRate! / 1000.0).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}kHz'
        : null;

    final qualityParts = [
      if (bitrateLabel != null) bitrateLabel,
      if (freqLabel != null) freqLabel,
    ].join('/');

    final label =
        this.label ??
        [
          if (codec != null) codec!.toUpperCase(),
          if (qualityParts.isNotEmpty) qualityParts,
        ].join(' ');

    if (label.isEmpty) return const SizedBox.shrink();

    final palette = AppPalette.from(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: palette.divider),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: textColor ?? palette.muted,
          height: 1.35,
        ),
      ),
    );
  }
}
