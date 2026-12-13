// The strings are SVG markup: their parts join without a space.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The icons of the desktop boards: 24×24, 1.8 px round strokes, a few filled.
/// Paths are copied from `design/desktop`.
enum DeskIcons {
  back('<path d="M15 6l-6 6 6 6"/>'),
  forward('<path d="M9 6l6 6-6 6"/>'),
  chevronDown('<path d="M6 9l6 6 6-6"/>'),
  arrowUp('<path d="M12 19V5M6 11l6-6 6 6"/>'),
  arrowDown('<path d="M12 5v14M6 13l6 6 6-6"/>'),
  chevronRight('<path d="M9 6l6 6-6 6"/>'),
  unfold('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),
  server(
    '<rect x="4" y="4" width="16" height="7" rx="2"/>'
    '<rect x="4" y="13" width="16" height="7" rx="2"/>'
    '<path d="M8 7.5h.01M8 16.5h.01"/>',
  ),
  search('<circle cx="11" cy="11" r="7"/><path d="M16.5 16.5L21 21"/>'),
  home('<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-5v-6h-4v6H5a1 1 0 0 1-1-1z"/>'),
  browse(
    '<rect x="4" y="4" width="7" height="7" rx="1.5"/>'
    '<rect x="13" y="4" width="7" height="7" rx="1.5"/>'
    '<rect x="4" y="13" width="7" height="7" rx="1.5"/>'
    '<rect x="13" y="13" width="7" height="7" rx="1.5"/>',
  ),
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
  settings(
    '<path d="M4 7h9M17 7h3M4 17h3M11 17h9"/><circle cx="15" cy="7" r="2.2"/><circle cx="9" cy="17" r="2.2"/>',
  ),
  plus('<path d="M12 5v14M5 12h14"/>'),
  close('<path d="M6 6l12 12M18 6L6 18"/>'),
  check('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
  checkCircle(
    '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.8 2.8L16 9.8"/>',
  ),
  more('<path d="M5 12h.01M12 12h.01M19 12h.01"/>', strokeWidth: 3),
  sort('<path d="M7 4v16M4 17l3 3 3-3M14 6h6M14 11h4M14 16h2"/>'),
  refresh('<path d="M20 11a8 8 0 1 0-2.3 5.7M20 5v6h-6"/>'),
  shuffle(
    '<path d="M4 7h3c5 0 5 10 10 10h3M4 17h3c1.6 0 2.7-1 3.6-2.4M13.4 '
    '9.4C14.3 8 15.4 7 17 7h3M18 4l3 3-3 3M18 14l3 3-3 3"/>',
  ),
  repeat(
    '<path d="M5 11V9a3 3 0 0 1 3-3h11M16 3l3 3-3 3M19 13v2a3 3 0 0 1-3 '
    '3H5M8 21l-3-3 3-3"/>',
  ),
  repeatOne(
    '<path d="M5 11V9a3 3 0 0 1 3-3h11M16 3l3 3-3 3M19 13v2a3 3 0 0 1-3 '
    '3H5M8 21l-3-3 3-3M11 10.5l1.500-1v5"/>',
  ),
  previous(
    '<path d="M19 6.5v11a.8.8 0 0 1-1.25.66L10 13v4.5a1 1 0 0 1-2 '
    '0v-11a1 1 0 0 1 2 0V11l7.75-5.16A.8.8 0 0 1 19 6.5z"/>',
    filled: true,
  ),
  next(
    '<path d="M5 6.5v11a.8.8 0 0 0 1.25.66L14 13v4.5a1 1 0 0 0 2 0v-11a1 '
    '1 0 0 0-2 0V11L6.25 5.84A.8.8 0 0 0 5 6.5z"/>',
    filled: true,
  ),
  play(
    '<path d="M8 5.5v13a1 1 0 0 0 1.5.86l10.5-6.5a1 1 0 0 0 0-1.72L9.5 '
    '4.64A1 1 0 0 0 8 5.5z"/>',
    filled: true,
  ),
  pause(
    '<rect x="6" y="5" width="4" height="14" rx="1.2"/>'
    '<rect x="14" y="5" width="4" height="14" rx="1.2"/>',
    filled: true,
  ),
  lyrics(
    '<path d="M5 6h14M5 11h10M5 16h7"/><circle cx="17.5" cy="16.5" r="2.5"/>',
  ),
  queue('<path d="M4 6h12M4 11h12M4 16h7M15 15v5l5-2.5z"/>'),
  playOn(
    '<rect x="6" y="3" width="12" height="18" rx="2"/>'
    '<circle cx="12" cy="14.5" r="3"/><path d="M12 7h.01"/>',
  ),
  clock('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>'),
  disc('<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="2.5"/>'),
  moon('<path d="M19 14.5A7.5 7.5 0 0 1 9.5 5a7.5 7.5 0 1 0 9.5 9.5z"/>'),
  save(
    '<path d="M5 4h11l3 3v12a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V5a1 1 0 0 1 '
    '1-1z"/><path d="M8 4v5h7V4M8 20v-6h8v6"/>',
  ),
  volume(
    '<path d="M4 9.500h3.500L12 6v12l-4.500-3.500H4z"/>'
    '<path d="M15.500 9a4 4 0 0 1 0 6M18 6.500a7.500 7.500 0 0 1 0 11"/>',
  ),
  volumeOff(
    '<path d="M4 9.500h3.500L12 6v12l-4.500-3.500H4z"/>'
    '<path d="M16 9.500l5 5M21 9.500l-5 5"/>',
  ),
  expand('<path d="M14 4h6v6M10 20H4v-6M20 4l-6.5 6.5M4 20l6.5-6.5"/>'),
  minimize('<path d="M5 12h14"/>'),
  maximize('<rect x="5.5" y="5.5" width="13" height="13" rx="1"/>'),
  restore(
    '<rect x="5" y="8.5" width="10.5" height="10.5" rx="1"/>'
    '<path d="M8.5 8.5V5H19v10.5h-3.5"/>',
  ),
  grip(
    '<path d="M9 6h.01M15 6h.01M9 12h.01M15 12h.01M9 18h.01M15 18h.01"/>',
    strokeWidth: 3,
  ),
  trash('<path d="M5 7h14M10 4h4M7 7l1 13h8l1-13M10 11v5M14 11v5"/>'),
  info('<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>'),
  lock(
    '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
  ),
  folder(
    '<path d="M4 6a1 1 0 0 1 1-1h4l2 2h8a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1z"/>',
  ),
  mix(
    '<path d="M12 12h.01M8.5 15.5a5 5 0 0 1 0-7M15.5 8.5a5 5 0 0 1 0 7M5.6 18.4a9 9 0 0 1 0-12.8M18.4 5.6a9 9 0 0 1 0 12.8"/>',
  ),
  pin('<path d="M9 4h6l-1 6 3 3v2H7v-2l3-3zM12 15v6"/>'),
  edit('<path d="M5 19h4L19 9l-4-4L5 15zM13 7l4 4"/>'),
  external('<path d="M14 4h6v6M20 4l-9 9M18 14v6H4V6h6"/>'),
  lines('<path d="M4 6h16M4 12h16M4 18h16"/>'),
  monitor(
    '<rect x="3" y="4" width="18" height="12" rx="2"/><path d="M9 20h6M12 16v4"/>',
  ),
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
  playNext('<path d="M4 6h12M4 11h12M4 16h7M15 15v5l5-2.5z"/>'),
  star(
    '<path d="M12 4l2.5 5.2 5.5.7-4 3.9 1 5.6-5-2.7-5 2.7 1-5.6-4-3.9 5.5-.7z"/>',
  ),
  starFilled(
    '<path d="M12 4l2.5 5.2 5.5.7-4 3.9 1 5.6-5-2.7-5 2.7 1-5.6-4-3.9 5.5-.7z"/>',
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

  const DeskIcons(this.body, {this.filled = false, this.strokeWidth = 1.8});

  final String body;
  final bool filled;
  final double strokeWidth;

  /// The full SVG, drawn in black; [DeskIcon] tints it.
  String get svg {
    final paint = filled
        ? 'fill="#000"'
        : 'fill="none" stroke="#000" stroke-width="$strokeWidth" '
              'stroke-linecap="round" stroke-linejoin="round"';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        '$paint>$body</svg>';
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
