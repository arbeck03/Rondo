import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/line_slider.dart';

/// The volume of the device that plays now: mute, a line and the number.
class DeviceVolumeSlider extends ConsumerWidget {
  const DeviceVolumeSlider({
    this.padding = EdgeInsets.zero,
    this.leading,
    this.trailing,
    super.key,
  });

  final EdgeInsets padding;

  /// In place of the mute button.
  final Widget? leading;

  /// In place of the number.
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final volume = ref.watch(deviceVolumeProvider);
    final notifier = ref.read(deviceVolumeProvider.notifier);
    return Padding(
      padding: padding,
      child: Row(
        children: [
          leading ??
              RondoIconButton(
                icon: volume.isSilent ? RondoIcons.minus : RondoIcons.volume,
                size: 20,
                label: volume.isSilent ? s.unmute : s.mute,
                color: p.muted,
                onPressed: () => unawaited(notifier.toggleMute()),
              ),
          Expanded(
            child: SizedBox(
              height: 48,
              child: LineSlider(
                value: volume.effectiveLevel,
                semanticLabel: s.volume,
                onChanged: (value) =>
                    unawaited(notifier.setLevel(value, settle: false)),
                onChangeEnd: (value) => unawaited(notifier.setLevel(value)),
              ),
            ),
          ),
          trailing ??
              ExcludeSemantics(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 48),
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${(volume.effectiveLevel * 100).round()}',
                    style: RondoText.caption.copyWith(
                      fontSize: 14,
                      color: p.muted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
