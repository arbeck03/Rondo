import 'dart:io' show Platform;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

Future<void> playWithSession(AudioPlayer player) async {
  if (!kIsWeb && Platform.isIOS) {
    // Re-assert the music playback audio session on iOS so video_player
    // (animated covers / previews) or a prior interruption cannot leave
    // AVAudioSession muted or deactivated while AVPlayer starts advancing.
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      await session.setActive(true);
    } on MissingPluginException {
      // Not available in unit tests.
    } on Object catch (error) {
      debugPrint('[Session] iOS audio session activation failed: $error');
    }
  }
  try {
    await player.play();
  } on Object catch (error) {
    debugPrint('[Session] play refused by the audio session: $error');
    await player.pause();
  }
}
