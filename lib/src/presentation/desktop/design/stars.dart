import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Five stars to rate with. The first star pressed again clears the rating,
/// as on the phone.
class DeskStars extends StatelessWidget {
  const DeskStars({
    required this.rating,
    required this.onChanged,
    this.size = 22,
    super.key,
  });

  final int rating;

  /// Null while it can't be changed, such as offline.
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return Semantics(
      label: s.ratingLabel(rating),
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 5; star++)
            DeskPressable(
              onPressed: onChanged == null
                  ? null
                  : () => onChanged!(star == 1 && rating == 1 ? 0 : star),
              label: s.rateStars(star),
              selected: star <= rating,
              radius: 6,
              builder: (context, hovered) => Padding(
                padding: const EdgeInsets.all(2),
                child: DeskIcon(
                  star <= rating ? DeskIcons.starFilled : DeskIcons.star,
                  size: size,
                  color: star <= rating || hovered
                      ? palette.text
                      : palette.muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
