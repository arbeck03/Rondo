import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A 38 px pill: raised when off, the text colour when [selected].
///
/// The visible pill is 38 px tall; the tap area is 48 px.
class RondoChip extends StatelessWidget {
  const RondoChip({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.leadingIcon,
    this.trailingIcon,
    this.onMenu,
    this.semanticLabel,
    this.animated = true,
    this.expand = false,
    this.padding = 16,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;

  /// A design icon before the label (Downloaded) or after it (a filter's
  /// remove cross, a menu chevron); part of the one tap target.
  final RondoIcons? leadingIcon;
  final RondoIcons? trailingIcon;

  /// Read instead of [label] when the icons change its meaning.
  final String? semanticLabel;

  /// False: no ripple and no colour fade; the pill just changes (search's
  /// chips, where the ripple showed as bands above and below the pill).
  final bool animated;

  /// Fills the width it is given, with the label in the middle.
  final bool expand;

  /// Space left and right of the label.
  final double padding;

  /// Adds a chevron that opens a menu of its own (Artists: which artists).
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final fg = selected ? p.background : p.text;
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
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            widthFactor: expand ? null : 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: animated
                  ? const Duration(milliseconds: 150)
                  : Duration.zero,
              constraints: const BoxConstraints(minHeight: 38),
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 4),
              decoration: ShapeDecoration(
                color: selected ? p.text : p.raised,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leadingIcon case final leading?) ...[
                    RondoIcon(leading, size: 16, stroke: 2, color: fg),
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
                    RondoIcon(trailing, size: 14, stroke: 2, color: fg),
                  ],
                  if (onMenu != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onMenu,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: RondoIcon(
                          RondoIcons.chevronDown,
                          size: 14,
                          stroke: 2,
                          color: fg,
                        ),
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

/// A row of [RondoChip]s where exactly one is selected (search's scopes, the
/// ranges of the statistics). Scrolls sideways when it does not fit.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.spacing = 8,
    super.key,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;
  final double spacing;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: padding,
    child: Row(
      spacing: spacing,
      children: [
        for (final value in values)
          RondoChip(
            label: labelOf(value),
            selected: value == selected,
            onTap: () => onSelected(value),
          ),
      ],
    ),
  );
}

/// Two to four choices side by side in one raised block ("Off", "Per song",
/// "Per album"). The chosen one is filled with the text colour.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final List<T> values;

  /// Null when none of [values] is the current one.
  final T? selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(24),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final value in values)
              Expanded(
                child: _Segment(
                  label: labelOf(value),
                  selected: value == selected,
                  onTap: () => onSelected(value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.text : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: RondoText.chip.copyWith(
                color: selected ? p.background : p.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
