import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// `D-SetInterface`: navigation, the nine colour schemes and the look.
class InterfaceSection extends ConsumerWidget {
  const InterfaceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          label: s.navigation,
          children: [
            DeskEnumSetting<StartPage>(
              title: s.defaultStartPage,
              setting: AppSetting.defaultStartPage,
              value: defaultStartPageProvider,
              options: {
                StartPage.home: s.tabHome,
                StartPage.browse: s.tabBrowse,
              },
            ),
            DeskEnumSetting<ItemList>(
              title: s.defaultBrowseTab,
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
        settingsGroupGap,
        SettingsLabel(s.colourScheme),
        const _SchemeGrid(),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.look,
          children: [
            DeskEnumSetting<AppFont>(
              title: s.appFont,
              setting: AppSetting.appFont,
              value: appFontProvider,
              options: const {
                AppFont.manrope: 'Manrope',
                AppFont.inter: 'Inter',
                AppFont.onest: 'Onest',
              },
            ),
            DeskSettingSwitch(
              setting: AppSetting.artworkAccent,
              title: s.matchButtonColours,
            ),
            DeskSettingSwitch(
              setting: AppSetting.ratingsHidden,
              title: s.hideSongRatings,
            ),
            DeskSettingSwitch(
              setting: AppSetting.albumArtTint,
              title: s.tintAlbumPages,
            ),
          ],
        ),
      ],
    );
  }
}

/// Three columns of 72 px tiles, each in its own scheme's colours.
class _SchemeGrid extends ConsumerWidget {
  const _SchemeGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(colorThemeProvider);
    // The board's order: the default scheme first, then the rest.
    final options = [
      ColorTheme.blackIce,
      for (final option in ColorTheme.values)
        if (option != ColorTheme.blackIce) option,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 20) / 3;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final option in options)
              SizedBox(
                width: width,
                child: _SchemeTile(
                  scheme: AppPalette.of(option),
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
      radius: 14,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: scheme.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? palette.accent
                : hovered
                ? palette.muted
                : palette.raised,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          spacing: 12,
          children: [
            RondoMark(size: 24, color: scheme.accent),
            Expanded(
              child: Text(
                scheme.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.chip.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
