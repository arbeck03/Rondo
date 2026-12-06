/// The nine palettes of the Rondo design (`design/palettes.json`).
///
/// The stored setting holds [name]. Theme names from JellyBox builds map to
/// the nearest palette; anything else falls back to [ColorTheme.fallback].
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

  /// The upstream colour themes and the palette closest to each.
  static const Map<String, ColorTheme> legacyNames = {
    'original': ColorTheme.blackIce,
    'inkAndIce': ColorTheme.blackIce,
    'oxblood': ColorTheme.deepSeaCoral,
    'copperNoir': ColorTheme.deepSeaCoral,
    'midnightBrass': ColorTheme.graphiteAmber,
    'champagne': ColorTheme.graphiteAmber,
    'plumVelvet': ColorTheme.inkLilac,
    'racingGreen': ColorTheme.oliveChartreuse,
    'leica': ColorTheme.paperCobalt,
    'classicBlue': ColorTheme.paperCobalt,
    'hermes': ColorTheme.mistPlum,
  };

  static ColorTheme byName(String? name) =>
      values.asNameMap()[name] ?? legacyNames[name] ?? fallback;
}
