import 'package:flutter/material.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// How a file's properties are written.
abstract final class FileFacts {
  /// "FLAC, 16 bit, 44.1 kHz"; only what is known.
  static String format(AudioSourceInfo? source) => [
    ?(source?.codec ?? source?.container)?.toUpperCase(),
    if (source?.bitDepth case final depth?) '$depth bit',
    if (source?.sampleRate case final rate?) sampleRate(rate),
  ].join(', ');

  /// "OPUS 128 kbps".
  static String short(AudioSourceInfo source) => [
    ?source.codec?.toUpperCase(),
    if (source.bitRate case final rate?) '${(rate / 1000).round()} kbps',
  ].join(' ');

  static String sampleRate(int hertz) {
    final kilo = (hertz / 1000).toStringAsFixed(1);
    return '${kilo.endsWith('.0') ? kilo.substring(0, kilo.length - 2) : kilo}'
        ' kHz';
  }

  static String size(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} KB';
    final mega = bytes / (1024 * 1024);
    if (mega >= 1000) return '${(mega / 1024).toStringAsFixed(1)} GB';
    return '${mega.toStringAsFixed(1)} MB';
  }

  /// "14 March 2024".
  static String date(BuildContext context, DateTime value) =>
      '${value.day} '
      '${MaterialLocalizations.of(context).formatMonthYear(value)}';

  /// "−1.8 dB", with a real minus sign.
  static String decibels(double gain) {
    final sign = gain < 0 ? '−' : '+';
    return '$sign${gain.abs().toStringAsFixed(1)} dB';
  }
}

/// "38 min", "1 h 12 min".
String formatMinutes(Duration value) {
  final minutes = (value.inSeconds / 60).ceil();
  if (minutes < 60) return '$minutes min';
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} h' : '${minutes ~/ 60} h $rest min';
}
