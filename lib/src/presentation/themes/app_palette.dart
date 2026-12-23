import 'package:flutter/material.dart';
import 'package:jplayer/src/core/enums/enums.dart';

/// The colour tokens of the Rondo design.
///
/// Values come from `design/palettes.json` (the palette boards plus the
/// redesign brief's table). The brief gives [error] only for Black & Ice; the
/// others use a red that reaches 4.5:1 on their background (tested).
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
    Color? divider,
    Color? shuffle,
    Color? onShuffle,
    Color? favourite,
    Color? downloaded,
    Color? track,
    Color? placeholder,
    Color? chevron,
    Color? sheetHandle,
  }) : _track = track,
       _placeholder = placeholder,
       _chevron = chevron,
       _sheetHandle = sheetHandle,
       divider = divider ?? raised,
       shuffle = shuffle ?? accent,
       onShuffle = onShuffle ?? onAccent,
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
    ColorTheme.blackAmber => blackAmber,
    ColorTheme.blackLilac => blackLilac,
    ColorTheme.blackJade => blackJade,
    ColorTheme.blackRose => blackRose,
    ColorTheme.blackVolt => blackVolt,
    ColorTheme.blackBone => blackBone,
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
    onAccent: Color(0xFF1A1206),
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
    divider: Color(0xFFE2E0D9),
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
    onAccent: Color(0xFF240C07),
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
    onAccent: Color(0xFF17112F),
    error: _darkError,
  );

  static const blackIce = AppPalette(
    name: 'Black & Ice',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF14171A),
    raised: Color(0xFF22272C),
    text: Color(0xFFF3F6F8),
    muted: Color(0xFFA9B2BA),
    accent: Color(0xFF7FD6FF),
    onAccent: Color(0xFF03202E),
    error: _darkError,
    divider: Color(0xFF23282D),
    track: Color(0xFF343B41),
    placeholder: Color(0xFF8D969E),
    chevron: Color(0xFF6B747C),
    sheetHandle: Color(0xFF4A535B),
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
    divider: Color(0xFFDCDBE2),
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
    onAccent: Color(0xFF1B1D05),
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
    onAccent: Color(0xFF03080A),
    error: _darkError,
    shuffle: Color(0xFF8E1AFE),
    onShuffle: Color(0xFFFBFBFD),
    favourite: Color(0xFFFF6349),
    downloaded: Color(0xFF0068E8),
  );

  /// Shuffle is a volt fill with a dark icon. Never use [shuffle] as text or
  /// an icon on the background here: it is 1.1:1 on white.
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
    divider: Color(0xFFE3E5EA),
    shuffle: Color(0xFFC8FF00),
    onShuffle: Color(0xFF03080A),
    favourite: Color(0xFFE5452B),
    downloaded: Color(0xFF0068E8),
  );

  // ---- true black (OLED), from the "Rondo OLED palettes" design ----

  static const blackAmber = AppPalette(
    name: 'Black & Amber',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF14110D),
    raised: Color(0xFF29241D),
    text: Color(0xFFF6F2EC),
    muted: Color(0xFFA9A196),
    accent: Color(0xFFFFB547),
    onAccent: Color(0xFF2A1800),
    error: _darkError,
  );

  static const blackLilac = AppPalette(
    name: 'Black & Lilac',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF111019),
    raised: Color(0xFF25222F),
    text: Color(0xFFF3F1FA),
    muted: Color(0xFFA6A2B8),
    accent: Color(0xFFC2B4FF),
    onAccent: Color(0xFF1A1238),
    error: _darkError,
  );

  static const blackJade = AppPalette(
    name: 'Black & Jade',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF0D1312),
    raised: Color(0xFF1D2725),
    text: Color(0xFFEFF7F4),
    muted: Color(0xFF97A8A3),
    accent: Color(0xFF4FE3A8),
    onAccent: Color(0xFF00281A),
    error: _darkError,
  );

  /// Error is deeper than the coral-pink accent, so it never reads as it.
  static const blackRose = AppPalette(
    name: 'Black & Rose',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF150F12),
    raised: Color(0xFF2A2126),
    text: Color(0xFFFAF1F4),
    muted: Color(0xFFAE9EA5),
    accent: Color(0xFFFF8FC0),
    onAccent: Color(0xFF33061B),
    error: Color(0xFFFF5A5F),
  );

  static const blackVolt = AppPalette(
    name: 'Black & Volt',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF0E1113),
    raised: Color(0xFF1E2427),
    text: Color(0xFFFBFBFD),
    muted: Color(0xFF9BA3A8),
    accent: Color(0xFFC8FF00),
    onAccent: Color(0xFF000000),
    error: _darkError,
  );

  static const blackBone = AppPalette(
    name: 'Black & Bone',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF121212),
    raised: Color(0xFF262626),
    text: Color(0xFFF2F0EB),
    muted: Color(0xFFA3A19C),
    accent: Color(0xFFECE4D4),
    onAccent: Color(0xFF000000),
    error: _darkError,
  );

  final String name;
  final Brightness brightness;
  final Color background;
  final Color surface;

  /// Raised fills: chips, fields, icon tiles.
  final Color raised;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color error;

  /// Hairline dividers and borders. Same as [raised] on dark palettes.
  final Color divider;

  /// The shuffle button fill when on, and the icon on it.
  final Color shuffle;
  final Color onShuffle;
  final Color favourite;
  final Color downloaded;

  final Color? _track;
  final Color? _placeholder;
  final Color? _chevron;
  final Color? _sheetHandle;

  /// The empty part of a slider, and a switch that is off.
  Color get track => _track ?? Color.lerp(raised, muted, 0.16)!;

  /// The empty part of the ring: between [raised] and [track].
  Color get ringTrack => Color.lerp(raised, track, 0.5)!;

  /// Text that waits: field hints, tabs that are not selected.
  Color get placeholder => _placeholder ?? muted;

  /// The arrow at the end of a row, and lyrics already sung.
  Color get chevron => _chevron ?? Color.lerp(raised, muted, 0.6)!;

  Color get sheetHandle => _sheetHandle ?? Color.lerp(raised, muted, 0.32)!;

  /// Labels between [muted] and [text]: the tools under the player.
  Color get soft => Color.lerp(muted, text, 0.43)!;

  /// The outline of a button that removes something.
  Color get errorOutline => Color.lerp(surface, error, 0.34)!;

  bool get isLight => brightness == Brightness.light;

  /// The scrim behind sheets and dialogs (`rgba(0,0,0,.68)` in the design).
  Color get scrim => const Color(0xAD000000);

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
    Color? divider,
    Color? shuffle,
    Color? onShuffle,
    Color? favourite,
    Color? downloaded,
    Color? track,
    Color? placeholder,
    Color? chevron,
    Color? sheetHandle,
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
    divider: divider ?? this.divider,
    shuffle: shuffle ?? this.shuffle,
    onShuffle: onShuffle ?? this.onShuffle,
    favourite: favourite ?? this.favourite,
    downloaded: downloaded ?? this.downloaded,
    track: track ?? _track,
    placeholder: placeholder ?? _placeholder,
    chevron: chevron ?? _chevron,
    sheetHandle: sheetHandle ?? _sheetHandle,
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
      divider: mix(divider, other.divider),
      shuffle: mix(shuffle, other.shuffle),
      onShuffle: mix(onShuffle, other.onShuffle),
      favourite: mix(favourite, other.favourite),
      downloaded: mix(downloaded, other.downloaded),
      track: mix(track, other.track),
      placeholder: mix(placeholder, other.placeholder),
      chevron: mix(chevron, other.chevron),
      sheetHandle: mix(sheetHandle, other.sheetHandle),
    );
  }
}
