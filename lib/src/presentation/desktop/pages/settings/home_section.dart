import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/desktop/system/home_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Which rows Home shows and in what order, and pins.
class HomeSection extends ConsumerWidget {
  const HomeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _HomeRows(),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.pins,
          children: [
            DeskSettingSwitch(
              setting: AppSetting.pinsEnabled,
              title: s.enablePins,
              subtitle: s.enablePinsHint,
            ),
            if (ref.watch(settingProvider(AppSetting.pinsEnabled)))
              DeskEnumSetting<PinLongevity>(
                title: s.pinsLongevity,
                subtitle: s.pinsLongevityHint,
                setting: AppSetting.pinLongevity,
                value: pinLongevityProvider,
                options: {
                  PinLongevity.days7: s.daysCount(7),
                  PinLongevity.days14: s.daysCount(14),
                  PinLongevity.days30: s.daysCount(30),
                  PinLongevity.infinite: s.never,
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// The rows of Home in their order: a grip to drag, a switch to hide.
class _HomeRows extends ConsumerWidget {
  const _HomeRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final layout = ref.watch(homeLayoutProvider);
    final notifier = ref.read(homeLayoutProvider.notifier);
    final settings = ref.read(appSettingsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.arrangeHomeHint,
          style: DeskText.body.copyWith(
            fontWeight: FontWeight.w400,
            color: palette.muted,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.card),
          ),
          child: Column(
            children: [
              _HomeRowTile(
                title: s.drift,
                subtitle: s.alwaysFirst,
                shown: layout.drift,
                onShown: (value) => unawaited(notifier.setDrift(value: value)),
              ),
              _HomeRowTile(
                title: s.whereYouLeftOff,
                subtitle: s.leftOffHint,
                shown: layout.leftOff,
                onShown: (value) =>
                    unawaited(notifier.setLeftOff(value: value)),
              ),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: layout.rows.length,
                onReorderItem: (from, to) => unawaited(notifier.move(from, to)),
                proxyDecorator: (child, _, _) => Material(
                  color: palette.raised,
                  borderRadius: BorderRadius.circular(DeskRadius.button),
                  child: child,
                ),
                itemBuilder: (context, index) {
                  final row = layout.rows[index];
                  return _HomeRowTile(
                    key: ValueKey(row),
                    title: row.label(s),
                    index: index,
                    count: layout.rows.length,
                    onMove: (to) => unawaited(notifier.move(index, to)),
                    shown: !ref.watch(settingProvider(row.hiddenBy)),
                    onShown: (value) =>
                        settings.setEnabled(row.hiddenBy, value: !value),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PillButton(
          label: s.putHomeBack,
          icon: DeskIcons.refresh,
          height: 40,
          onPressed: () {
            unawaited(notifier.reset());
            for (final row in HomeRow.values) {
              settings.setEnabled(row.hiddenBy, value: false);
            }
          },
        ),
      ],
    );
  }
}

class _HomeRowTile extends StatelessWidget {
  const _HomeRowTile({
    required this.title,
    required this.shown,
    required this.onShown,
    this.subtitle,
    this.index,
    this.count = 0,
    this.onMove,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool shown;
  final ValueChanged<bool> onShown;

  /// The place of a row that moves; null for the two fixed parts.
  final int? index;
  final int count;
  final ValueChanged<int>? onMove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final index = this.index;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        spacing: 14,
        children: [
          if (index == null)
            const SizedBox(width: 28)
          else
            // Dragged with the mouse; the arrow keys or a press move it
            // without one.
            Builder(
              builder: (anchor) => CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.arrowUp): () {
                    if (index > 0) onMove!(index - 1);
                  },
                  const SingleActivator(LogicalKeyboardKey.arrowDown): () {
                    if (index < count - 1) onMove!(index + 1);
                  },
                },
                child: ReorderableDragStartListener(
                  index: index,
                  child: DeskIconButton(
                    icon: DeskIcons.drag,
                    label: s.moveRow(title),
                    size: 28,
                    iconSize: 18,
                    color: palette.muted,
                    onPressed: () => unawaited(
                      showDeskMenu(
                        anchor,
                        position: menuAnchorBelow(anchor),
                        entries: [
                          DeskMenuItem(
                            label: s.moveUp,
                            icon: DeskIcons.chevronUp,
                            onSelected: index == 0
                                ? null
                                : () => onMove!(index - 1),
                          ),
                          DeskMenuItem(
                            label: s.moveDown,
                            icon: DeskIcons.chevronDown,
                            onSelected: index == count - 1
                                ? null
                                : () => onMove!(index + 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: DeskText.body.copyWith(color: palette.text)),
                if (subtitle case final subtitle?)
                  Text(
                    subtitle,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
              ],
            ),
          ),
          DeskSwitch(
            value: shown,
            label: s.showOnHomeLabel(title),
            onChanged: onShown,
          ),
        ],
      ),
    );
  }
}
