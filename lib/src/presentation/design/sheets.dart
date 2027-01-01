import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/design/rows.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// One entry of an [ActionSheet].
class SheetAction {
  const SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
    this.destructive = false,
  });

  final RondoIcons icon;
  final String label;
  final VoidCallback onTap;

  /// Accent colour, for a state that is on ("Remove from favourites").
  final bool highlighted;

  /// Error colour, for actions that delete something.
  final bool destructive;
}

/// The item header at the top of an [ActionSheet]: artwork, two lines and
/// the close button.
class SheetItemHeader extends StatelessWidget {
  const SheetItemHeader({
    required this.title,
    this.subtitle,
    this.leading,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
    child: Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 14)],
        Expanded(
          child: TitleLines(
            title: title,
            subtitle: subtitle,
            titleStyle: RondoText.itemTitle,
            titleLines: 2,
          ),
        ),
        const SheetCloseButton(),
      ],
    ),
  );
}

/// The drag handle at the top of every sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 12),
    child: Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: AppPalette.from(context).sheetHandle,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
  );
}

/// The cross at the top right of a sheet.
class SheetCloseButton extends StatelessWidget {
  const SheetCloseButton({super.key});

  @override
  Widget build(BuildContext context) => RondoIconButton(
    icon: RondoIcons.close,
    label: S.of(context).close,
    color: AppPalette.from(context).muted,
    onPressed: () => Navigator.of(context).maybePop(),
  );
}

/// A sheet title with a close button, for pickers and forms.
class SheetTitle extends StatelessWidget {
  const SheetTitle(
    this.title, {
    this.subtitle,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 8, 4),
    super.key,
  });

  final String title;
  final String? subtitle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final sub = subtitle;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: RondoText.sheetTitle.copyWith(color: p.text),
                    ),
                  ),
                  if (sub != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      sub,
                      style: RondoText.caption.copyWith(
                        fontSize: 14,
                        color: p.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SheetCloseButton(),
        ],
      ),
    );
  }
}

/// The item menu (song, album, artist, playlist): a header and a list of
/// actions. Tapping an action closes the sheet first.
class ActionSheet extends StatelessWidget {
  const ActionSheet({required this.actions, this.header, super.key});

  final Widget? header;
  final List<SheetAction> actions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          ?header,
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                for (final action in actions)
                  _ActionRow(
                    action: action,
                    color: action.destructive
                        ? p.error
                        : action.highlighted
                        ? p.accent
                        : p.text,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.action, required this.color});

  final SheetAction action;
  final Color color;

  @override
  Widget build(BuildContext context) => SheetRow(
    icon: action.icon,
    label: action.label,
    color: action.highlighted || action.destructive ? color : null,
    onTap: () {
      Navigator.of(context).pop();
      action.onTap();
    },
  );
}

/// A 52 px row of a menu: a muted 22 px icon and a 16/500 label. [color]
/// tints both, for a state that is on or an action that deletes.
class SheetRow extends StatelessWidget {
  const SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.subtitle,
    this.subtitleLines = 1,
    this.trailing,
    this.horizontalPadding = 20,
    super.key,
  });

  final RondoIcons icon;
  final String label;
  final String? subtitle;
  final int subtitleLines;
  final Color? color;
  final Widget? trailing;
  final double horizontalPadding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 6,
          ),
          child: Row(
            children: [
              RondoIcon(icon, size: 22, color: color ?? p.muted),
              const SizedBox(width: 16),
              Expanded(
                child: TitleLines(
                  title: label,
                  subtitle: subtitle,
                  subtitleLines: subtitleLines,
                  titleStyle: RondoText.menuRow,
                  titleColor: color ?? p.text,
                  titleLines: 2,
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the big buttons at the top of a menu ("Loved", "Play next"): a
/// raised 74 px block with an icon over its label.
class SheetTile extends StatelessWidget {
  const SheetTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.on = false,
    super.key,
  });

  final RondoIcons icon;
  final String label;
  final VoidCallback? onTap;

  /// Accent: this is on (loved, saved).
  final bool on;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final color = on ? p.accent : p.text;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: p.raised,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 74),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RondoIcon(icon, size: 22, stroke: 1.8, color: color),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.chip.copyWith(fontSize: 13, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays out [SheetTile]s in one row of equal widths.
class SheetTiles extends StatelessWidget {
  const SheetTiles({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [for (final child in children) Expanded(child: child)],
      ),
    ),
  );
}

/// The thin line between two groups of a sheet or settings page.
class SheetDivider extends StatelessWidget {
  const SheetDivider({this.indent = 20, super.key});

  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: indent, vertical: 5),
    child: Divider(height: 1, color: AppPalette.from(context).divider),
  );
}

/// Opens the widget from [builder] in a Rondo bottom sheet (surface, 30 px
/// top corners, scrim). Sheets taller than 90% of the screen scroll.
Future<T?> showRondoSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  constraints: BoxConstraints(
    maxWidth: 640,
    maxHeight: MediaQuery.sizeOf(context).height * 0.9,
  ),
  builder: (sheetContext) {
    final keyboard = MediaQuery.viewInsetsOf(sheetContext).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: MediaQuery.removeViewInsets(
        context: sheetContext,
        removeBottom: true,
        child: MediaQuery.removePadding(
          context: sheetContext,
          removeBottom: keyboard > 0,
          child: Builder(builder: builder),
        ),
      ),
    );
  },
);

/// Shows an item menu.
Future<void> showActionSheet(
  BuildContext context, {
  required List<SheetAction> actions,
  Widget? header,
}) => showRondoSheet<void>(
  context,
  builder: (_) => ActionSheet(header: header, actions: actions),
);

/// One option of a [PickerSheet].
class PickerOption<T> {
  const PickerOption(this.value, this.label);

  final T value;
  final String label;
}

/// A titled sheet with a single-choice list (sort order, quality). Picking
/// one closes the sheet and returns it.
class PickerSheet<T> extends StatelessWidget {
  const PickerSheet({
    required this.title,
    required this.options,
    required this.selected,
    super.key,
  });

  final String title;
  final List<PickerOption<T>> options;
  final T selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          SheetTitle(title),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                for (final option in options)
                  RadioRow(
                    label: option.label,
                    selected: option.value == selected,
                    onTap: () => Navigator.of(context).pop(option.value),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows a [PickerSheet] and returns the picked value, or null when the
/// sheet was dismissed.
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required List<PickerOption<T>> options,
  required T selected,
}) => showRondoSheet<T>(
  context,
  builder: (_) =>
      PickerSheet<T>(title: title, options: options, selected: selected),
);
