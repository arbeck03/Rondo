import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/volume_provider.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

mixin _VolumeLevel<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  DeviceVolumeNotifier get _volume => ref.read(deviceVolumeProvider.notifier);

  VolumeState _watchVolume() => ref.watch(deviceVolumeProvider);

  void _setLevel(double value, {bool settle = true}) =>
      unawaited(_volume.setLevel(value, settle: settle));

  void _toggleMute() => unawaited(_volume.toggleMute());

  IconData _iconFor(VolumeState volume) {
    if (volume.isSilent) return Icons.volume_off_rounded;
    if (volume.effectiveLevel < 0.34) return Icons.volume_mute_rounded;
    if (volume.effectiveLevel < 0.67) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }
}

class DeviceVolumeSlider extends ConsumerStatefulWidget {
  const DeviceVolumeSlider({this.padding = EdgeInsets.zero, super.key});

  final EdgeInsets padding;

  @override
  ConsumerState<DeviceVolumeSlider> createState() => _DeviceVolumeSliderState();
}

class _DeviceVolumeSliderState extends ConsumerState<DeviceVolumeSlider>
    with _VolumeLevel {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final volume = _watchVolume();
    final tint = theme.colorScheme.primary;

    return Padding(
      padding: widget.padding,
      child: Row(
        children: [
          HoverIconButton(
            onPressed: _toggleMute,
            tooltip: volume.isSilent ? 'Unmute' : 'Mute',
            iconSize: 20,
            color: theme.colorScheme.onSurface,
            icon: Icon(_iconFor(volume)),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: tint,
                inactiveTrackColor: tint.withValues(alpha: 0.25),
                thumbColor: tint,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                value: volume.effectiveLevel,
                onChanged: (value) => _setLevel(value, settle: false),
                onChangeEnd: _setLevel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
