import 'package:flutter/painting.dart';

/// The type scale of the Rondo design. Sizes and weights come from the
/// `design/screens` mockups; colours are applied by the widgets.
abstract final class RondoText {
  /// Screen titles ("Settings", "Music"): 30/800, -0.02em.
  static const screenTitle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.25,
  );

  /// Album and artist names on detail pages.
  static const heroTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.24,
    height: 1.25,
  );

  /// Section headers and sheet titles: 18/800, -0.01em.
  static const sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.18,
    height: 1.3,
  );

  /// Sheet headers that name an item, empty-state titles: 16/800.
  static const itemTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1.35,
  );

  /// List row titles: 15/600 (15/700 for the playing row and settings).
  static const rowTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static const rowTitleStrong = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  /// Body copy in dialogs: 14/500, 21 px line.
  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  /// Field input text: 14/600.
  static const input = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

  /// Buttons: 14/800.
  static const button = TextStyle(fontSize: 14, fontWeight: FontWeight.w800);

  /// Chips and card titles: 13/700.
  static const chip = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  /// Group labels above settings and picker options: 13/800, accent.
  static const groupLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w800,
  );

  /// Secondary lines: 12/500, muted.
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  /// Field labels and small actions ("See all"): 12/700.
  static const label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.5,
  );

  /// Bottom navigation labels: 11/500 (11/700 when selected).
  static const nav = TextStyle(fontSize: 11, fontWeight: FontWeight.w500);
}
