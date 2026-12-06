import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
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

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Accent colour, for a state that is on ("Remove from favourites").
  final bool highlighted;

  /// Error colour, for actions that delete something.
  final bool destructive;
}

/// The item header at the top of an [ActionSheet]: artwork and two lines.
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
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: AppPalette.from(context).divider),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          Expanded(
            child: TitleLines(
              title: title,
              subtitle: subtitle,
              titleStyle: RondoText.itemTitle,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The drag handle at the top of every sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 12),
    child: Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: AppPalette.from(context).muted,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
  );
}

/// A sheet title with a close button, for pickers and forms.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: RondoText.sectionTitle.copyWith(
                color: AppPalette.from(context).text,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: S.of(context).close,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: RondoIcon(
            RondoIcons.close,
            size: 22,
            color: AppPalette.from(context).text,
          ),
        ),
      ],
    ),
  );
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
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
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
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () {
      Navigator.of(context).pop();
      action.onTap();
    },
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Icon(action.icon, size: 22, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                action.label,
                style: RondoText.rowTitle.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Opens the widget from [builder] in a Rondo bottom sheet (surface, 20 px
/// top corners, scrim). Sheets taller than 90% of the screen scroll.
Future<T?> showRondoSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: BoxConstraints(
    maxHeight: MediaQuery.sizeOf(context).height * 0.9,
  ),
  builder: builder,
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

/// A titled sheet with a single-choice list (sort order, quality). The
/// selected option is in accent with a check mark; picking one closes the
/// sheet and returns it.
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
    final p = AppPalette.from(context);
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
              padding: const EdgeInsets.only(bottom: 12),
              children: [
                for (final option in options)
                  _PickerRow(
                    label: option.label,
                    selected: option.value == selected,
                    color: option.value == selected ? p.accent : p.text,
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

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: RondoText.rowTitle.copyWith(color: color),
                ),
              ),
              if (selected) Icon(Icons.check_rounded, size: 20, color: color),
            ],
          ),
        ),
      ),
    ),
  );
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
