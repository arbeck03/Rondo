import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/shortcuts.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/window_scale.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The colour schemes, the letters and what pages show.
class LookSection extends ConsumerWidget {
  const LookSection({super.key});

  /// The window is too small to be drawn at the chosen size.
  static bool _held(BuildContext context, int percent) {
    final view = View.of(context);
    final size = view.physicalSize / view.devicePixelRatio;
    return WindowScale.fit(percent / 100, size) != percent / 100;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final desktop = ref.watch(desktopSettingsProvider);
    final settings = ref.read(desktopSettingsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SchemeGrid(),
        const SizedBox(height: 18),
        DeskSettingsGroup(
          children: [
            DeskSegmentSetting<AppFont>(
              title: s.letters,
              setting: AppSetting.appFont,
              value: appFontProvider,
              options: const {
                AppFont.onest: 'Onest',
                AppFont.manrope: 'Manrope',
                AppFont.inter: 'Inter',
              },
            ),
            DeskSettingsRow(
              title: s.sizeOfEverything,
              subtitle: _held(context, desktop.scale)
                  ? s.sizeNeedsWindow
                  : isMacKeyboard
                  ? s.sizeKeysMac
                  : s.sizeKeys,
              trailing: DeskChoice<int>(
                label: s.sizeOfEverything,
                value: desktop.scale,
                options: {
                  for (final percent in DesktopSettings.scales)
                    percent: '$percent%',
                },
                onChanged: (percent) => unawaited(settings.setScale(percent)),
              ),
            ),
            DeskSettingsRow(
              title: s.rowHeight,
              subtitle: s.compactRowsHint,
              trailing: DeskSegmented<bool>(
                segments: {false: s.comfortable, true: s.compact},
                value: desktop.compactRows,
                onChanged: (value) =>
                    unawaited(settings.setCompactRows(value: value)),
              ),
            ),
            DeskSettingSwitch(
              setting: AppSetting.albumArtTint,
              title: s.colourFromCover,
              subtitle: s.colourFromCoverHint,
            ),
            DeskSettingSwitch(
              setting: AppSetting.artworkAccent,
              title: s.matchButtonColours,
            ),
            DeskSettingSwitch(
              setting: AppSetting.ratingsHidden,
              title: s.hideSongRatings,
            ),
            DeskEnumSetting<StartPage>(
              title: s.startOn,
              setting: AppSetting.defaultStartPage,
              value: defaultStartPageProvider,
              options: {
                StartPage.home: s.tabHome,
                StartPage.browse: s.library,
              },
            ),
            DeskEnumSetting<ItemList>(
              title: s.openLibraryOn,
              setting: AppSetting.defaultBrowseTab,
              value: defaultBrowseTabProvider,
              options: {
                ItemList.albums: s.albums,
                ItemList.artists: s.artists,
                ItemList.genres: s.genres,
                ItemList.playlists: s.playlists,
                ItemList.songs: s.songs,
              },
            ),
            DeskSettingSwitch(
              setting: AppSetting.letterRuler,
              title: s.showLetterIndex,
            ),
          ],
        ),
      ],
    );
  }
}

/// Five schemes in a row, each drawn in its own colours.
class _SchemeGrid extends ConsumerWidget {
  const _SchemeGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(colorThemeProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 145).floor().clamp(2, 5);
        final width = (constraints.maxWidth - 18 * (columns - 1)) / columns;
        return Wrap(
          spacing: 18,
          runSpacing: 18,
          children: [
            for (final option in ColorTheme.pickerOrder)
              SizedBox(
                width: width.floorToDouble(),
                child: _SchemeTile(
                  scheme: deskPalette(option),
                  selected: option == selected,
                  onPressed: () => ref
                      .read(appSettingsProvider.notifier)
                      .setValue(AppSetting.colorTheme, option.name),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SchemeTile extends StatelessWidget {
  const _SchemeTile({
    required this.scheme,
    required this.selected,
    required this.onPressed,
  });

  final AppPalette scheme;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      label: scheme.name,
      selected: selected,
      radius: 20,
      onPressed: onPressed,
      builder: (context, hovered) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 7,
        children: [
          Container(
            height: 100,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected ? palette.text : Colors.transparent,
                width: 2,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: hovered && !selected ? palette.muted : palette.dim,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RondoMark(
                    size: 30,
                    color: scheme.text,
                    dotColor: scheme.accent,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: FractionallySizedBox(
                      widthFactor: 0.6,
                      child: Container(
                        height: 5,
                        decoration: BoxDecoration(
                          color: scheme.text,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Text(
            scheme.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DeskText.menu.copyWith(color: palette.text),
          ),
        ],
      ),
    );
  }
}
