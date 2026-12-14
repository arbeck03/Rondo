import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/scrobbling/listen_tracker.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// A song left before it counted as a listen.
@immutable
class SkipEvent {
  const SkipEvent({
    required this.songId,
    required this.at,
    required this.position,
  });

  final String songId;
  final DateTime at;

  /// How far into the song it was left.
  final Duration position;
}

/// Notices skips from playback states: the queue moves on to another song
/// while the current one was playing and had not yet counted as a listen
/// (half the song or 4 minutes, as for scrobbling), and was not near its
/// end. Starting a different album or playlist is not a skip.
class SkipDetector {
  SkipDetector({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  /// Leaving this close to the end is the song finishing, not a skip.
  static const endMargin = Duration(seconds: 10);

  final DateTime Function() _clock;

  LibraryItem? _song;
  String? _queueKey;
  Duration _position = Duration.zero;
  var _played = false;
  var _counted = false;

  void reset() {
    _song = null;
    _queueKey = null;
    _position = Duration.zero;
    _played = false;
    _counted = false;
  }

  SkipEvent? update(PlaybackState state) {
    final index = state.currentMediaIndex;
    final song = index == null ? null : state.songs.elementAtOrNull(index);
    final key = '${state.album?.id}/${state.sourceId}';
    if (song == null || song.isRadioStream || song.octoExternal) {
      reset();
      return null;
    }
    final previous = _song;
    if (previous == null || previous.id != song.id) {
      final event = previous != null && _queueKey == key
          ? _skipOf(previous)
          : null;
      reset();
      _song = song;
      _queueKey = key;
      _position = state.position;
      _played = state.status.isPlaying;
      return event;
    }
    _queueKey = key;
    if (state.status.isPlaying) _played = true;
    _position = state.position;
    if (_position >= ListenTracker.thresholdFor(song)) _counted = true;
    return null;
  }

  SkipEvent? _skipOf(LibraryItem song) {
    if (!_played || _counted) return null;
    if (_position >= ListenTracker.thresholdFor(song)) return null;
    final duration = song.duration;
    if (duration > Duration.zero && duration - _position <= endMargin) {
      return null;
    }
    return SkipEvent(songId: song.id, at: _clock(), position: _position);
  }
}
