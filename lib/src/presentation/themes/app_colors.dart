import 'package:flutter/material.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/themes/app_palette.dart';

/// The colour roles the existing widgets use, derived from an [AppPalette].
///
/// New code should read [AppPalette] directly; this extension keeps the older
/// widgets working until their screens are rebuilt.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.accent,
    required this.panel,
    required this.surface,
    required this.surfaceRaised,
    required this.chip,
    required this.indicator,
    this.brightness = Brightness.dark,
    this.text = Colors.white,
    this.sheet = const Color(0xFF212121),
    this.sheetAlt = const Color(0xFF424242),
    this.banner = const Color(0xFF383A3F),
    this.card = const Color(0xFF2A2A2E),
    this.field = fieldFill,
    this.onField = onFieldFill,
    this.muted = const Color(0xFF9E9E9E),
    this.scrim = const Color(0x8C000000),
    this.onScrim = const Color(0xFFFFFFFF),
    this.track = const Color(0xFFE0E0E0),
    this.trackBuffered = const Color(0xFFFFFFFF),
    this.accentText,
  });

  factory AppColors.fromPalette(AppPalette p) => AppColors(
    primary: p.accent,
    accent: p.accent,
    panel: p.surface,
    surface: p.isLight ? p.background : p.surface,
    surfaceRaised: p.raised,
    chip: p.raised,
    indicator: p.raised,
    brightness: p.brightness,
    text: p.text,
    sheet: p.surface,
    sheetAlt: p.raised,
    banner: p.raised,
    card: p.surface,
    field: p.raised,
    onField: p.text,
    muted: p.muted,
    scrim: p.scrim,
    track: p.raised,
    trackBuffered: p.muted,
    accentText: p.onAccent,
  );

  factory AppColors.of(ColorTheme theme) =>
      AppColors.fromPalette(AppPalette.of(theme));

  static final AppColors _fallback = AppColors.fromPalette(
    AppPalette.blackIce,
  );

  static AppColors from(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? _fallback;

  final Color primary;
  final Color accent;
  final Color panel;
  final Color surface;
  final Color surfaceRaised;
  final Color chip;
  final Color indicator;
  final Brightness brightness;
  final Color text;
  final Color sheet;
  final Color sheetAlt;
  final Color banner;
  final Color card;
  final Color field;
  final Color onField;
  final Color muted;
  final Color scrim;
  final Color onScrim;
  final Color track;
  final Color trackBuffered;

  /// Text and icons on an accent fill; the palette's onAccent.
  final Color? accentText;

  bool get isLight => brightness == Brightness.light;

  Color get artist => isLight ? text : primary;

  Color coverTint(Color cover) => isLight
      ? Color.lerp(surface, cover, 0.35)!
      : Color.lerp(Colors.black, cover, 0.5)!;

  static const fieldFill = Color(0xFFEEEEEE);
  static const onFieldFill = Color(0xDD000000);
  static const onFieldHint = Color(0x8A000000);
  static const _darkText = Color(0xFF141414);

  Color get onPrimaryFill => accentText ?? readableOn(primary);

  Color get onAccent => accentText ?? readableOn(accent);

  Color get secondaryText => muted;

  Color subtle(double alpha) =>
      text.withValues(alpha: isLight ? alpha * 0.5 : alpha);

  static Color readableOn(Color fill) {
    final luminance = fill.computeLuminance();
    final onWhite = 1.05 / (luminance + 0.05);
    final onDark = (luminance + 0.05) / (_darkText.computeLuminance() + 0.05);
    return onDark > onWhite ? _darkText : Colors.white;
  }

  Color get tint => Color.alphaBlend(primary.withValues(alpha: 0.18), panel);

  @override
  AppColors copyWith({
    Color? primary,
    Color? accent,
    Color? panel,
    Color? surface,
    Color? surfaceRaised,
    Color? chip,
    Color? indicator,
    Brightness? brightness,
    Color? text,
    Color? sheet,
    Color? sheetAlt,
    Color? banner,
    Color? card,
    Color? field,
    Color? onField,
    Color? muted,
    Color? scrim,
    Color? onScrim,
    Color? track,
    Color? trackBuffered,
    Color? accentText,
  }) => AppColors(
    primary: primary ?? this.primary,
    accent: accent ?? this.accent,
    panel: panel ?? this.panel,
    surface: surface ?? this.surface,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    chip: chip ?? this.chip,
    indicator: indicator ?? this.indicator,
    brightness: brightness ?? this.brightness,
    text: text ?? this.text,
    sheet: sheet ?? this.sheet,
    sheetAlt: sheetAlt ?? this.sheetAlt,
    banner: banner ?? this.banner,
    card: card ?? this.card,
    field: field ?? this.field,
    onField: onField ?? this.onField,
    muted: muted ?? this.muted,
    scrim: scrim ?? this.scrim,
    onScrim: onScrim ?? this.onScrim,
    track: track ?? this.track,
    trackBuffered: trackBuffered ?? this.trackBuffered,
    accentText: accentText ?? this.accentText,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      indicator: Color.lerp(indicator, other.indicator, t)!,
      brightness: t < 0.5 ? brightness : other.brightness,
      text: Color.lerp(text, other.text, t)!,
      sheet: Color.lerp(sheet, other.sheet, t)!,
      sheetAlt: Color.lerp(sheetAlt, other.sheetAlt, t)!,
      banner: Color.lerp(banner, other.banner, t)!,
      card: Color.lerp(card, other.card, t)!,
      field: Color.lerp(field, other.field, t)!,
      onField: Color.lerp(onField, other.onField, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      onScrim: Color.lerp(onScrim, other.onScrim, t)!,
      track: Color.lerp(track, other.track, t)!,
      trackBuffered: Color.lerp(trackBuffered, other.trackBuffered, t)!,
      accentText: Color.lerp(accentText, other.accentText, t),
    );
  }
}
