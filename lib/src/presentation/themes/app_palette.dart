import 'package:flutter/material.dart';
import 'package:jplayer/src/core/enums/enums.dart';

/// The colour tokens of the Rondo design.
///
/// Values come from `design/palettes.json`. Only Black & Ice specifies
/// [onAccent] and [error]; for the others [onAccent] is a dark tint of the
/// accent or white, whichever reads better on it, and [error] is a red that
/// reaches 4.5:1 on the background (checked in app_colors_contrast_test).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.name,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.raised,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.error,
    Color? shuffle,
    Color? favourite,
    Color? downloaded,
  }) : shuffle = shuffle ?? accent,
       favourite = favourite ?? accent,
       downloaded = downloaded ?? accent;

  factory AppPalette.of(ColorTheme theme) => switch (theme) {
    ColorTheme.graphiteAmber => graphiteAmber,
    ColorTheme.paperCobalt => paperCobalt,
    ColorTheme.deepSeaCoral => deepSeaCoral,
    ColorTheme.inkLilac => inkLilac,
    ColorTheme.blackIce => blackIce,
    ColorTheme.mistPlum => mistPlum,
    ColorTheme.oliveChartreuse => oliveChartreuse,
    ColorTheme.inkVolt => inkVolt,
    ColorTheme.cloudGrape => cloudGrape,
  };

  static AppPalette from(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? blackIce;

  static const _darkError = Color(0xFFFF8A80);
  static const _lightError = Color(0xFFB3261E);

  static const graphiteAmber = AppPalette(
    name: 'Graphite & Amber',
    brightness: Brightness.dark,
    background: Color(0xFF121214),
    surface: Color(0xFF1C1C20),
    raised: Color(0xFF2A2A30),
    text: Color(0xFFF4F2EE),
    muted: Color(0xFFA5A3AA),
    accent: Color(0xFFF2A93B),
    onAccent: Color(0xFF1F1608),
    error: _darkError,
  );

  static const paperCobalt = AppPalette(
    name: 'Paper & Cobalt',
    brightness: Brightness.light,
    background: Color(0xFFF8F7F4),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFECEAE4),
    text: Color(0xFF17181C),
    muted: Color(0xFF5F616A),
    accent: Color(0xFF2B47D9),
    onAccent: Color(0xFFFFFFFF),
    error: _lightError,
  );

  static const deepSeaCoral = AppPalette(
    name: 'Deep Sea & Coral',
    brightness: Brightness.dark,
    background: Color(0xFF0C1719),
    surface: Color(0xFF132326),
    raised: Color(0xFF1F3438),
    text: Color(0xFFEAF3F1),
    muted: Color(0xFF94ADAB),
    accent: Color(0xFFFF8068),
    onAccent: Color(0xFF21110E),
    error: _darkError,
  );

  static const inkLilac = AppPalette(
    name: 'Ink & Lilac',
    brightness: Brightness.dark,
    background: Color(0xFF100F18),
    surface: Color(0xFF1A1827),
    raised: Color(0xFF282539),
    text: Color(0xFFF1EFF9),
    muted: Color(0xFFA5A1BA),
    accent: Color(0xFFB7A6FF),
    onAccent: Color(0xFF181621),
    error: _darkError,
  );

  static const blackIce = AppPalette(
    name: 'Black & Ice',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF101214),
    raised: Color(0xFF212529),
    text: Color(0xFFF3F6F8),
    muted: Color(0xFF9AA3AB),
    accent: Color(0xFF7FD6FF),
    onAccent: Color(0xFF03202E),
    error: _darkError,
  );

  static const mistPlum = AppPalette(
    name: 'Mist & Plum',
    brightness: Brightness.light,
    background: Color(0xFFF2F2F5),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFE4E3E9),
    text: Color(0xFF1A1720),
    muted: Color(0xFF5E5A68),
    accent: Color(0xFF8A2C6F),
    onAccent: Color(0xFFFFFFFF),
    error: _lightError,
  );

  static const oliveChartreuse = AppPalette(
    name: 'Olive & Chartreuse',
    brightness: Brightness.dark,
    background: Color(0xFF14150F),
    surface: Color(0xFF1F2118),
    raised: Color(0xFF303325),
    text: Color(0xFFF2F2E6),
    muted: Color(0xFFA8AA95),
    accent: Color(0xFFD9E35B),
    onAccent: Color(0xFF1C1E0C),
    error: _darkError,
  );

  static const inkVolt = AppPalette(
    name: 'Ink & Volt',
    brightness: Brightness.dark,
    background: Color(0xFF03080A),
    surface: Color(0xFF101416),
    raised: Color(0xFF1E2427),
    text: Color(0xFFFBFBFD),
    muted: Color(0xFF9BA3A8),
    accent: Color(0xFFC8FF00),
    onAccent: Color(0xFF1A2100),
    error: _darkError,
    shuffle: Color(0xFF8E1AFE),
    favourite: Color(0xFFFF6349),
    downloaded: Color(0xFF0068E8),
  );

  /// The design gives Cloud & Grape a "Volt" shuffle colour, but #C8FF00 is
  /// 1.1:1 on its white background, so shuffle uses the accent here.
  static const cloudGrape = AppPalette(
    name: 'Cloud & Grape',
    brightness: Brightness.light,
    background: Color(0xFFFBFBFD),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFECEDF2),
    text: Color(0xFF03080A),
    muted: Color(0xFF596065),
    accent: Color(0xFF8E1AFE),
    onAccent: Color(0xFFFFFFFF),
    error: _lightError,
    favourite: Color(0xFFE5452B),
    downloaded: Color(0xFF0068E8),
  );

  final String name;
  final Brightness brightness;
  final Color background;
  final Color surface;

  /// Raised fills (chips, fields, icon tiles) and hairline dividers.
  final Color raised;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color error;
  final Color shuffle;
  final Color favourite;
  final Color downloaded;

  bool get isLight => brightness == Brightness.light;

  /// The scrim behind sheets and dialogs (`rgba(0,0,0,.55)` in the design).
  Color get scrim => const Color(0x8C000000);

  @override
  AppPalette copyWith({
    String? name,
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? raised,
    Color? text,
    Color? muted,
    Color? accent,
    Color? onAccent,
    Color? error,
    Color? shuffle,
    Color? favourite,
    Color? downloaded,
  }) => AppPalette(
    name: name ?? this.name,
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    error: error ?? this.error,
    shuffle: shuffle ?? this.shuffle,
    favourite: favourite ?? this.favourite,
    downloaded: downloaded ?? this.downloaded,
  );

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      name: t < 0.5 ? name : other.name,
      brightness: t < 0.5 ? brightness : other.brightness,
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      raised: mix(raised, other.raised),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      error: mix(error, other.error),
      shuffle: mix(shuffle, other.shuffle),
      favourite: mix(favourite, other.favourite),
      downloaded: mix(downloaded, other.downloaded),
    );
  }
}
