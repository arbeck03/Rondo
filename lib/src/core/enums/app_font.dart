/// The app font. Manrope is the design's font; Inter and Onest are offered
/// as alternatives. Stored values from older builds fall back to [manrope].
enum AppFont {
  manrope,
  inter,
  onest;

  static AppFont byName(String? name) => values.asNameMap()[name] ?? manrope;
}
