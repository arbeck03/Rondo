import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/recommendations/session_feedback.dart';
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

/// A song of the queue that the queue moved on from.
@immutable
class SongEnd {
  const SongEnd({
    required this.song,
    required this.outcome,
    required this.at,
    required this.position,
  });

  final LibraryItem song;
  final ListenOutcome outcome;
  final DateTime at;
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
  int? _index;
  String? _queueKey;
  Duration _position = Duration.zero;
  var _played = false;
  var _counted = false;

  void reset() {
    _song = null;
    _index = null;
    _queueKey = null;
    _position = Duration.zero;
    _played = false;
    _counted = false;
  }

  /// The skip, if [state] shows the queue leaving a library song early.
  SkipEvent? update(PlaybackState state) {
    final end = track(state);
    if (end == null ||
        end.outcome != ListenOutcome.skipped ||
        end.song.octoExternal) {
      return null;
    }
    return SkipEvent(songId: end.song.id, at: end.at, position: end.position);
  }

  /// How the previous song ended, if [state] shows the queue moving on from
  /// a song that was playing: skipped, or listened to. Going back to an
  /// earlier song in the queue is not a skip. Songs from Octo count too;
  /// [update] leaves them out.
  SongEnd? track(PlaybackState state) {
    final index = state.currentMediaIndex;
    final song = index == null ? null : state.songs.elementAtOrNull(index);
    final key = '${state.album?.id}/${state.sourceId}';
    if (index == null || song == null || song.isRadioStream) {
      reset();
      return null;
    }
    final previous = _song;
    if (previous == null || previous.id != song.id) {
      final movedBack = _index != null && index < _index!;
      final event = previous != null && _queueKey == key
          ? _endOf(previous, movedBack: movedBack)
          : null;
      reset();
      _song = song;
      _index = index;
      _queueKey = key;
      _position = state.position;
      _played = state.status.isPlaying;
      return event;
    }
    _index = index;
    _queueKey = key;
    if (state.status.isPlaying) _played = true;
    _position = state.position;
    if (_position >= ListenTracker.thresholdFor(song)) _counted = true;
    return null;
  }

  SongEnd? _endOf(LibraryItem song, {required bool movedBack}) {
    if (!_played) return null;
    final duration = song.duration;
    final skipped =
        !_counted &&
        _position < ListenTracker.thresholdFor(song) &&
        !(duration > Duration.zero && duration - _position <= endMargin);
    if (skipped && movedBack) return null;
    return SongEnd(
      song: song,
      outcome: skipped ? ListenOutcome.skipped : ListenOutcome.listened,
      at: _clock(),
      position: _position,
    );
  }
}
