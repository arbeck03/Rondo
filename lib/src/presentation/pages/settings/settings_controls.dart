import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

class SettingNote extends StatelessWidget {
  const SettingNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
    child: Text(
      text,
      style: RondoText.caption.copyWith(
        fontSize: 14,
        color: AppPalette.from(context).muted,
        height: 1.5,
      ),
    ),
  );
}

class SettingCheckbox extends ConsumerWidget {
  const SettingCheckbox({
    required this.setting,
    required this.label,
    this.note,
    this.onEnabled,
    this.inverted = false,
    super.key,
  });

  final AppSetting setting;
  final String label;
  final String? note;
  final VoidCallback? onEnabled;

  /// The switch shows the opposite of the stored flag: "Show X" over a
  /// stored "hide X".
  final bool inverted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stored = ref.watch(settingProvider(setting));
    return SettingsSwitch(
      title: label,
      subtitle: note,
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
    super.key,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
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

    final row = SettingsTile(
      title: label,
      value: options[value] ?? '',
      onTap: () => unawaited(pick()),
    );
    if (extra == null) return row;
    return Row(
      children: [
        Expanded(child: row),
        extra,
        const SizedBox(width: 8),
      ],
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
    super.key,
  });

  final String label;
  final AppSetting setting;
  final ProviderListenable<T> value;
  final Map<T, String> options;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingDropdown<T>(
    label: label,
    value: ref.watch(value),
    options: options,
    trailing: trailing,
    onChanged: (selected) =>
        ref.read(appSettingsProvider.notifier).setValue(setting, selected.name),
  );
}

/// Two or three choices next to each other under their name.
class SettingSegments<T extends Enum> extends ConsumerWidget {
  const SettingSegments({
    required this.label,
    required this.setting,
    required this.value,
    required this.options,
    super.key,
  });

  final String label;
  final AppSetting setting;
  final ProviderListenable<T> value;
  final Map<T, String> options;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: RondoText.menuRow.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppPalette.from(context).text,
              ),
            ),
          ),
        ),
        SegmentedControl<T>(
          values: options.keys.toList(),
          selected: ref.watch(value),
          labelOf: (option) => options[option]!,
          onSelected: (option) => ref
              .read(appSettingsProvider.notifier)
              .setValue(setting, option.name),
        ),
      ],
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
                  style: RondoText.menuRow.copyWith(color: p.text),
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
