/// The app font. Onest is the default; Manrope (the design's font) and
/// Inter are offered as alternatives. Unknown stored values fall back to
/// [onest].
enum AppFont {
  manrope,
  inter,
  onest;

  static AppFont byName(String? name) => values.asNameMap()[name] ?? onest;
}
