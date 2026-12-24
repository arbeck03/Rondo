import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A square cover. Without an [image], or when it fails (an album without a
/// cover anywhere), it shows [fallback] on the raised fill: a disc on square
/// covers, like the phone's.
class DeskCover extends StatelessWidget {
  const DeskCover({
    required this.size,
    this.image,
    this.radius = DeskRadius.cover,
    this.circle = false,
    this.fallback,
    super.key,
  });

  /// Null fills the width it is given.
  final double? size;
  final ImageProvider? image;
  final double radius;
  final bool circle;
  final DeskIcons? fallback;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final shape = circle
        ? const CircleBorder()
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    final placeholder = ColoredBox(
      color: palette.raised,
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: DeskIcon(
            fallback ?? (circle ? DeskIcons.user : DeskIcons.disc),
            size: constraints.maxWidth * 0.4,
            color: palette.muted,
          ),
        ),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: shape),
          child: image == null
              ? placeholder
              : Image(
                  image: image!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  // The tile's ground under the picture while it loads, so a
                  // grid never looks empty. Under, not instead: on a new
                  // picture the old one keeps showing (gapless) until then.
                  frameBuilder: (_, child, frame, synchronous) =>
                      synchronous || frame != null
                      ? child
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(color: palette.raised),
                            child,
                          ],
                        ),
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}

/// Up to four covers in one square, for a playlist or a mix without a cover
/// of its own.
class DeskMosaic extends StatelessWidget {
  const DeskMosaic({
    required this.images,
    this.radius = DeskRadius.cover,
    super.key,
  });

  final List<ImageProvider> images;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (images.length < 4) {
      return DeskCover(size: null, radius: radius, image: images.firstOrNull);
    }
    Widget tile(int index) =>
        Expanded(child: DeskCover(size: null, radius: 0, image: images[index]));
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(
        aspectRatio: 1,
        child: Column(
          children: [
            Expanded(child: Row(children: [tile(0), tile(1)])),
            Expanded(child: Row(children: [tile(2), tile(3)])),
          ],
        ),
      ),
    );
  }
}

/// A white icon on a flat ground: Liked songs, On Repeat.
class DeskIconCover extends StatelessWidget {
  const DeskIconCover({
    required this.icon,
    required this.ground,
    this.size,
    this.radius = DeskRadius.cover,
    super.key,
  });

  final DeskIcons icon;
  final Color ground;
  final double? size;
  final double radius;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ground,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: DeskIcon(
              icon,
              size: constraints.maxWidth * 0.37,
              color: DeskInk.on(ground),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A cover with a title and up to two lines under it: albums, artists,
/// playlists. With [onPlay] a play button shows on the cover under the
/// pointer or the keyboard's focus.
class DeskMediaCard extends StatefulWidget {
  const DeskMediaCard({
    required this.title,
    required this.onPressed,
    this.subtitle,
    this.detail,
    this.image,
    this.cover,
    this.circle = false,
    this.playing = false,
    this.onPlay,
    this.playLabel,
    this.onSecondaryTap,
    this.mark,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Sits over the bottom left of the cover, such as "Not in library".
  final Widget? mark;

  /// A third line, such as a release date.
  final String? detail;
  final ImageProvider? image;

  /// In place of [image]: a mosaic or an icon.
  final Widget? cover;
  final bool circle;

  /// The song that plays is from here: the title takes the accent.
  final bool playing;
  final VoidCallback onPressed;
  final VoidCallback? onPlay;

  /// The play button's name, such as "Play Low Tide Signals".
  final String? playLabel;
  final void Function(Offset position)? onSecondaryTap;

  @override
  State<DeskMediaCard> createState() => _DeskMediaCardState();
}

class _DeskMediaCardState extends State<DeskMediaCard> {
  var _hovered = false;
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    Widget line(String text, TextStyle style, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(color: color),
    );
    final card = DeskPressable(
      onPressed: widget.onPressed,
      onSecondaryTap: widget.onSecondaryTap,
      radius: DeskRadius.cover,
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              widget.cover ??
                  DeskCover(
                    size: null,
                    image: widget.image,
                    circle: widget.circle,
                  ),
              if (widget.mark != null)
                Positioned(left: 8, bottom: 8, child: widget.mark!),
            ],
          ),
          const SizedBox(height: 10),
          line(
            widget.title,
            DeskText.bodyStrong,
            widget.playing ? palette.accent : palette.text,
          ),
          const SizedBox(height: 1),
          if (widget.subtitle != null)
            line(widget.subtitle!, DeskText.caption, palette.muted),
          if (widget.detail != null)
            line(widget.detail!, DeskText.caption, palette.muted),
        ],
      ),
    );
    if (widget.onPlay == null) return card;
    // The button is a control of its own, above the card and not inside it.
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (value) => setState(() => _focused = value),
        child: Stack(
          children: [
            card,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AspectRatio(
                aspectRatio: 1,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: AnimatedOpacity(
                      duration: DeskMotion.quick,
                      opacity: _hovered || _focused ? 1 : 0,
                      alwaysIncludeSemantics: true,
                      child: DeskIconButton(
                        icon: DeskIcons.play,
                        label: widget.playLabel ?? widget.title,
                        size: 44,
                        iconSize: 24,
                        background: palette.background,
                        onPressed: widget.onPlay,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row with a cover and two lines: the lists beside a page's main part.
class DeskMediaRow extends StatelessWidget {
  const DeskMediaRow({
    required this.title,
    this.onPressed,
    this.subtitle,
    this.detail,
    this.image,
    this.cover,
    this.size = 44,
    this.circle = false,
    this.playing = false,
    this.trailing,
    this.onSecondaryTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? detail;
  final ImageProvider? image;
  final Widget? cover;
  final double size;
  final bool circle;
  final bool playing;

  /// Room at the end for a control that sits above the row.
  final Widget? trailing;
  final VoidCallback? onPressed;
  final void Function(Offset position)? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Stack(
      children: [
        DeskPressable(
          onPressed: onPressed,
          onSecondaryTap: onSecondaryTap,
          builder: (context, hovered) => Container(
            constraints: BoxConstraints(minHeight: size + 12),
            padding: EdgeInsets.fromLTRB(10, 6, trailing == null ? 10 : 52, 6),
            decoration: BoxDecoration(
              color: hovered ? palette.surface : null,
              borderRadius: BorderRadius.circular(DeskRadius.button),
            ),
            child: Row(
              spacing: 14,
              children: [
                SizedBox.square(
                  dimension: size,
                  child:
                      cover ??
                      DeskCover(
                        size: size,
                        radius: size >= 80 ? 12 : 8,
                        image: image,
                        circle: circle,
                      ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 1,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.body.copyWith(
                          color: playing ? palette.accent : palette.text,
                        ),
                      ),
                      for (final text in [subtitle, detail])
                        if (text != null && text.isNotEmpty)
                          Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DeskText.caption.copyWith(
                              color: palette.muted,
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (trailing != null)
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: Center(child: trailing),
          ),
      ],
    );
  }
}

/// How far something got, as an open ring with a dot: the album's place in
/// Where you left off, a download, an album on its way.
class DeskProgressRing extends StatelessWidget {
  const DeskProgressRing({
    required this.value,
    this.size = 42,
    this.play = false,
    this.color,
    super.key,
  });

  /// From 0 to 1.
  final double value;
  final double size;

  /// Draws a play sign inside.
  final bool play;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _RingPainter(
        value: value.clamp(0.0, 1.0),
        play: play,
        color: color ?? palette.text,
        track: palette.divider,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.play,
    required this.color,
    required this.track,
  });

  final double value;
  final bool play;
  final Color color;
  final Color track;

  /// The boards' ring, drawn on a 68 px square: it starts at -12 degrees and
  /// leaves room for the dot at its end.
  static const _start = -12 * math.pi / 180;
  static const _sweep = 116.4 / 164.6 * 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 68);
    final rect = Rect.fromCircle(center: const Offset(34, 34), radius: 26.2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color;
    canvas.drawArc(rect, _start, _sweep, false, line..color = track);
    if (value > 0) {
      canvas.drawArc(rect, _start, _sweep * value, false, line..color = color);
    }
    canvas.drawCircle(const Offset(54.2, 17.3), 6.3, fill);
    if (!play) return;
    final triangle = Path()
      ..moveTo(30, 27)
      ..lineTo(30, 41)
      ..lineTo(41, 34)
      ..close();
    canvas
      ..drawPath(triangle, fill)
      ..drawPath(
        triangle,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// A section title with an optional action on the right ("See all").
class DeskSectionHeader extends StatelessWidget {
  const DeskSectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.sectionTitle.copyWith(color: palette.text),
              ),
            ),
          ),
          if (actionLabel != null)
            DeskPressable(
              onPressed: onAction,
              radius: 6,
              builder: (context, hovered) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  actionLabel!,
                  style: DeskText.chip.copyWith(
                    color: hovered ? palette.text : palette.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The title row of a page with its toolbar.
class DeskPageHeader extends StatelessWidget {
  const DeskPageHeader({
    required this.title,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.pageTitle.copyWith(color: palette.text),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: DeskText.menu.copyWith(color: palette.muted),
                ),
            ],
          ),
        ),
        Wrap(spacing: 8, children: actions),
      ],
    );
  }
}

/// Icon, title, one sentence and an optional action.
class DeskEmptyState extends StatelessWidget {
  const DeskEmptyState({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final DeskIcons icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DeskIcon(icon, size: 32, color: palette.muted),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: DeskText.emptyTitle.copyWith(color: palette.text),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: DeskText.body.copyWith(
                  color: palette.muted,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 18),
              PillButton(label: actionLabel!, onPressed: onAction, height: 40),
            ],
          ],
        ),
      ),
    );
  }
}

/// A card of rows under a label.
class DeskSettingsGroup extends StatelessWidget {
  const DeskSettingsGroup({
    required this.children,
    this.label,
    this.action,
    this.note,
    super.key,
  });

  final String? label;
  final List<Widget> children;

  /// A small button at the end of the label row, such as "Customise".
  final Widget? action;

  /// A line under the card.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      label!,
                      style: DeskText.overline.copyWith(color: palette.muted),
                    ),
                  ),
                ),
                ?action,
              ],
            ),
          ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.card),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) Container(height: 1, color: palette.raised),
                child,
              ],
            ],
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              note!,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
      ],
    );
  }
}

class DeskSettingsRow extends StatelessWidget {
  const DeskSettingsRow({
    required this.title,
    this.subtitle,
    this.trailing,
    this.subtitleColor,
    this.leading,
    super.key,
  });

  /// A small icon before the title, such as a server's logo.
  final Widget? leading;

  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// For a subtitle that is an error.
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    ?leading,
                    Flexible(
                      child: Text(
                        title,
                        style: DeskText.body.copyWith(color: palette.text),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: DeskText.caption.copyWith(
                        height: 1.45,
                        color: subtitleColor ?? palette.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// How far something is: a thin white line on a dark one.
class DeskProgressBar extends StatelessWidget {
  const DeskProgressBar({required this.value, super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.dim),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: ColoredBox(color: palette.text),
            ),
          ],
        ),
      ),
    );
  }
}
