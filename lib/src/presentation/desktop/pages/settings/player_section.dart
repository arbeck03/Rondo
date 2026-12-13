import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';

/// `D-SetPlayer`: playback, Stage view and lyrics. The audio output comes
/// with the casting milestone.
class PlayerSection extends ConsumerWidget {
  const PlayerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.read(appSettingsProvider.notifier);
    final size = ref.watch(lyricsTextSizeProvider).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          label: s.playback,
          children: [
            DeskSettingSwitch(
              setting: AppSetting.infinitePlayback,
              title: s.infinitePlayback,
              subtitle: s.infinitePlaybackHint,
            ),
            DeskSettingSwitch(
              setting: AppSetting.smartRecommendations,
              title: s.learnFromListening,
              subtitle: s.learnFromListeningHint,
            ),
            DeskEnumSetting<VolumeNormalization>(
              title: s.volumeNormalization,
              subtitle: s.volumeNormalizationHint,
              setting: AppSetting.volumeNormalization,
              value: volumeNormalizationProvider,
              options: {
                VolumeNormalization.off: s.off,
                VolumeNormalization.track: s.perSong,
                VolumeNormalization.album: s.perAlbum,
              },
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.stageView,
          children: [
            DeskEnumSetting<KeepScreenOn>(
              title: s.keepScreenOn,
              setting: AppSetting.keepScreenOn,
              value: keepScreenOnProvider,
              options: {
                KeepScreenOn.never: s.never,
                KeepScreenOn.charging: s.whileCharging,
                KeepScreenOn.always: s.always,
              },
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.lyrics,
          children: [
            DeskSettingsRow(
              title: s.lyricsAlignment,
              trailing: DeskSegmented<LyricsAlignment>(
                height: 28,
                value: ref.watch(lyricsAlignmentProvider),
                segments: {
                  LyricsAlignment.left: s.alignLeft,
                  LyricsAlignment.center: s.alignCentre,
                  LyricsAlignment.right: s.alignRight,
                },
                onChanged: (value) =>
                    settings.setValue(AppSetting.lyricsAlignment, value.name),
              ),
            ),
            DeskSettingsRow(
              title: s.lyricsTextSize,
              trailing: DeskChoice<int>(
                label: s.lyricsTextSize,
                value: size,
                options: {
                  for (
                    var value = lyricsTextSizeMin.round();
                    value <= lyricsTextSizeMax;
                    value += 10
                  )
                    value: '$value%',
                },
                onChanged: (value) => settings.setNumber(
                  AppSetting.lyricsTextSize,
                  value.toDouble(),
                ),
              ),
            ),
            DeskSettingSwitch(
              setting: AppSetting.lrclibLyrics,
              title: s.findLyricsOnLrclib,
              subtitle: s.findLyricsOnLrclibHint,
            ),
          ],
        ),
      ],
    );
  }
}
