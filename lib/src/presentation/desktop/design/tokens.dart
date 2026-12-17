import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:jplayer/resources/resources.dart';

/// Sizes of the desktop design, measured on the boards in `design/desktop`.
abstract final class DeskMetrics {
  static const titleBarHeight = 44.0;
  static const sidebarWidth = 248.0;
  static const playerBarHeight = 84.0;

  /// The gap between the floating player bar (or Now panel) and its
  /// neighbours.
  static const floatGap = 12.0;

  /// The Now panel including its margins, until it is resized.
  static const nowPanelWidth = 372.0;

  /// How narrow and wide the Now panel may be dragged.
  static const nowPanelMin = 320.0;
  static const nowPanelMax = 760.0;

  /// The content keeps at least this width beside a docked Now panel.
  static const contentMin = 440.0;

  /// Bottom padding of scrolling content, which runs under the player bar.
  static const contentBottom = 112.0;
  static const contentSide = 32.0;
  static const contentTop = 28.0;
  static const searchWidth = 520.0;

  /// Below this window width the Now panel floats over the content.
  static const panelOverlayBelow = 1280.0;

  static const minWindow = Size(1120, 700);
  static const defaultWindow = Size(1440, 900);
}

/// The app's motion: short, eased out, never bouncing. One curve for
/// everything that moves, so the window feels of a piece.
abstract final class DeskMotion {
  /// Fast and gentle at the end, like the system's own panels and sheets.
  static const curve = Cubic(0.32, 0.72, 0, 1);

  /// Hovers, presses and other small changes.
  static const quick = Duration(milliseconds: 160);

  /// Panels, pages and popovers.
  static const standard = Duration(milliseconds: 300);
}

abstract final class DeskRadius {
  static const cover = 12.0;
  static const smallCover = 6.0;
  static const button = 10.0;
  static const menu = 14.0;
  static const card = 16.0;
  static const panel = 20.0;
  static const dialog = 22.0;
}

/// The desktop type scale. Colours are applied by the widgets; the family
/// comes from the theme.
abstract final class DeskText {
  static const pageTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.64,
    height: 1.15,
  );
  static const sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    height: 1.3,
  );
  static const dialogTitle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w800,
    height: 1.3,
  );
  static const emptyTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    height: 1.35,
  );

  /// Navigation rows, song titles, card titles and settings rows.
  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );
  static const bodyStrong = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );
  static const button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    height: 1.25,
  );

  /// Menu items, chips, sub-navigation.
  static const menu = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );
  static const chip = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );
  static const columnHeader = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  /// Upper-case labels above groups ("PINNED", "SORT BY").
  static const overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.66,
    height: 1.35,
  );
  static const small = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );
  static const badge = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    height: 1.2,
  );

  /// The default desktop font; the Interface setting can change it.
  static const String family = FontFamily.manrope;
}

/// Shadows are black on every palette.
abstract final class DeskShadow {
  /// Under a cover in a page header.
  static const cover = [
    BoxShadow(color: Color(0x59000000), blurRadius: 28, offset: Offset(0, 12)),
  ];

  static const menu = [
    BoxShadow(color: Color(0x99000000), blurRadius: 48, offset: Offset(0, 18)),
  ];
  static const dialog = [
    BoxShadow(color: Color(0x99000000), blurRadius: 60, offset: Offset(0, 24)),
  ];
  static const playerBar = [
    BoxShadow(color: Color(0x8C000000), blurRadius: 32, offset: Offset(0, -12)),
  ];
}

/// Text on artwork, whose colours don't follow the palette.
abstract final class DeskInk {
  static const onDark = Color(0xFFFFFFFF);
  static const onLight = Color(0xFF000000);

  /// White or black, whichever reads on [ground].
  static Color on(Color ground) =>
      ground.computeLuminance() < 0.4 ? onDark : onLight;
}
