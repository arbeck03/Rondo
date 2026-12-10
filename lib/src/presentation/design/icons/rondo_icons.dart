import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

part 'rondo_icon_data.g.dart';

/// The icons of the Rondo design: 24×24, 1.8 px round strokes, a few filled.
enum RondoIcons {
  album,
  back,
  bars,
  bell,
  bug,
  cast,
  chat,
  check,
  checkCircle,
  chevronDown,
  chevronRight,
  clock,
  close,
  cloud,
  device,
  disc,
  download,
  dragHandle,
  edit,
  external,
  fillIn,
  gift,
  grid,
  heart,
  heartFilled,
  help,
  home,
  homeOutline,
  infinity,
  info,
  laptop,
  link,
  list,
  lock,
  logOut,
  lyrics,
  mail,
  minus,
  mix,
  moon,
  more,
  next,
  pause,
  phone,
  pin,
  play,
  playOutline,
  playlist,
  plus,
  previous,
  puzzle,
  queue,
  refresh,
  repeat,
  repeatOne,
  search,
  server,
  share,
  shuffle,
  sliders,
  sort,
  speaker,
  star,
  tag,
  trash,
  tv,
  user,
  volume,
  warning,
  wifi;

  bool get filled => _iconSvg[this]!.$1;

  /// The full SVG, drawn in black; [RondoIcon] tints it.
  String get svg {
    final (filled, body) = _iconSvg[this]!;
    final paint = filled
        ? 'fill="#000"'
        : 'fill="none" stroke="#000" stroke-width="1.8" '
              'stroke-linecap="round" stroke-linejoin="round"';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        '$paint>$body</svg>';
  }
}

/// Draws a [RondoIcons] icon in the ambient [IconTheme] colour and size,
/// like [Icon] does.
class RondoIcon extends StatelessWidget {
  const RondoIcon(
    this.icon, {
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final RondoIcons icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = this.size ?? theme.size ?? 24;
    final color = this.color ?? theme.color ?? const Color(0xFFFFFFFF);
    final opacity = theme.opacity ?? 1;
    final picture = SvgPicture.string(
      icon.svg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(
        color.withValues(alpha: color.a * opacity),
        BlendMode.srcIn,
      ),
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: ExcludeSemantics(child: picture),
    );
  }
}
