/// The nine palettes of the Rondo design (`design/palettes.json`).
///
/// The stored setting holds [name]; values from older builds that are not in
/// this list fall back to [ColorTheme.fallback].
enum ColorTheme {
  graphiteAmber,
  paperCobalt,
  deepSeaCoral,
  inkLilac,
  blackIce,
  mistPlum,
  oliveChartreuse,
  inkVolt,
  cloudGrape;

  static const ColorTheme fallback = ColorTheme.blackIce;

  static ColorTheme byName(String? name) =>
      values.asNameMap()[name] ?? fallback;
}
