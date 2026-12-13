import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// "44 min", "2 h 51 min".
String lengthLabel(S s, Duration length) {
  final minutes = length.inMinutes % 60;
  if (length.inHours == 0) return s.minutesLength(length.inMinutes);
  return s.hoursLength(length.inHours, minutes);
}

/// The header of an album, playlist or genre: a tinted card with the cover,
/// the kind, the title, a line of details and the actions.
class DetailHero extends StatelessWidget {
  const DetailHero({
    required this.kind,
    required this.title,
    required this.cover,
    required this.meta,
    required this.actions,
    this.tint,
    super.key,
  });

  final String kind;
  final String title;
  final Widget cover;
  final List<Widget> meta;
  final List<Widget> actions;

  /// The artwork's colour; the surface when there is none.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: tint ?? palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.dialog),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 28,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DeskRadius.cover),
              boxShadow: DeskShadow.cover,
            ),
            child: cover,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroKind(kind),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.pageTitle.copyWith(
                      fontSize: 48,
                      letterSpacing: -1.44,
                      height: 1.05,
                      color: palette.text,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: meta,
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actions,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "ALBUM", "ARTIST" above a header's title.
class HeroKind extends StatelessWidget {
  const HeroKind(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Text(
      label.toUpperCase(),
      style: DeskText.columnHeader.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 0.96,
        color: palette.heroSoft,
      ),
    );
  }
}

/// Details in a header's line: "· 2024 · Indie · 11 songs".
class HeroMetaText extends StatelessWidget {
  const HeroMetaText(this.text, {this.strong = false, super.key});

  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Text(
      text,
      style: DeskText.menu.copyWith(
        fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
        color: strong ? palette.text : palette.heroSoft,
      ),
    );
  }
}

/// A name in a header's line that opens its page: the album's artist.
class HeroLink extends StatelessWidget {
  const HeroLink({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      radius: 4,
      builder: (context, hovered) => Text(
        label,
        style: DeskText.menu.copyWith(
          fontWeight: FontWeight.w800,
          color: palette.text,
          decoration: hovered ? TextDecoration.underline : null,
          decorationColor: palette.text,
        ),
      ),
    );
  }
}
