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
            fallback ?? (circle ? DeskIcons.browse : DeskIcons.disc),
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

/// A cover with a title and up to two lines under it: albums, artists,
/// playlists.
class DeskMediaCard extends StatelessWidget {
  const DeskMediaCard({
    required this.title,
    required this.onPressed,
    this.subtitle,
    this.detail,
    this.image,
    this.circle = false,
    this.onSecondaryTap,
    this.mark,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Sits over the bottom left of the cover, such as "Not in library".
  final Widget? mark;

  /// A third line in the accent colour, such as a release date.
  final String? detail;
  final ImageProvider? image;
  final bool circle;
  final VoidCallback onPressed;
  final void Function(Offset position)? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    Widget line(String text, TextStyle style, Color color) => Text(
      text,
      textAlign: circle ? TextAlign.center : TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(color: color),
    );
    return DeskPressable(
      onPressed: onPressed,
      onSecondaryTap: onSecondaryTap,
      radius: DeskRadius.cover,
      builder: (context, hovered) => Column(
        // Round covers are artists, whose names sit centred under them.
        crossAxisAlignment: circle
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: hovered ? 0.85 : 1,
            child: mark == null
                ? DeskCover(size: null, image: image, circle: circle)
                : Stack(
                    children: [
                      DeskCover(size: null, image: image, circle: circle),
                      Positioned(left: 8, bottom: 8, child: mark!),
                    ],
                  ),
          ),
          const SizedBox(height: 10),
          line(title, DeskText.bodyStrong, palette.text),
          if (subtitle != null)
            line(subtitle!, DeskText.caption, palette.muted),
          if (detail != null) line(detail!, DeskText.caption, palette.accent),
        ],
      ),
    );
  }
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
    return Row(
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
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DeskIcon(icon, size: 40, color: palette.muted),
            const SizedBox(height: 14),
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
                style: DeskText.menu.copyWith(
                  color: palette.muted,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 14),
              PillButton(label: actionLabel!, onPressed: onAction, height: 34),
            ],
          ],
        ),
      ),
    );
  }
}

/// A card of rows under an upper-case label.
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
                      label!.toUpperCase(),
                      style: DeskText.overline.copyWith(
                        color: palette.muted,
                        fontSize: 12,
                      ),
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
            border: Border.all(color: palette.raised),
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
              style: DeskText.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: palette.muted,
              ),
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
      constraints: const BoxConstraints(minHeight: 56),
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
                        style: DeskText.body.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: palette.text,
                        ),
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
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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
