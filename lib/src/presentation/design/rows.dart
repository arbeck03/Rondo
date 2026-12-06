import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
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
    super.key,
  });

  final String title;
  final String? subtitle;
  final TextStyle titleStyle;
  final Color? titleColor;

  /// Lines the title may wrap to; settings rows allow two.
  final int titleLines;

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
        if (sub != null && sub.isNotEmpty)
          Row(
            children: [
              if (subtitleLeading != null) ...[
                subtitleLeading!,
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.caption.copyWith(color: p.muted),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A list row: optional leading artwork or icon, two lines of text, and an
/// optional ⋯ button that opens the item's menu.
///
/// 60 px high at normal text size; grows with larger text. [highlighted]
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
    this.minHeight = 60,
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

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress ?? onMore,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 4, onMore == null ? 16 : 8, 4),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: TitleLines(
                  title: title,
                  subtitle: subtitle,
                  subtitleLeading: subtitleLeading,
                  titleStyle: highlighted
                      ? RondoText.rowTitleStrong
                      : RondoText.rowTitle,
                  titleColor: highlighted ? p.accent : p.text,
                ),
              ),
              ?trailing,
              if (onMore != null) MoreButton(itemName: title, onTap: onMore!),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 44 px ⋯ button at the end of a row.
class MoreButton extends StatelessWidget {
  const MoreButton({required this.itemName, required this.onTap, super.key});

  final String itemName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: S.of(context).optionsFor(itemName),
    icon: Icon(Icons.more_horiz_rounded, color: AppPalette.from(context).muted),
  );
}

/// The 44 px rounded tile that holds a settings icon.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 22, color: p.accent),
    );
  }
}

/// A settings entry that opens a page: icon tile, title, subtitle, chevron.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.title,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.value,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// The current choice, shown in muted text before the chevron.
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final current = value;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: icon == null ? 56 : 68),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 16, 6),
          child: Row(
            children: [
              if (icon != null) ...[IconTile(icon!), const SizedBox(width: 12)],
              Expanded(
                child: TitleLines(
                  title: title,
                  subtitle: subtitle,
                  titleStyle: RondoText.rowTitleStrong,
                  titleLines: 2,
                ),
              ),
              if (current != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    current,
                    style: RondoText.caption.copyWith(color: p.muted),
                  ),
                ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 20, color: p.muted),
            ],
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
    this.icon,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MergeSemantics(
      child: InkWell(
        onTap: change == null ? null : () => change(!value),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: icon == null ? 56 : 68),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 16, 6),
            child: Row(
              children: [
                if (icon != null) ...[
                  IconTile(icon!),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: TitleLines(
                    title: title,
                    subtitle: subtitle,
                    titleStyle: RondoText.rowTitleStrong,
                    titleLines: 2,
                  ),
                ),
                const SizedBox(width: 12),
                RondoSwitch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The design's 46×28 switch: accent track and dark knob when on.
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
          width: 46,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 46,
              height: 28,
              padding: const EdgeInsets.all(3),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: value ? p.accent : p.raised,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value ? p.onAccent : p.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
