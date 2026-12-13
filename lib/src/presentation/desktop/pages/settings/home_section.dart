import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';

/// `D-SetHome`: which rows Home shows, and pins.
class HomeSection extends ConsumerWidget {
  const HomeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          label: s.rows,
          children: [
            DeskSettingSwitch(
              setting: AppSetting.recentlyAddedHidden,
              title: s.hideRecentlyAdded,
            ),
            DeskSettingSwitch(
              setting: AppSetting.recentReleasesHidden,
              title: s.hideRecentReleases,
              subtitle: s.recentReleasesHint,
            ),
            DeskSettingSwitch(
              setting: AppSetting.generatedPlaylistsDisabled,
              title: s.disableGeneratedPlaylists,
            ),
            DeskSettingSwitch(
              setting: AppSetting.recentlyPlayedHidden,
              title: s.hideRecentlyPlayed,
            ),
            DeskSettingSwitch(
              setting: AppSetting.frequentlyPlayedHidden,
              title: s.hideFrequentlyPlayed,
            ),
            DeskSettingSwitch(
              setting: AppSetting.favouritesHidden,
              title: s.hideFavourites,
            ),
            DeskSettingSwitch(
              setting: AppSetting.homePlaylistsHidden,
              title: s.hidePlaylists,
            ),
          ],
        ),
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
