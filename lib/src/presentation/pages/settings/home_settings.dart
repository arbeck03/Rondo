import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';

class HomeSettings extends ConsumerWidget {
  const HomeSettings({super.key});

  static const Map<PinLongevity, String> _pinLongevityLabels = {
    PinLongevity.days7: '7 days',
    PinLongevity.days14: '14 days',
    PinLongevity.days30: '30 days',
    PinLongevity.infinite: 'Infinite',
  };

  /// The rows of the Home page, in their order there; each switch shows
  /// the row when on.
  static const _rows = [
    (AppSetting.recentlyAddedHidden, 'Recently added'),
    (AppSetting.recentReleasesHidden, 'Recent releases'),
    (AppSetting.generatedPlaylistsDisabled, 'Made for you'),
    (AppSetting.recentlyPlayedHidden, 'Recently played'),
    (AppSetting.favouritesHidden, 'Favourites'),
    (AppSetting.homePlaylistsHidden, 'Playlists'),
    (AppSetting.frequentlyPlayedHidden, 'Frequently played'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      const GroupLabel('Show on Home'),
      for (final (setting, label) in _rows)
        SettingCheckbox(setting: setting, label: label, inverted: true),
      const GroupLabel('Recent releases'),
      const SettingNote(
        'Albums ordered by release year, so new music stays visible '
        'when older albums are added to the library.',
      ),
      const SettingCheckbox(
        setting: AppSetting.recentReleasesTinted,
        label: 'Colour cards from cover art',
      ),
      const GroupLabel('Pins'),
      const SettingCheckbox(
        setting: AppSetting.pinsEnabled,
        label: 'Enable pins',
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
