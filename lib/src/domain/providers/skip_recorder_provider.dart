import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/recommendations/skip_detector.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';

/// Records skipped songs for recommendations; listened to for the app's
/// lifetime.
final skipRecorderProvider = Provider<SkipDetector>((ref) {
  final detector = SkipDetector();
  ref.listen<PlaybackState>(playbackProvider, (_, next) {
    final skip = detector.update(next);
    if (skip == null) return;
    debugPrint('[Recommendations] skipped ${skip.songId} at ${skip.position}');
    unawaited(
      ref
          .read(songSkipsDatabaseProvider)
          .add(songId: skip.songId, at: skip.at, position: skip.position)
          .catchError((Object error) {
            debugPrint('[Recommendations] saving skip failed: $error');
          }),
    );
  });
  return detector;
});
