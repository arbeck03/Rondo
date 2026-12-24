import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Title and subtitle lines used by rows and sheet headers.
class TitleLines extends StatelessWidget {
  const TitleLines({
    required this.title,
    this.subtitle,
    this.titleStyle = RondoText.rowTitle,
    this.titleColor,
    this.subtitleLeading,
    this.titleLines = 1,
    this.subtitleLines = 1,
    super.key,
  });

  final String title;
  final String? subtitle;
  final TextStyle titleStyle;
  final Color? titleColor;

  /// Lines the title may wrap to; settings rows allow two.
  final int titleLines;
  final int subtitleLines;

  /// Small badges before the subtitle (downloaded, explicit).
  final Widget? subtitleLeading;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final sub = subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
          style: titleStyle.copyWith(color: titleColor ?? p.text),
        ),
        if (sub != null && sub.isNotEmpty) ...[
          const SizedBox(height: 1),
          Row(
            children: [
              if (subtitleLeading != null) ...[
                subtitleLeading!,
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  sub,
                  maxLines: subtitleLines,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.caption.copyWith(color: p.muted),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A list row: optional leading artwork or icon, two lines of text, and an
/// optional ⋯ button that opens the item's menu.
///
/// 62 px high at normal text size; grows with larger text. [highlighted]
/// marks the playing item (accent title).
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.subtitleLeading,
    this.onTap,
    this.onLongPress,
    this.onMore,
    this.highlighted = false,
    this.minHeight = 62,
    this.horizontalPadding = 20,
    this.subtitleLines = 1,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? subtitleLeading;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Opens the item's menu; shows the ⋯ button when set.
  final VoidCallback? onMore;
  final bool highlighted;
  final double minHeight;
  final double horizontalPadding;
  final int subtitleLines;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress ?? onMore,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            4,
            onMore == null
                ? horizontalPadding
                : (horizontalPadding - 12).clamp(0, double.infinity),
            4,
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 14)],
              Expanded(
                child: TitleLines(
                  title: title,
                  subtitle: subtitle,
                  subtitleLeading: subtitleLeading,
                  subtitleLines: subtitleLines,
                  titleColor: highlighted ? p.accent : p.text,
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 10), trailing!],
              if (onMore != null) MoreButton(itemName: title, onTap: onMore!),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 48 px ⋯ button at the end of a row.
class MoreButton extends StatelessWidget {
  const MoreButton({required this.itemName, required this.onTap, super.key});

  final String itemName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RondoIconButton(
    icon: RondoIcons.more,
    label: S.of(context).optionsFor(itemName),
    size: 22,
    color: AppPalette.from(context).muted,
    onPressed: onTap,
  );
}

/// The arrow at the end of a row that opens a page.
class RowChevron extends StatelessWidget {
  const RowChevron({super.key});

  @override
  Widget build(BuildContext context) => RondoIcon(
    RondoIcons.chevronRight,
    size: 18,
    color: AppPalette.from(context).chevron,
  );
}

/// A settings entry that opens a page or a picker. With an [icon] it is a
/// 72 px row of the settings overview; without one a 60 px row with the
/// current [value] before the arrow.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.title,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.value,
    this.highlighted = false,
    this.chevron = true,
    this.horizontalPadding = 20,
    super.key,
  });

  final String title;
  final String? subtitle;
  final RondoIcons? icon;

  /// The current choice, shown in muted text before the arrow.
  final String? value;

  /// The open section in the two-pane settings.
  final bool highlighted;
  final bool chevron;
  final double horizontalPadding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final current = value;
    final glyph = icon;
    return Material(
      color: highlighted ? p.raised : Colors.transparent,
      borderRadius: highlighted ? BorderRadius.circular(16) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: highlighted ? BorderRadius.circular(16) : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: glyph == null ? 60 : 72),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 8,
            ),
            child: Row(
              children: [
                if (glyph != null) ...[
                  RondoIcon(glyph, size: 24, color: p.muted),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  flex: 3,
                  child: TitleLines(
                    title: title,
                    subtitle: subtitle,
                    titleStyle: glyph == null
                        ? RondoText.menuRow
                        : RondoText.rowTitle,
                    titleLines: 3,
                    subtitleLines: 3,
                  ),
                ),
                if (current != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Text(
                      current,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.caption.copyWith(
                        fontSize: 15,
                        color: p.muted,
                      ),
                    ),
                  ),
                ],
                if (chevron) ...[
                  const SizedBox(width: 12),
                  const RowChevron(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A settings entry with an on/off switch. The whole row toggles.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.horizontalPadding = 20,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MergeSemantics(
      child: InkWell(
        onTap: change == null ? null : () => change(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TitleLines(
                    title: title,
                    subtitle: subtitle,
                    titleStyle: RondoText.menuRow,
                    titleLines: 4,
                    subtitleLines: 6,
                  ),
                ),
                const SizedBox(width: 16),
                RondoSwitch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The design's 50×30 switch: accent track and dark knob when on.
class RondoSwitch extends StatelessWidget {
  const RondoSwitch({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final change = onChanged;
    return Semantics(
      toggled: value,
      enabled: change != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: change == null ? null : () => change(!value),
        child: SizedBox(
          width: 50,
          height: 48,
          child: Center(
            child: Opacity(
              opacity: change == null ? 0.5 : 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 50,
                height: 30,
                padding: const EdgeInsets.all(4),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value ? p.accent : p.track,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? p.onAccent : p.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One of several choices in a sheet: a 22 px radio mark and a label.
class SelectionMark extends StatelessWidget {
  const SelectionMark({required this.selected, this.color, super.key});

  final bool selected;

  /// The filled circle; the text colour when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final fill = color ?? p.text;
    return SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? fill : null,
          border: selected ? null : Border.all(color: p.chevron, width: 2),
        ),
        child: selected
            ? Center(
                child: RondoIcon(
                  RondoIcons.check,
                  size: 16,
                  stroke: 3,
                  color: p.background,
                ),
              )
            : null,
      ),
    );
  }
}

/// One of several choices, of which one is on.
class RadioRow extends StatelessWidget {
  const RadioRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.horizontalPadding = 20,
    super.key,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              children: [
                RadioDot(selected: selected),
                const SizedBox(width: 16),
                Expanded(
                  // Around the text only: a button at the end is 48 high and
                  // would make its row taller than the others.
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: TitleLines(
                      title: label,
                      subtitle: subtitle,
                      titleStyle: RondoText.menuRow,
                      titleLines: 2,
                      subtitleLines: 2,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The ring of a [RadioRow], filled with ice while [selected].
class RadioDot extends StatelessWidget {
  const RadioDot({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Container(
      width: 22,
      height: 22,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? p.accent : p.chevron, width: 2),
      ),
      child: selected
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.accent,
              ),
            )
          : null,
    );
  }
}
