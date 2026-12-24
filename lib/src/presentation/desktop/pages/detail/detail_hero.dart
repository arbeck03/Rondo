import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// "44 min", "2 h 51 min".
String lengthLabel(S s, Duration length) {
  final minutes = length.inMinutes % 60;
  if (length.inHours == 0) return s.minutesLength(length.inMinutes);
  return s.hoursLength(length.inHours, minutes);
}

/// The header of an album, playlist or genre: the cover, the name, a line of
/// details and the actions, on the page itself.
class DetailHero extends StatelessWidget {
  const DetailHero({
    required this.title,
    required this.cover,
    required this.actions,
    this.above,
    this.meta = '',
    this.trailing,
    super.key,
  });

  final String title;

  /// Sized by the page: 232 for an album, 208 for a playlist.
  final Widget cover;

  /// Between the name and the details, such as the album's artists.
  final Widget? above;

  /// "2024, Indie, 11 songs, 47 min".
  final String meta;
  final List<Widget> actions;

  /// At the end of the actions' line: a playlist's search and order.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 32,
      children: [
        cover,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.hero.copyWith(
                    letterSpacing: -1.84,
                    height: 1.1,
                    color: palette.text,
                  ),
                ),
              ),
              if (above != null) ...[const SizedBox(height: 10), above!],
              if (meta.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  meta,
                  style: DeskText.body.copyWith(
                    fontWeight: FontWeight.w400,
                    color: palette.muted,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: actions,
                    ),
                    ?trailing,
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A name in a header that opens its page: the album's artist.
class HeroLink extends StatelessWidget {
  const HeroLink({
    required this.label,
    required this.onPressed,
    this.accent = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  /// While the page's music plays.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final ink = accent ? palette.accent : palette.text;
    return DeskPressable(
      onPressed: onPressed,
      radius: 4,
      builder: (context, hovered) => Text(
        label,
        style: DeskText.body.copyWith(
          fontSize: 18,
          color: ink,
          decoration: hovered ? TextDecoration.underline : null,
          decorationColor: ink,
        ),
      ),
    );
  }
}
