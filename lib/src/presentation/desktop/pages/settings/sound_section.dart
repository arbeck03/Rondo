import 'dart:async';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:jplayer/src/presentation/desktop/system/audio_output.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Playback, lyrics and the full window player.
class SoundSection extends ConsumerWidget {
  const SoundSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.read(appSettingsProvider.notifier);
    final outputs = ref.watch(audioOutputProvider);
    final size = ref.watch(lyricsTextSizeProvider);
    const span = lyricsTextSizeMax - lyricsTextSizeMin;
    String nameOf(String device) => device == AudioDevice.auto().name
        ? s.automaticOutput
        : audioOutputName(
            outputs.devices.firstWhere((d) => d.name == device),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          children: [
            DeskSettingsRow(
              title: s.playThrough,
              subtitle: s.playThroughHint,
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: DeskChoice<String>(
                  label: s.playThrough,
                  value: outputs.current.name,
                  options: {
                    for (final device in outputs.devices)
                      device.name: nameOf(device.name),
                  },
                  onChanged: (name) => unawaited(
                    ref
                        .read(audioOutputProvider.notifier)
                        .select(
                          outputs.devices.firstWhere((d) => d.name == name),
                        ),
                  ),
                ),
              ),
            ),
            DeskSegmentSetting<VolumeNormalization>(
              title: s.evenOutVolume,
              subtitle: s.evenOutVolumeHint,
              setting: AppSetting.volumeNormalization,
              value: volumeNormalizationProvider,
              options: {
                VolumeNormalization.off: s.off,
                VolumeNormalization.track: s.perSong,
                VolumeNormalization.album: s.perAlbum,
              },
            ),
            DeskSettingSwitch(
              setting: AppSetting.infinitePlayback,
              title: s.infinitePlayback,
              subtitle: s.infinitePlaybackHint,
            ),
            DeskSettingSwitch(
              setting: AppSetting.smartRecommendations,
              title: s.learnFromWhatIPlay,
              subtitle: s.learnFromWhatIPlayHint,
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.lyrics,
          children: [
            DeskSegmentSetting<LyricsAlignment>(
              title: s.alignment,
              setting: AppSetting.lyricsAlignment,
              value: lyricsAlignmentProvider,
              options: {
                LyricsAlignment.left: s.alignLeft,
                LyricsAlignment.center: s.alignCentre,
                LyricsAlignment.right: s.alignRight,
              },
            ),
            DeskSettingsRow(
              title: s.textSize,
              trailing: SizedBox(
                width: 260,
                child: Row(
                  spacing: 14,
                  children: [
                    Expanded(
                      child: DeskSlider(
                        value: ((size - lyricsTextSizeMin) / span).clamp(0, 1),
                        label: s.lyricsTextSize,
                        semanticValue: (value) =>
                            '${(lyricsTextSizeMin + value * span).round()}%',
                        step: 10 / span,
                        onChanged: (value) => settings.setNumber(
                          AppSetting.lyricsTextSize,
                          // In steps of ten, as on the phone.
                          (lyricsTextSizeMin + value * span) ~/ 10 * 10.0 +
                              ((lyricsTextSizeMin + value * span) % 10 >= 5
                                  ? 10
                                  : 0),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 42,
                      child: Text(
                        '${size.round()}%',
                        textAlign: TextAlign.right,
                        style: DeskText.menu.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppPalette.from(context).text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            DeskSettingSwitch(
              setting: AppSetting.lrclibLyrics,
              title: s.findMissingLyrics,
              subtitle: s.findMissingLyricsHint,
            ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.fullWindowPlayer,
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
      ],
    );
  }
}
