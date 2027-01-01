import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';

String appFontName(AppFont font) => switch (font) {
  AppFont.onest => 'Onest',
  AppFont.manrope => 'Manrope',
  AppFont.inter => 'Inter',
};

/// The colour themes that come with a launcher icon (`ThemedAppIcon.kt`).
const _iconThemes = [
  ColorTheme.blackIce,
  ColorTheme.graphiteAmber,
  ColorTheme.deepSeaCoral,
  ColorTheme.inkLilac,
  ColorTheme.oliveChartreuse,
  ColorTheme.inkVolt,
];

/// `Look`.
class LookSettings extends ConsumerWidget {
  const LookSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final mobile = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isMobile;
    final icon = ref.watch(appSettingsProvider)[AppSetting.launcherIcon];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Palettes(),
        const SizedBox(height: 10),
        SettingSegments<AppFont>(
          label: s.letters,
          setting: AppSetting.appFont,
          value: appFontProvider,
          options: {
            for (final font in [AppFont.onest, AppFont.manrope, AppFont.inter])
              font: appFontName(font),
          },
        ),
        const SizedBox(height: 8),
        SettingDropdown<double>(
          label: s.uiSize,
          value: uiSizes.reduce(
            (a, b) =>
                (a - ref.watch(uiSizeProvider)).abs() <=
                    (b - ref.watch(uiSizeProvider)).abs()
                ? a
                : b,
          ),
          options: {for (final size in uiSizes) size: '${size.round()}%'},
          onChanged: (size) => ref
              .read(appSettingsProvider.notifier)
              .setNumber(AppSetting.uiSize, size),
        ),
        if (kIsWeb || !Platform.isIOS)
          SettingDropdown<String>(
            label: s.launcherIcon,
            value: _iconThemes.any((theme) => theme.name == icon)
                ? icon! as String
                : '',
            options: {
              '': s.likeTheColours,
              for (final theme in _iconThemes)
                theme.name: AppPalette.of(theme).name,
            },
            onChanged: (theme) => ref
                .read(appSettingsProvider.notifier)
                .setValue(AppSetting.launcherIcon, theme),
          ),
        if (mobile)
          SettingsEnumDropdown<AnimatedCovers>(
            label: s.letCoversMove,
            setting: AppSetting.animatedCovers,
            value: animatedCoversProvider,
            options: {
              AnimatedCovers.wifi: s.onWifiOnly,
              AnimatedCovers.always: s.always,
              AnimatedCovers.never: s.never,
            },
          )
        else
          SettingCheckbox(
            setting: AppSetting.desktopAnimatedCovers,
            label: s.letCoversMove,
          ),
        SettingsEnumDropdown<StartPage>(
          label: s.startOn,
          setting: AppSetting.defaultStartPage,
          value: defaultStartPageProvider,
          options: {
            StartPage.home: s.homeSection,
            StartPage.browse: s.homeSettingsBrowse,
          },
        ),
        SettingsEnumDropdown<ItemList>(
          label: s.libraryOpensOn,
          setting: AppSetting.defaultBrowseTab,
          value: defaultBrowseTabProvider,
          options: {
            ItemList.albums: s.albums,
            ItemList.artists: s.artists,
            ItemList.songs: s.songs,
            ItemList.playlists: s.playlists,
            ItemList.genres: s.genres,
          },
        ),
        const SheetDivider(),
        SettingCheckbox(
          setting: AppSetting.artworkAccent,
          label: s.coloursFromCover,
        ),
        SettingCheckbox(
          setting: AppSetting.nowPlayingHalo,
          label: s.glowAroundPlaying,
        ),
        if (mobile)
          SettingCheckbox(
            setting: AppSetting.albumArtTint,
            label: s.tintAlbums,
          ),
        SettingCheckbox(
          setting: AppSetting.ratingsHidden,
          label: s.showMyRatings,
          inverted: true,
        ),
        SettingCheckbox(
          setting: AppSetting.letterRuler,
          label: s.lettersBesideLists,
        ),
      ],
    );
  }
}

/// The palettes, three to a row, each showing its own colours.
class _Palettes extends ConsumerWidget {
  const _Palettes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(colorThemeProvider);
    const options = ColorTheme.pickerOrder;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: Column(
        spacing: 16,
        children: [
          for (var row = 0; row < options.length; row += 3)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                for (final theme in options.skip(row).take(3))
                  Expanded(
                    child: _PaletteTile(
                      palette: AppPalette.of(theme),
                      selected: theme == selected,
                      onTap: () => ref
                          .read(appSettingsProvider.notifier)
                          .setValue(AppSetting.colorTheme, theme.name),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PaletteTile extends StatelessWidget {
  const _PaletteTile({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      button: true,
      selected: selected,
      label: palette.name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 7,
          children: [
            Container(
              height: 92,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? p.text : p.track,
                  width: selected ? 3 : 1,
                  strokeAlign: selected
                      ? BorderSide.strokeAlignOutside
                      : BorderSide.strokeAlignInside,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RondoMark(
                    size: 30,
                    color: palette.text,
                    dot: palette.accent,
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: ColoredBox(
                      color: palette.raised,
                      child: SizedBox(
                        height: 5,
                        width: double.infinity,
                        child: FractionallySizedBox(
                          widthFactor: 0.45,
                          alignment: Alignment.centerLeft,
                          child: ColoredBox(color: palette.text),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              palette.name,
              style: RondoText.caption.copyWith(
                fontWeight: FontWeight.w500,
                color: p.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
