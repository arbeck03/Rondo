import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';

/// The colour a detail page's header takes from its artwork, as the phone
/// tints its headers: null when the setting is off or the art has no colour
/// to give.
Color? artworkTint(BuildContext context, WidgetRef ref, Uri? art) {
  if (art == null) return null;
  if (!ref.watch(settingProvider(AppSetting.albumArtTint))) return null;
  final color = ref.watch(artworkEdgeColorProvider(art)).valueOrNull;
  if (color == null) return null;
  // The phone's cover tint, from the palette: half the artwork's colour on
  // a dark scheme, a third of it on the surface of a light one.
  final palette = AppPalette.from(context);
  return Theme.of(context).brightness == Brightness.light
      ? Color.lerp(palette.surface, color, 0.35)!
      : Color.lerp(palette.background, color, 0.5)!;
}

/// Text colours over a tinted header: the palette's text, and a softer one
/// for labels and details.
extension HeroInk on AppPalette {
  Color get heroSoft => text.withValues(alpha: 0.78);
  Color get heroButton => text.withValues(alpha: 0.12);
}

/// The 52 px round play button of the detail headers.
class HeroPlayButton extends StatelessWidget {
  const HeroPlayButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskIconButton(
      icon: DeskIcons.play,
      label: label,
      size: 52,
      iconSize: 22,
      background: palette.accent,
      color: palette.onAccent,
      onPressed: busy ? null : onPressed,
    );
  }
}

/// A 40 px round button on a header.
class HeroIconButton extends StatelessWidget {
  const HeroIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.toggled,
    this.color,
    this.onHero = true,
    super.key,
  });

  final DeskIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final bool? toggled;
  final Color? color;

  /// Over a tinted header the button is see-through; under it, chip grey.
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskIconButton(
      icon: icon,
      label: label,
      size: 40,
      iconSize: 18,
      toggled: toggled,
      color: color ?? palette.text,
      background: onHero ? palette.heroButton : palette.divider,
      onPressed: onPressed,
    );
  }
}

/// The 40 px pills of the headers: Shuffle, Start mix, Resume.
class HeroPill extends StatelessWidget {
  const HeroPill({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.see = false,
    super.key,
  });

  final String label;
  final DeskIcons icon;
  final VoidCallback? onPressed;

  /// The see-through kind, as Resume on the album header.
  final bool see;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final enabled = onPressed != null;
    return DeskPressable(
      onPressed: onPressed,
      radius: 20,
      builder: (context, hovered) => Container(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: see ? 14 : 18),
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            hovered ? hoverFill(palette) : Colors.transparent,
            see ? palette.heroButton : palette.divider,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              DeskIcon(icon, size: see ? 14 : 17, color: palette.text),
              Text(
                label,
                style: (see ? DeskText.chip : DeskText.button).copyWith(
                  color: palette.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small label of a format: FLAC, MP3.
class FormatBadge extends StatelessWidget {
  const FormatBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: palette.divider,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: DeskText.badge.copyWith(color: palette.text),
        ),
      ),
    );
  }
}

/// The format all [songs] share, or null when they differ or don't say.
String? sharedFormat(List<LibraryItem> songs) {
  String? format;
  for (final song in songs) {
    final codec =
        (song.audioSources.firstOrNull?.codec ??
                song.audioSources.firstOrNull?.container)
            ?.toUpperCase();
    if (codec == null || codec.isEmpty) return null;
    if (format != null && format != codec) return null;
    format = codec;
  }
  return format;
}

/// A titled card of the right-hand column: About, More from, Newest release.
class DetailCard extends StatelessWidget {
  const DetailCard({
    required this.child,
    this.title,
    this.padding = 20,
    super.key,
  });

  final String? title;
  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title case final title?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: DeskText.sectionTitle.copyWith(
                    fontSize: 17,
                    color: palette.text,
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// A description that opens with Read more once it runs past four lines.
class AboutText extends StatefulWidget {
  const AboutText(this.text, {super.key});

  final String text;

  @override
  State<AboutText> createState() => _AboutTextState();
}

class _AboutTextState extends State<AboutText> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final style = DeskText.menu.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.5,
      color: palette.muted,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: 4,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              maxLines: _open ? null : 4,
              overflow: _open ? null : TextOverflow.ellipsis,
              style: style,
            ),
            if (overflows || _open)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: DeskTextButton(
                  label: _open ? s.readLess : s.readMore,
                  accent: true,
                  onPressed: () => setState(() => _open = !_open),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A plain text button: See more, Read more.
class DeskTextButton extends StatelessWidget {
  const DeskTextButton({
    required this.label,
    required this.onPressed,
    this.accent = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      radius: 6,
      builder: (context, hovered) => Text(
        label,
        style: DeskText.chip.copyWith(
          color: accent
              ? palette.accent
              : hovered
              ? palette.text
              : palette.muted,
          decoration: hovered && accent ? TextDecoration.underline : null,
          decorationColor: palette.accent,
        ),
      ),
    );
  }
}

/// A section title of the detail pages, 20/800, with an optional action.
class DetailSectionTitle extends StatelessWidget {
  const DetailSectionTitle(this.title, {this.action, super.key});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: SizedBox(
        height: 32,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: DeskText.sectionTitle.copyWith(
                    fontSize: 20,
                    color: palette.text,
                  ),
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// Album covers in a row that fits the width; [all] lays every one out.
class CoverRow extends StatelessWidget {
  const CoverRow({
    required this.count,
    required this.builder,
    this.extent = 168,
    this.gap = 24,
    this.all = false,
    super.key,
  });

  final int count;
  final Widget Function(BuildContext context, int index) builder;
  final double extent;
  final double gap;
  final bool all;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fits = ((constraints.maxWidth + gap) / (extent + gap)).floor();
      final shown = all ? count : count.clamp(0, fits < 1 ? 1 : fits);
      return Wrap(
        spacing: gap,
        runSpacing: 22,
        children: [
          for (var index = 0; index < shown; index++)
            SizedBox(width: extent, child: builder(context, index)),
        ],
      );
    },
  );
}

/// Whether a row of covers runs past the width it has.
bool coversOverflow(double width, int count, {double extent = 168}) =>
    count > ((width + 24) / (extent + 24)).floor();
