import 'package:flutter/painting.dart';

/// The type scale of the Rondo design (`design/v2/Kit`). Two weights do
/// almost everything: 600 for names and actions, 400 for the second line.
/// Colours are applied by the widgets.
abstract final class RondoText {
  /// The first screen's one sentence.
  static const welcomeTitle = TextStyle(
    fontSize: 62,
    fontWeight: FontWeight.w600,
    letterSpacing: -3.41,
    height: 0.96,
  );

  /// The question of a setup step.
  static const setupTitle = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w600,
    letterSpacing: -1.44,
    height: 1.08,
  );

  /// The artist's name at the top of their page.
  static const artistName = TextStyle(
    fontSize: 46,
    fontWeight: FontWeight.w600,
    letterSpacing: -2.07,
    height: 1,
  );

  /// Page titles ("Library", "Settings").
  static const screenTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.96,
    height: 1.2,
  );

  /// The one big line of an empty or failed page.
  static const stateTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w600,
    letterSpacing: -1.19,
    height: 1.1,
  );

  /// The song in the player, album and playlist names on their pages.
  static const heroTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.7,
    height: 1.25,
  );

  /// Sheet and dialog titles.
  static const sheetTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.44,
    height: 1.25,
  );

  /// Section headers ("Comes back").
  static const sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    height: 1.2,
  );

  /// The item a sheet is about.
  static const itemTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// List row titles.
  static const rowTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// Rows of a menu, switches and choices.
  static const menuRow = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  /// Names under covers and in the mini player.
  static const tileTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Explanations: dialogs, notes under a title.
  static const body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  /// Field input text.
  static const input = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  static const button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// Chips, tabs, and small actions ("See all").
  static const chip = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static const label = chip;

  /// The title above a group of settings, inside sheets and pages.
  static const groupLabel = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// Second lines.
  static const caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  /// Times, counts and sizes: every digit is as wide as the next.
  static const tabular = [FontFeature.tabularFigures()];
}
