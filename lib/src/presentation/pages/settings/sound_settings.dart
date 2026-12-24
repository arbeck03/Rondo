import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';

/// `Sound`.
class SoundSettings extends ConsumerWidget {
  const SoundSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final side = lyricsSideLabel(s, ref.watch(lyricsAlignmentProvider));
    final size = ref.watch(lyricsTextSizeProvider).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingSegments<VolumeNormalization>(
          label: s.evenOutVolume,
          setting: AppSetting.volumeNormalization,
          value: volumeNormalizationProvider,
          options: {
            VolumeNormalization.off: s.off,
            VolumeNormalization.track: s.loudPerSong,
            VolumeNormalization.album: s.loudPerAlbum,
          },
        ),
        SettingNote(s.evenOutNote),
        SettingCheckbox(
          setting: AppSetting.infinitePlayback,
          label: s.infinitePlayback,
          note: s.infinitePlaybackText,
        ),
        SettingCheckbox(
          setting: AppSetting.smartRecommendations,
          label: s.learnFromListening,
          note: s.learnFromListeningText,
        ),
        const SheetDivider(),
        SettingsTile(
          title: s.yourTaste,
          onTap: () => context.pushNamed(Routes.tasteProfile.name),
        ),
        SettingsTile(
          title: s.lyricsSettings,
          value: '$side, $size%',
          onTap: () => unawaited(showLyricsSettings(context)),
        ),
        SettingsEnumDropdown<KeepScreenOn>(
          label: s.keepScreenOn,
          setting: AppSetting.keepScreenOn,
          value: keepScreenOnProvider,
          options: {
            KeepScreenOn.never: s.never,
            KeepScreenOn.charging: s.whileCharging,
            KeepScreenOn.always: s.always,
          },
        ),
        SettingsEnumDropdown<AnimationSpeed>(
          label: s.landscapeMotion,
          setting: AppSetting.animationSpeed,
          value: animationSpeedProvider,
          options: {
            AnimationSpeed.none: s.motionNone,
            AnimationSpeed.slow: s.motionSlow,
            AnimationSpeed.medium: s.motionMedium,
            AnimationSpeed.fast: s.motionFast,
          },
        ),
      ],
    );
  }
}

String lyricsSideLabel(S s, LyricsAlignment side) => switch (side) {
  LyricsAlignment.left => s.sideLeft,
  LyricsAlignment.center => s.sideMiddle,
  LyricsAlignment.right => s.sideRight,
};

/// How lyrics look, and where missing ones come from.
Future<void> showLyricsSettings(BuildContext context) => showRondoSheet<void>(
  context,
  builder: (_) => const _LyricsSheet(),
);

class _LyricsSheet extends StatelessWidget {
  const _LyricsSheet();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(s.lyricsSettings),
            SettingSegments<LyricsAlignment>(
              label: s.lyricsSide,
              setting: AppSetting.lyricsAlignment,
              value: lyricsAlignmentProvider,
              options: {
                for (final side in LyricsAlignment.values)
                  side: lyricsSideLabel(s, side),
              },
            ),
            const SizedBox(height: 8),
            SettingSlider(
              label: s.lyricsSize,
              setting: AppSetting.lyricsTextSize,
              value: lyricsTextSizeProvider,
              min: lyricsTextSizeMin,
              max: lyricsTextSizeMax,
              step: 10,
              suffix: '%',
            ),
            SettingSegments<LyricsBlur>(
              label: s.lyricsOtherLines,
              setting: AppSetting.lyricsBlur,
              value: lyricsBlurProvider,
              options: {
                LyricsBlur.off: s.blurOff,
                LyricsBlur.medium: s.blurMedium,
                LyricsBlur.hard: s.blurHard,
              },
            ),
            const SizedBox(height: 8),
            SettingCheckbox(
              setting: AppSetting.lrclibLyrics,
              label: s.findMissingLyrics,
              note: s.asksLrclib,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
