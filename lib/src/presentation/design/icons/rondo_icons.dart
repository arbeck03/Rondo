import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

part 'rondo_icon_data.g.dart';

/// The icons of the Rondo design: 24×24, round strokes, a few solid.
enum RondoIcons {
  album,
  back,
  bag,
  bars,
  bell,
  bookmark,
  branch,
  bug,
  cast,
  chart,
  chat,
  check,
  checkCircle,
  chevronDown,
  chevronRight,
  chevronUp,
  clock,
  close,
  cloud,
  cloudOff,
  device,
  disc,
  download,
  dragHandle,
  edit,
  external,
  eye,
  file,
  fillIn,
  gift,
  grid,
  group,
  heart,
  heartFilled,
  help,
  home,
  homeOutline,
  image,
  infinity,
  info,
  journal,
  laptop,
  library,
  lines,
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
  playlist,
  playOutline,
  plug,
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
  starFilled,
  tag,
  trash,
  tv,
  user,
  volume,
  warning,
  wifi;

  /// Drawn as a solid shape: the player's controls and a loved heart.
  bool get filled => _iconSvg[this]!.$1;

  /// The stroke of the design at this icon's usual size. Play and pause are
  /// solid shapes whose corners are rounded by a thick stroke.
  double get defaultStroke => switch (this) {
    play || pause || more => 3,
    _ => 1.8,
  };

  /// The full SVG, drawn in black; [RondoIcon] tints it.
  String svg({double? stroke}) {
    final (filled, body) = _iconSvg[this]!;
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        'fill="${filled ? '#000' : 'none'}" stroke="#000" '
        'stroke-width="${stroke ?? defaultStroke}" '
        'stroke-linecap="round" stroke-linejoin="round">$body</svg>';
  }
}

/// Draws a [RondoIcons] icon in the ambient [IconTheme] colour and size,
/// like [Icon] does.
class RondoIcon extends StatelessWidget {
  const RondoIcon(
    this.icon, {
    this.size,
    this.color,
    this.stroke,
    this.semanticLabel,
    super.key,
  });

  final RondoIcons icon;
  final double? size;
  final Color? color;

  /// Stroke width on the 24 px grid; [RondoIcons.defaultStroke] when null.
  final double? stroke;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = this.size ?? theme.size ?? 24;
    final color = this.color ?? theme.color ?? const Color(0xFFFFFFFF);
    final opacity = theme.opacity ?? 1;
    final picture = SvgPicture.string(
      icon.svg(stroke: stroke),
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
