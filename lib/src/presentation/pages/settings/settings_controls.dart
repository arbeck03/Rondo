import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

ButtonStyle settingsButtonStyle() => TextButton.styleFrom(
  minimumSize: const Size(44, 44),
  padding: const EdgeInsets.symmetric(horizontal: 20),
  alignment: Alignment.centerLeft,
  shape: const RoundedRectangleBorder(),
);

class SettingsGroupHeader extends StatelessWidget {
  const SettingsGroupHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => GroupLabel(title);
}

class SettingNote extends StatelessWidget {
  const SettingNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
    child: Text(
      text,
      style: RondoText.caption.copyWith(
        color: AppPalette.from(context).muted,
        height: 1.4,
      ),
    ),
  );
}

class SettingCheckbox extends ConsumerWidget {
  const SettingCheckbox({
    required this.setting,
    required this.label,
    this.onEnabled,
    this.inverted = false,
    super.key,
  });

  final AppSetting setting;
  final String label;
  final VoidCallback? onEnabled;

  /// The switch shows the opposite of the stored flag: "Show X" over a
  /// stored "hide X".
  final bool inverted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stored = ref.watch(settingProvider(setting));
    return SettingsSwitch(
      title: label,
      value: stored != inverted,
      onChanged: (on) {
        ref
            .read(appSettingsProvider.notifier)
            .setEnabled(setting, value: on != inverted);
        if (on) onEnabled?.call();
      },
    );
  }
}

class SettingDropdown<T> extends StatelessWidget {
  const SettingDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.trailing,
    this.width = 140,
    super.key,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final Widget? trailing;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final extra = trailing;
    Future<void> pick() async {
      final picked = await showPickerSheet<T>(
        context,
        title: label,
        options: [
          for (final entry in options.entries)
            PickerOption(entry.key, entry.value),
        ],
        selected: value,
      );
      if (picked != null) onChanged(picked);
    }

    // `ice-T-*` dropdown row: 54 px, 15/600 label, the choice in accent
    // 13/700 with a chevron. The whole row opens the picker.
    return MergeSemantics(
      child: InkWell(
        onTap: () => unawaited(pick()),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: RondoText.rowTitle.copyWith(color: p.text),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Text(
                        options[value] ?? '',
                        style: RondoText.chip.copyWith(color: p.accent),
                      ),
                      RondoIcon(
                        RondoIcons.chevronDown,
                        size: 16,
                        color: p.accent,
                      ),
                    ],
                  ),
                ),
                ?extra,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsEnumDropdown<T extends Enum> extends ConsumerWidget {
  const SettingsEnumDropdown({
    required this.label,
    required this.setting,
    required this.value,
    required this.options,
    this.trailing,
    this.width = 140,
    super.key,
  });

  final String label;
  final AppSetting setting;
  final ProviderListenable<T> value;
  final Map<T, String> options;
  final Widget? trailing;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingDropdown<T>(
    label: label,
    value: ref.watch(value),
    options: options,
    trailing: trailing,
    width: width,
    onChanged: (selected) =>
        ref.read(appSettingsProvider.notifier).setValue(setting, selected.name),
  );
}

class ColorThemePicker extends ConsumerWidget {
  const ColorThemePicker({
    this.label = 'Colour theme',
    this.centered = false,
    this.scrollable = false,
    super.key,
  });

  final String label;
  final bool centered;
  final bool scrollable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selected = ref.watch(colorThemeProvider);
    final swatches = [
      for (final option in ColorTheme.values)
        _ColorThemeSwatch(
          colors: AppColors.of(option),
          label: AppPalette.of(option).name,
          selected: option == selected,
          onTap: () => ref
              .read(appSettingsProvider.notifier)
              .setValue(AppSetting.colorTheme, option.name),
        ),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: scrollable ? 0 : 20,
        vertical: 4,
      ),
      child: Column(
        crossAxisAlignment: centered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              height: 1.2,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          if (scrollable)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(spacing: 12, children: swatches),
            )
          else
            Wrap(
              alignment: centered ? WrapAlignment.center : WrapAlignment.start,
              spacing: 12,
              runSpacing: 8,
              children: swatches,
            ),
        ],
      ),
    );
  }
}

/// The colour scheme grid of `ice-T-Interface`: three columns of 78 px
/// tiles, each in its own scheme's background, accent dot and text colour;
/// the chosen one has a 2 px accent border.
class ColorSchemeGrid extends ConsumerWidget {
  const ColorSchemeGrid({this.label = 'Color scheme', super.key});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final selected = ref.watch(colorThemeProvider);
    // The design's order: the default scheme first, then the rest.
    final options = [
      ColorTheme.blackIce,
      for (final option in ColorTheme.values)
        if (option != ColorTheme.blackIce) option,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 20 / 13,
              color: p.text,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Column(
            spacing: 8,
            children: [
              for (var row = 0; row < options.length; row += 3)
                Row(
                  spacing: 8,
                  children: [
                    for (var i = row; i < row + 3; i++)
                      Expanded(
                        child: i < options.length
                            ? _ColorSchemeTile(
                                scheme: AppPalette.of(options[i]),
                                selected: options[i] == selected,
                                onTap: () => ref
                                    .read(appSettingsProvider.notifier)
                                    .setValue(
                                      AppSetting.colorTheme,
                                      options[i].name,
                                    ),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorSchemeTile extends StatelessWidget {
  const _ColorSchemeTile({
    required this.scheme,
    required this.selected,
    required this.onTap,
  });

  final AppPalette scheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      selected: selected,
      label: scheme.name,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.background,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? p.accent : p.divider,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 78,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.accent,
                    ),
                  ),
                  Text(
                    scheme.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textScaler: MediaQuery.textScalerOf(
                      context,
                    ).clamp(maxScaleFactor: 1.2),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: scheme.text,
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

class _ColorThemeSwatch extends StatelessWidget {
  const _ColorThemeSwatch({
    required this.colors,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppColors colors;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: Tooltip(
      message: label,
      child: InkResponse(
        mouseCursor: WidgetStateMouseCursor.clickable,
        onTap: onTap,
        radius: 24,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 36,
          height: 36,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.onSurface.withValues(
                      alpha: 0.24,
                    ),
              width: selected ? 2 : 1,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.primary,
                  colors.primary,
                  colors.panel,
                  colors.panel,
                ],
                stops: const [0, 0.5, 0.5, 1],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class SettingSlider extends ConsumerWidget {
  const SettingSlider({
    required this.label,
    required this.setting,
    required this.value,
    required this.min,
    required this.max,
    this.step = 1,
    this.suffix = '',
    super.key,
  });

  final String label;
  final AppSetting setting;
  final ProviderListenable<double> value;
  final double min;
  final double max;
  final double step;
  final String suffix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final current = ref.watch(value);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: RondoText.rowTitleStrong.copyWith(color: p.text),
                ),
              ),
              Text(
                '${current.round()}$suffix',
                style: RondoText.caption.copyWith(color: p.muted),
              ),
            ],
          ),
          Slider(
            value: current.clamp(min, max),
            min: min,
            max: max,
            divisions: ((max - min) / step).round(),
            onChanged: (selected) => ref
                .read(appSettingsProvider.notifier)
                .setNumber(setting, selected),
          ),
        ],
      ),
    );
  }
}
