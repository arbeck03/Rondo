import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The computer's audio outputs and the one Rondo plays through.
class AudioOutputState {
  const AudioOutputState({required this.devices, required this.current});

  /// The automatic output first, then the system's outputs.
  final List<AudioDevice> devices;
  final AudioDevice current;

  bool get automatic => current.name == AudioDevice.auto().name;
}

/// Plays through the output chosen in Play on › This computer, remembered
/// by its name so it comes back after a restart while it is plugged in.
class AudioOutputNotifier extends StateNotifier<AudioOutputState> {
  AudioOutputNotifier() : super(_read()) {
    _subscription = MediaKitAudioOutput.changes.listen((_) => _sync());
    unawaited(_restore());
  }

  static const _key = 'desktop.audioOutput';

  late final StreamSubscription<void> _subscription;
  String? _wanted;

  static AudioOutputState _read() => AudioOutputState(
    devices: MediaKitAudioOutput.devices,
    current: MediaKitAudioOutput.device,
  );

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    _wanted = prefs.getString(_key);
    _sync();
  }

  void _sync() {
    final wanted = _wanted;
    if (wanted != null &&
        MediaKitAudioOutput.device.name != wanted &&
        MediaKitAudioOutput.devices.any((device) => device.name == wanted)) {
      unawaited(
        MediaKitAudioOutput.select(
          MediaKitAudioOutput.devices.firstWhere((d) => d.name == wanted),
        ),
      );
    }
    if (mounted) state = _read();
  }

  Future<void> select(AudioDevice device) async {
    final automatic = device.name == AudioDevice.auto().name;
    _wanted = automatic ? null : device.name;
    final prefs = await SharedPreferences.getInstance();
    if (automatic) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, device.name);
    }
    await MediaKitAudioOutput.select(device);
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

final audioOutputProvider =
    StateNotifierProvider<AudioOutputNotifier, AudioOutputState>(
      (ref) => AudioOutputNotifier(),
    );

/// A readable name for an output: mpv's description, else its name.
String audioOutputName(AudioDevice device) =>
    device.description.isNotEmpty ? device.description : device.name;
