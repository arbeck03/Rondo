import 'dart:ui' show Brightness;

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/themes/app_palette.dart';

/// The palette on the desktop: the shared one, with the desktop boards' own
/// values for Black & Ice, and one surface for bars, panels and menus. The
/// phone keeps the shared values.
AppPalette deskPalette(ColorTheme theme) {
  final palette = AppPalette.of(theme);
  if (theme != ColorTheme.blackIce) {
    return palette.copyWith(elevated: palette.surface);
  }
  return palette.copyWith(
    surface: const Color(0xFF14171A),
    elevated: const Color(0xFF14171A),
    raised: const Color(0xFF22272C),
    muted: const Color(0xFFA9B2BA),
    divider: const Color(0xFF2B3136),
    dim: const Color(0xFF343B41),
  );
}

/// Sizes of the desktop design, measured on the boards in `design/desktop-v2`.
abstract final class DeskMetrics {
  static const titleBarHeight = 60.0;
  static const sidebarWidth = 232.0;

  /// The sidebar in a small window: icons only.
  static const railWidth = 72.0;

  /// Below this window width the sidebar is the rail.
  static const railBelow = 1200.0;
  static const playerBarHeight = 84.0;

  /// The gap between the player bar (or side panel) and its neighbours.
  static const floatGap = 12.0;

  /// What the player bar takes from the window's bottom, gap included.
  static const double playerBarSpace = playerBarHeight + floatGap;

  /// The side panel with a gap on both sides, until it is resized.
  static const nowPanelWidth = 396.0;

  /// How narrow and wide the side panel may be dragged.
  static const nowPanelMin = 320.0;
  static const nowPanelMax = 760.0;

  /// The content keeps at least this width beside a docked side panel.
  static const contentMin = 440.0;

  /// Bottom padding of scrolling content, which fades out over
  /// [contentFade].
  static const contentBottom = 48.0;
  static const contentFade = 44.0;
  static const contentSide = 24.0;
  static const contentTop = 14.0;

  /// The content's right side has this much more room than its left.
  static const contentEndExtra = 8.0;

  static const searchWidth = 420.0;
  static const searchWidthNarrow = 360.0;
  static const searchDropdownWidth = 520.0;

  /// From the content's left edge to the search field: Back and Forward.
  static const searchInset = 90.0;

  /// Below this window width the side panel floats over the content.
  static const panelOverlayBelow = 1280.0;

  static const minWindow = Size(1120, 700);
  static const defaultWindow = Size(1440, 900);

  static double sidebarFor(double windowWidth) =>
      windowWidth < railBelow ? railWidth : sidebarWidth;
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
  static const cover = 14.0;
  static const smallCover = 7.0;

  /// Menu rows.
  static const item = 12.0;

  /// Rows, selects and other rounded controls.
  static const button = 16.0;
  static const menu = 24.0;
  static const card = 28.0;
  static const panel = 28.0;
  static const dialog = 28.0;
}

/// The desktop type scale. Colours are applied by the widgets; the family
/// comes from the theme. Every style sets its letter spacing, or Material's
/// wider default applies.
abstract final class DeskText {
  static const pageTitle = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w600,
    letterSpacing: -1.44,
    height: 1.1,
  );

  /// The name of an album, playlist or Drift at the top of its page.
  static const hero = TextStyle(
    fontSize: 46,
    fontWeight: FontWeight.w600,
    letterSpacing: -2.07,
    height: 1.05,
  );
  static const sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    height: 1.3,
  );
  static const dialogTitle = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.42,
    height: 1.3,
  );
  static const TextStyle emptyTitle = dialogTitle;

  /// The name next to the mark in the title bar.
  static const brand = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.38,
    height: 1.3,
  );

  /// Navigation rows, song titles, card titles and settings rows.
  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
  );
  static const TextStyle bodyStrong = body;

  /// The playing song in the player bar.
  static const playing = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0,
  );
  static const button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0,
  );

  /// Menu items, table cells, pins.
  static const menu = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.35,
    letterSpacing: 0,
  );
  static const chip = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
  );

  /// Second lines and the labels above groups.
  static const caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.35,
    letterSpacing: 0,
  );
  static const TextStyle columnHeader = caption;
  static const TextStyle overline = caption;

  /// Times and numbers that must not jump as they change.
  static const time = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.35,
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: 0,
  );
  static const small = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
    letterSpacing: 0,
  );
  static const badge = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
  );

  /// The default desktop font; the Interface setting can change it.
  static const String family = FontFamily.onest;
}

/// Shadows are black on every palette.
abstract final class DeskShadow {
  /// Under a cover in a page header.
  static const cover = [
    BoxShadow(color: Color(0x59000000), blurRadius: 28, offset: Offset(0, 12)),
  ];

  /// Menus, dialogs, popovers and a side panel that floats. Light schemes
  /// get a faint one: the boards' depth is meant for black.
  static List<BoxShadow> floating(AppPalette palette) => [
    BoxShadow(
      color: palette.brightness == Brightness.dark
          ? const Color(0xBF000000)
          : const Color(0x33000000),
      blurRadius: 70,
      offset: const Offset(0, 24),
    ),
  ];
}

/// Colours that belong to the art and not to a scheme.
abstract final class DeskArt {
  /// Round the Drift ring, once around and back to the first.
  static const driftRing = [
    Color(0xFF7FD6FF),
    Color(0xFF4B5BD6),
    Color(0xFFB44CC8),
    Color(0xFFFF7A59),
    Color(0xFFFBB917),
    Color(0xFF7FD6FF),
  ];

  /// The grounds of Liked songs and On Repeat, which have no cover.
  static const likedGround = Color(0xFFB3204D);
  static const onRepeatGround = Color(0xFF0F6B5C);
  static const smartGround = Color(0xFF4B3A86);
}

/// Text on artwork, whose colours don't follow the palette.
abstract final class DeskInk {
  static const onDark = Color(0xFFFFFFFF);
  static const onLight = Color(0xFF000000);

  /// White or black, whichever reads on [ground].
  static Color on(Color ground) =>
      ground.computeLuminance() < 0.4 ? onDark : onLight;
}
