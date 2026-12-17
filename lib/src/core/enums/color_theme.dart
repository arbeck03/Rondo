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
  cloudGrape,
  blackAmber,
  blackLilac,
  blackJade,
  blackRose,
  blackVolt,
  blackBone;

  static const ColorTheme fallback = ColorTheme.blackIce;

  /// The order of the scheme picker: Black & Ice, the other true-black
  /// (OLED) schemes, then the rest.
  static const List<ColorTheme> pickerOrder = [
    blackIce,
    blackAmber,
    blackLilac,
    blackJade,
    blackRose,
    blackVolt,
    blackBone,
    graphiteAmber,
    inkLilac,
    deepSeaCoral,
    oliveChartreuse,
    inkVolt,
    paperCobalt,
    mistPlum,
    cloudGrape,
  ];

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
