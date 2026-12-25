import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/form_skin.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The space between two groups of a settings section.
const settingsGroupGap = SizedBox(height: 24);

/// A row with a switch for a stored on/off setting. [inverted] shows the
/// opposite of the stored flag: "Show X" over a stored "hide X".
class DeskSettingSwitch extends ConsumerWidget {
  const DeskSettingSwitch({
    required this.setting,
    required this.title,
    this.subtitle,
    this.inverted = false,
    super.key,
  });

  final AppSetting setting;
  final String title;
  final String? subtitle;
  final bool inverted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stored = ref.watch(settingProvider(setting));
    return DeskSettingsRow(
      title: title,
      subtitle: subtitle,
      trailing: DeskSwitch(
        value: stored != inverted,
        label: title,
        onChanged: (on) => ref
            .read(appSettingsProvider.notifier)
            .setEnabled(setting, value: on != inverted),
      ),
    );
  }
}

/// A row with a drop-down of the values of an enum setting.
class DeskEnumSetting<T extends Enum> extends ConsumerWidget {
  const DeskEnumSetting({
    required this.title,
    required this.setting,
    required this.value,
    required this.options,
    this.subtitle,
    this.width,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final AppSetting setting;
  final ProviderListenable<T> value;
  final Map<T, String> options;
  final double? width;

  /// A button after the drop-down, such as "Refresh".
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(value);
    return DeskSettingsRow(
      title: title,
      subtitle: subtitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          DeskChoice<T>(
            label: title,
            value: current,
            options: options,
            width: width,
            onChanged: (selected) => ref
                .read(appSettingsProvider.notifier)
                .setValue(setting, selected.name),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A drop-down field showing [value]; it opens a menu of [options].
class DeskChoice<T> extends StatelessWidget {
  const DeskChoice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.width,
    super.key,
  });

  /// What the field sets, for screen readers.
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  /// As wide as its label when null.
  final double? width;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (anchor) => Semantics(
      label: label,
      child: DeskSelect(
        label: options[value] ?? '',
        width: width,
        onPressed: () => unawaited(
          showDeskMenu(
            anchor,
            position: menuAnchorBelow(anchor),
            width: math.max(200, width ?? 0),
            entries: [
              for (final MapEntry(key: option, value: text) in options.entries)
                DeskMenuItem(
                  label: text,
                  checked: option == value,
                  onSelected: () {
                    if (option != value) onChanged(option);
                  },
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The small raised button at the end of a settings row.
class DeskRowButton extends StatelessWidget {
  const DeskRowButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final DeskIcons? icon;
  final bool primary;

  @override
  Widget build(BuildContext context) => PillButton(
    label: label,
    icon: icon,
    style: primary ? PillStyle.primary : PillStyle.neutral,
    onPressed: onPressed,
  );
}

/// Shows one of the app's own forms (with its title and buttons) in a
/// desktop dialog. The form closes it with Navigator.pop.
Future<T?> showDeskForm<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double width = 460,
}) => showDeskDialog<T>(
  context,
  builder: (context) {
    final palette = AppPalette.from(context);
    return Center(
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        child: Container(
          width: width,
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.fromLTRB(8, 18, 8, 12),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.dialog),
            border: Border.all(color: palette.divider),
            boxShadow: DeskShadow.floating(palette),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              child: DeskFormSkin(child: Builder(builder: builder)),
            ),
          ),
        ),
      ),
    );
  },
);

/// A label over content that isn't a card of rows.
class SettingsLabel extends StatelessWidget {
  const SettingsLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: DeskText.menu.copyWith(
          fontWeight: FontWeight.w400,
          color: AppPalette.from(context).muted,
        ),
      ),
    ),
  );
}

/// A row with a few choices side by side for an enum setting.
class DeskSegmentSetting<T extends Enum> extends ConsumerWidget {
  const DeskSegmentSetting({
    required this.title,
    required this.setting,
    required this.value,
    required this.options,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final AppSetting setting;
  final ProviderListenable<T> value;
  final Map<T, String> options;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DeskSettingsRow(
    title: title,
    subtitle: subtitle,
    trailing: DeskSegmented<T>(
      value: ref.watch(value),
      segments: options,
      onChanged: (selected) => ref
          .read(appSettingsProvider.notifier)
          .setValue(setting, selected.name),
    ),
  );
}
