import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/recommendations/session_feedback.dart';
import 'package:jplayer/src/core/recommendations/skip_detector.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/drift_provider.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';

/// Records skipped songs for recommendations, and how each song of the
/// current session ended for Infinite Play's steering; listened to for the
/// app's lifetime.
final skipRecorderProvider = Provider<SkipDetector>((ref) {
  final detector = SkipDetector();
  ref.listen<PlaybackState>(playbackProvider, (_, next) {
    final end = detector.track(next);
    if (end == null) return;
    ref
        .read(sessionFeedbackProvider)
        .add(
          SessionEvent(
            song: end.song,
            outcome: end.outcome,
            at: end.at,
            suggested:
                ref.read(infinitePlayProvider).contains(end.song.id) ||
                ref.read(driftProvider).chose(end.song.id),
          ),
        );
    if (end.outcome == ListenOutcome.skipped) {
      unawaited(ref.read(driftProvider.notifier).onSkipped());
    }
    if (end.outcome != ListenOutcome.skipped || end.song.octoExternal) return;
    if (!ref.read(settingProvider(AppSetting.keepJournal))) return;
    debugPrint('[Recommendations] skipped ${end.song.id} at ${end.position}');
    unawaited(
      ref
          .read(songSkipsDatabaseProvider)
          .add(songId: end.song.id, at: end.at, position: end.position)
          .catchError((Object error) {
            debugPrint('[Recommendations] saving skip failed: $error');
          }),
    );
  });
  return detector;
});
