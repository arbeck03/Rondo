import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Which rows Home has, in what order, and the buttons beside its title
/// (board `HomeRows`).
class HomeSettings extends ConsumerWidget {
  const HomeSettings({super.key});

  static const Map<PinLongevity, String> _pinLongevityLabels = {
    PinLongevity.days7: '7 days',
    PinLongevity.days14: '14 days',
    PinLongevity.days30: '30 days',
    PinLongevity.infinite: 'Infinite',
  };

  static (String, String?) _label(S s, HomeRow row) => switch (row) {
    HomeRow.recentlyAdded => (s.recentlyAddedRow, null),
    HomeRow.recentReleases => (s.recentReleases, s.rowReleasesNote),
    HomeRow.madeForYou => (s.madeForYouRow, s.rowMixesNote),
    HomeRow.recentlyPlayed => (s.recentlyPlayedRow, null),
    HomeRow.favourites => (s.favourites, null),
    HomeRow.playlists => (s.playlists, null),
    HomeRow.frequentlyPlayed => (s.frequentlyPlayedRow, null),
    HomeRow.leftOff => (s.whereYouLeftOff, s.rowLeftOffNote),
    HomeRow.comesBack => (s.comesBack, s.rowComesBackNote),
    HomeRow.onTheWay => (s.onTheWay, s.rowOnTheWayNote),
    HomeRow.kept => (s.keptOnHome, s.rowKeptNote),
    HomeRow.genres => (s.genres, null),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final order = ref.watch(homeRowOrderProvider);
    final settings = ref.read(appSettingsProvider.notifier);

    /// Moves the row at [from] to stand at [to].
    void move(int from, int to) {
      if (to < 0 || to >= order.length || from == to) return;
      final rows = [...order];
      rows.insert(to, rows.removeAt(from));
      settings.setHomeRowOrder(rows);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Always on top, so it has no place in the order below.
        if (ref.watch(recommendationsEnabledProvider))
          SettingsSwitch(
            title: s.driftOnHome,
            subtitle: s.driftOnHomeNote,
            value: ref.watch(driftShownProvider),
            onChanged: (shown) =>
                settings.setEnabled(AppSetting.driftHidden, value: !shown),
          ),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          buildDefaultDragHandles: false,
          itemCount: order.length,
          onReorder: (from, to) => move(from, to > from ? to - 1 : to),
          proxyDecorator: (child, _, _) => Material(
            color: AppPalette.from(context).raised,
            borderRadius: BorderRadius.circular(16),
            child: child,
          ),
          itemBuilder: (_, index) {
            final row = order[index];
            final (title, note) = _label(s, row);
            return _HomeRowTile(
              key: ValueKey(row),
              index: index,
              title: title,
              note: note,
              shown: ref.watch(homeRowShownProvider(row)),
              onChanged: (value) => settings.showHomeRow(row, shown: value),
              onUp: index > 0 ? () => move(index, index - 1) : null,
              onDown: index < order.length - 1
                  ? () => move(index, index + 1)
                  : null,
            );
          },
        ),
        GroupLabel(s.homeButtons),
        SettingCheckbox(
          setting: AppSetting.pinsEnabled,
          label: s.pinnedButton,
        ),
        SettingCheckbox(
          setting: AppSetting.offlineModeToggle,
          label: s.offlineButton,
          note: s.offlineButtonNote,
        ),
        SettingsEnumDropdown<PinLongevity>(
          label: 'Pins longevity',
          setting: AppSetting.pinLongevity,
          value: pinLongevityProvider,
          options: _pinLongevityLabels,
        ),
        const SettingNote('Auto expire pins to keep it always fresh.'),
      ],
    );
  }
}

class _HomeRowTile extends StatelessWidget {
  const _HomeRowTile({
    required this.index,
    required this.title,
    required this.note,
    required this.shown,
    required this.onChanged,
    required this.onUp,
    required this.onDown,
    super.key,
  });

  final int index;
  final String title;
  final String? note;
  final bool shown;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 70),
        child: Row(
          children: [
            const SizedBox(width: 10),
            Semantics(
              label: s.moveRow(title),
              customSemanticsActions: {
                if (onUp case final up?)
                  CustomSemanticsAction(label: s.moveRowUp(title)): up,
                if (onDown case final down?)
                  CustomSemanticsAction(label: s.moveRowDown(title)): down,
              },
              child: ReorderableDragStartListener(
                index: index,
                child: SizedBox.square(
                  dimension: 48,
                  child: Center(
                    child: RondoIcon(
                      RondoIcons.dragHandle,
                      size: 22,
                      color: p.muted,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SettingsSwitch(
                title: title,
                subtitle: note,
                value: shown,
                onChanged: onChanged,
                horizontalPadding: 6,
              ),
            ),
            const SizedBox(width: 14),
          ],
        ),
      ),
    );
  }
}
