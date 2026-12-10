import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A 36 px pill: raised when off, accent when [selected].
///
/// The visible pill is 36 px tall; the tap area is 44 px.
class RondoChip extends StatelessWidget {
  const RondoChip({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    this.leadingIcon,
    this.trailingIcon,
    this.onMenu,
    this.semanticLabel,
    this.animated = true,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final IconData? icon;

  /// A design icon before the label (Downloaded) or after it (a filter's
  /// remove cross, a menu chevron); part of the one tap target.
  final RondoIcons? leadingIcon;
  final RondoIcons? trailingIcon;

  /// Read instead of [label] when the icons change its meaning.
  final String? semanticLabel;

  /// False: no ripple and no colour fade; the pill just changes (search's
  /// chips, where the ripple showed as bands above and below the pill).
  final bool animated;

  /// Adds a chevron that opens a menu of its own (Artists: which artists).
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final fg = selected ? p.onAccent : p.text;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        splashFactory: animated ? null : NoSplash.splashFactory,
        overlayColor: animated
            ? null
            : const WidgetStatePropertyAll(Colors.transparent),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: animated
                  ? const Duration(milliseconds: 150)
                  : Duration.zero,
              constraints: const BoxConstraints(minHeight: 36),
              padding: EdgeInsets.symmetric(
                horizontal: icon == null && leadingIcon == null ? 11 : 14,
              ),
              decoration: ShapeDecoration(
                color: selected ? p.accent : p.raised,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: 6),
                  ],
                  if (leadingIcon case final leading?) ...[
                    RondoIcon(leading, size: 16, color: fg),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.chip.copyWith(color: fg),
                    ),
                  ),
                  if (trailingIcon case final trailing?) ...[
                    const SizedBox(width: 6),
                    RondoIcon(trailing, size: 14, color: fg),
                  ],
                  if (onMenu != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onMenu,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(Icons.expand_more, size: 16, color: fg),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of [RondoChip]s where exactly one is selected (Browse tabs, the
/// sort and start-page pickers). Scrolls sideways when it does not fit.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.spacing = 5,
    super.key,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;
  final double spacing;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: padding,
      itemCount: values.length,
      separatorBuilder: (_, _) => SizedBox(width: spacing),
      itemBuilder: (context, i) {
        final value = values[i];
        return RondoChip(
          label: labelOf(value),
          selected: value == selected,
          onTap: () => onSelected(value),
        );
      },
    ),
  );
}
