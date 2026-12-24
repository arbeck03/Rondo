// The strings are SVG markup: their parts join without a space.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The icons of the desktop boards: 24×24, 1.9 px round strokes; filled ones are
/// stroked too, which rounds their corners. Paths are copied from
/// `design/desktop-v2`.
enum DeskIcons {
  back('<path d="M15 5l-7 7 7 7"/>'),
  forward('<path d="M9 5l7 7-7 7"/>'),
  chevronDown('<path d="M6 9l6 6 6-6"/>'),
  arrowUp('<path d="M12 19V5M6 11l6-6 6 6"/>'),
  arrowDown('<path d="M12 5v14M6 13l6 6 6-6"/>'),
  chevronRight('<path d="M9 6l6 6-6 6"/>'),
  unfold('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),
  server('<path d="M4 5h16v6H4zM4 13h16v6H4zM8 8h.01M8 16h.01"/>'),
  search(
    '<path d="M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM16.2 16.2L20.5 20.5"/>',
  ),
  home('<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/>'),
  browse('<path d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z"/>'),

  /// Records on a shelf: Library.
  library('<path d="M5 4v16M10 4v16M14.5 4.6l5 14.8"/>'),

  /// A notebook: Journal.
  journal(
    '<path d="M5 4h11a3 3 0 0 1 3 3v13H8a3 3 0 0 1-3-3zM5 17a3 3 0 0 1 3-3h11"/>',
  ),
  user(
    '<path d="M12 4a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM4.5 20c1-4 4-5.5 7.5-5.5s6.5 1.5 7.5 5.5"/>',
  ),
  chevronUp('<path d="M6 15l6-6 6 6"/>'),

  /// The three bars of the song that plays.
  bars('<path d="M6 12v5M12 7v10M18 10v7"/>', strokeWidth: 3),

  /// The two lines that move a row.
  drag('<path d="M5 9h14M5 15h14"/>'),
  grid(
    '<path d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z"/>',
  ),
  rows('<path d="M4 6h16M4 12h16M4 18h16"/>'),
  bookmark('<path d="M7 4h10v16l-5-4-5 4z"/>'),
  bag('<path d="M6 8h12l1 12H5zM9 8V7a3 3 0 0 1 6 0v1"/>'),
  eye(
    '<path d="M2.5 12S6 5.5 12 5.500 21.500 12 21.500 12 18 18.500 12 18.500 2.500 12 2.500 12zM12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z"/>',
  ),
  plug(
    '<path d="M9 4v5M15 4v5M6 9h12v3a6 6 0 0 1-12 0zM12 18v3"/>',
  ),
  pulse('<path d="M4 12h4l2-6 4 12 2-6h4"/>'),
  heart(
    '<path d="M12 20S4 15 4 9.2A4.2 4.2 0 0 1 12 7a4.2 4.2 0 0 1 8 2.2C20 15 12 20 12 20z"/>',
  ),
  heartFilled(
    '<path d="M12 20S4 15 4 9.2A4.2 4.2 0 0 1 12 7a4.2 4.2 0 0 1 8 2.2C20 15 12 20 12 20z"/>',
    filled: true,
  ),
  download('<path d="M12 4v11M7 11l5 5 5-5M5 20h14"/>'),
  downloaded(
    '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.8 2.8L16 9.8"/>',
  ),
  stats('<path d="M5 20V11M10 20V5M15 20v-7M20 20V8"/>'),
  offline(
    '<path d="M3 3l18 18M8.5 16.5a5 5 0 0 1 7 0M5 13a10 10 0 0 1 '
    '4.5-2.6M19 13a10 10 0 0 0-2.4-1.7M2 9.5a15 15 0 0 1 5-3M22 9.5a15 15 '
    '0 0 0-11-3.4M12 20h.01"/>',
  ),
  settings('<path d="M4 8h9M17 8h3M15 6v4M4 16h3M11 16h9M9 14v4"/>'),
  plus('<path d="M12 5v14M5 12h14"/>'),
  close('<path d="M6 6l12 12M18 6L6 18"/>'),
  check('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
  checkCircle(
    '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.8 2.8L16 9.8"/>',
  ),
  more('<path d="M5 12h.01M12 12h.01M19 12h.01"/>', strokeWidth: 3),
  sort('<path d="M8 5v14M5 16l3 3 3-3M16 19V5M13 8l3-3 3 3"/>'),
  refresh('<path d="M20 11a8 8 0 1 0-2 6M20 5v6h-6"/>'),
  shuffle(
    '<path d="M3 7h3c5 0 7 10 12 10h3M3 17h3c2 0 3.3-1.5 4.5-3.4M13.5 10.4C14.7 8.5 16 7 18 7h3M18 4l3 3-3 3M18 14l3 3-3 3"/>',
  ),
  repeat(
    '<path d="M17 3l3 3-3 3M20 6H8a4 4 0 0 0-4 4v1M7 21l-3-3 3-3M4 18h12a4 4 0 0 0 4-4v-1"/>',
  ),
  repeatOne(
    '<path d="M17 3l3 3-3 3M20 6H8a4 4 0 0 0-4 4v1M7 21l-3-3 3-3M4 18h12a4 4 0 0 0 4-4v-1M11 10.500l1.500-1v5"/>',
  ),
  previous(
    '<path d="M18 7v10l-8-5zM5.5 7v10"/>',
    filled: true,
    strokeWidth: 1.8,
  ),
  next('<path d="M6 7v10l8-5zM18.5 7v10"/>', filled: true, strokeWidth: 1.8),
  play('<path d="M9 6.6v10.8L17.8 12z"/>', filled: true, strokeWidth: 2.6),
  pause(
    '<path d="M7.6 6h1v12h-1zM15.4 6h1v12h-1z"/>',
    filled: true,
    strokeWidth: 3,
  ),
  lyrics('<path d="M4 5h16v11H10l-5 4v-4H4zM8 9h8M8 12h5"/>'),
  queue('<path d="M4 6h16M4 12h10M4 18h10M18 12v7l4-3.5z"/>'),
  playOn(
    '<path d="M8 3h8a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM12 11.5a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM12 7h.01"/>',
  ),
  clock('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>'),
  disc(
    '<path d="M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0zM12 10a2 2 0 1 0 0 4 2 2 0 0 0 0-4z"/>',
  ),
  moon('<path d="M20 14.5A8.5 8.5 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5z"/>'),
  save(
    '<path d="M5 4h11l3 3v12a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V5a1 1 0 0 1 '
    '1-1z"/><path d="M8 4v5h7V4M8 20v-6h8v6"/>',
  ),
  volume(
    '<path d="M4 9.5v5h3.5L12 18.500V5.500L7.500 9.500zM15.500 9a4.200 4.200 0 0 1 0 6M18 6.500a8 8 0 0 1 0 11"/>',
  ),
  volumeOff(
    '<path d="M4 9.500v5h3.500L12 18.500V5.500L7.500 9.500zM16 9.500l5 5M21 9.500l-5 5"/>',
  ),
  expand('<path d="M14 4h6v6M10 20H4v-6M20 4l-6.5 6.5M4 20l6.5-6.5"/>'),
  minimize('<path d="M5 12h14"/>'),
  maximize('<path d="M5 5h14v14H5z"/>'),
  restore(
    '<rect x="5" y="8.5" width="10.5" height="10.5" rx="1"/>'
    '<path d="M8.5 8.5V5H19v10.5h-3.5"/>',
  ),
  grip(
    '<path d="M9 6h.01M15 6h.01M9 12h.01M15 12h.01M9 18h.01M15 18h.01"/>',
    strokeWidth: 3,
  ),
  trash('<path d="M5 7h14M9 7V4h6v3M7 7l1 13h8l1-13"/>'),
  info('<path d="M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0zM12 11v5M12 8h.01"/>'),
  lock('<path d="M6 11h12v9H6zM9 11V8a3 3 0 0 1 6 0v3"/>'),
  folder('<path d="M3 6h6l2 2h10v11H3z"/>'),
  mix(
    '<path d="M12 11a1 1 0 1 0 0 2 1 1 0 0 0 0-2zM8.5 8.5a5 5 0 0 0 0 7M15.5 8.5a5 5 0 0 1 0 7M5.5 5.5a9 9 0 0 0 0 13M18.5 5.5a9 9 0 0 1 0 13"/>',
  ),
  pin('<path d="M9 4h6l-1 6 3 3H7l3-3zM12 13v7"/>'),
  edit('<path d="M4 20l1-4L16 5l3 3L8 19z"/>'),
  external('<path d="M14 4h6v6M20 4l-9 9M18 14v6H4V6h6"/>'),
  lines('<path d="M4 6h16M4 12h16M4 18h16"/>'),
  monitor('<path d="M4 5h16v11H4zM9 20h6M12 16v4"/>'),
  chat(
    '<path d="M5 5h14a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1h-8l-5 4v-4H5a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z"/>',
  ),
  playback(
    '<path d="M5 6h14M5 11h10M5 16h7"/><circle cx="17.5" cy="16.5" r="2.5"/>',
  ),
  chain(
    '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  ),
  openOut(
    '<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>',
  ),
  playNext('<path d="M4 6h16M4 12h16M4 18h9M17 18h4M19 16v4"/>'),
  star(
    '<path d="M12 4l2.4 4.9 5.4.8-3.900 3.800.9 5.400L12 16.400l-4.800 2.500.9-5.400-3.900-3.800 5.400-.8z"/>',
  ),
  starFilled(
    '<path d="M12 4l2.4 4.9 5.4.8-3.900 3.800.9 5.400L12 16.400l-4.800 2.500.9-5.400-3.900-3.800 5.400-.8z"/>',
    filled: true,
  ),
  musicBrainz('<circle cx="12" cy="12" r="9"/><path d="M8 15V9l4 4 4-4v6"/>'),
  link(
    '<path d="M10 14l4-4M9 7l2-2a4 4 0 0 1 6 6l-2 2M15 17l-2 2a4 4 0 0 1-6-6l2-2"/>',
  ),
  filter('<path d="M4 5h16l-6 7v6l-4 2v-8z"/>'),
  useQuery('<path d="M17 17L7 7M15 7H7v8"/>'),
  image(
    '<rect x="4" y="5" width="16" height="14" rx="2"/><circle cx="9" cy="10" r="1.5"/><path d="M20 16l-5-5-8 8"/>',
  ),
  warning('<path d="M12 4l9 16H3zM12 10v4M12 17h.01"/>');

  const DeskIcons(this.body, {this.filled = false, this.strokeWidth = 1.9});

  final String body;
  final bool filled;
  final double strokeWidth;

  /// The full SVG, drawn in black; [DeskIcon] tints it.
  String get svg {
    final paint = filled ? 'fill="#000"' : 'fill="none"';
    final stroke =
        'stroke="#000" stroke-width="$strokeWidth" '
        'stroke-linecap="round" stroke-linejoin="round"';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        '$paint $stroke>$body</svg>';
  }
}

/// Draws a [DeskIcons] icon in the ambient [IconTheme] colour and size.
class DeskIcon extends StatelessWidget {
  const DeskIcon(this.icon, {this.size, this.color, super.key});

  final DeskIcons icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = this.size ?? theme.size ?? 18;
    final color = this.color ?? theme.color ?? AppPalette.from(context).text;
    return ExcludeSemantics(
      child: SvgPicture.string(
        icon.svg,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}
