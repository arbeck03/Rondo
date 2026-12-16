import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// How a song in the queue ended.
enum ListenOutcome {
  /// Left before it counted as a listen.
  skipped,

  /// Played until it counted, or to its end.
  listened,
}

/// One song's outcome in the current listening session.
@immutable
class SessionEvent {
  const SessionEvent({
    required this.song,
    required this.outcome,
    required this.at,
    this.suggested = false,
  });

  final LibraryItem song;
  final ListenOutcome outcome;
  final DateTime at;

  /// Rondo chose the song (Infinite Play), rather than the user.
  final bool suggested;
}

/// What happened to the songs of the current listening session, for
/// steering Infinite Play while it lasts. Nothing of it is stored: a skip
/// here only says "not now", and the session ends after [sessionGap] without
/// an event.
class SessionFeedback {
  SessionFeedback({
    DateTime Function()? clock,
    this.sessionGap = const Duration(minutes: 30),
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final Duration sessionGap;
  final List<SessionEvent> _events = [];

  /// The events of the session going on now, oldest first.
  List<SessionEvent> get events {
    _expire();
    return List.unmodifiable(_events);
  }

  bool get isEmpty => events.isEmpty;

  void add(SessionEvent event) {
    _expire();
    _events.add(event);
  }

  void clear() => _events.clear();

  void _expire() {
    if (_events.isEmpty) return;
    if (_clock().difference(_events.last.at) > sessionGap) _events.clear();
  }

  /// Ids of the songs skipped in this session.
  Set<String> get skippedIds => {
    for (final event in events)
      if (event.outcome == ListenOutcome.skipped) event.song.id,
  };
}

/// Session multipliers worked out from [SessionFeedback] for one top-up:
/// per main artist and per genre family (as names, so this needs no
/// library).
@immutable
class SessionSteer {
  const SessionSteer({this.artists = const {}, this.families = const {}});

  /// Builds the multipliers. [artistOf] and [familyOf] name a song's main
  /// artist key and genre family.
  factory SessionSteer.from(
    SessionFeedback feedback, {
    required String? Function(LibraryItem song) artistOf,
    required String? Function(LibraryItem song) familyOf,
  }) {
    final artistSkips = <String, double>{};
    final artistListens = <String, double>{};
    final familySkips = <String, double>{};
    for (final event in feedback.events) {
      // Skipping a song Rondo chose says more than skipping one of the
      // user's own queue.
      final weight = event.suggested ? 1.0 : 0.5;
      final artist = artistOf(event.song);
      final family = familyOf(event.song);
      switch (event.outcome) {
        case ListenOutcome.skipped:
          if (artist != null) {
            artistSkips[artist] = (artistSkips[artist] ?? 0) + weight;
          }
          if (family != null) {
            familySkips[family] = (familySkips[family] ?? 0) + weight;
          }
        case ListenOutcome.listened:
          if (artist != null && event.suggested) {
            artistListens[artist] = (artistListens[artist] ?? 0) + 1;
          }
      }
    }
    return SessionSteer(
      artists: {
        for (final artist in {...artistSkips.keys, ...artistListens.keys})
          artist:
              math.max(
                0.15,
                math.pow(0.5, artistSkips[artist] ?? 0).toDouble(),
              ) *
              math.min(1.3, 1 + 0.1 * (artistListens[artist] ?? 0)),
      },
      families: {
        // One skip can be about the song; a second in the same family is
        // about the style.
        for (final MapEntry(key: family, value: skips) in familySkips.entries)
          if (skips > 1)
            family: math.max(0.4, math.pow(0.75, skips - 1).toDouble()),
      },
    );
  }

  static const none = SessionSteer();

  final Map<String, double> artists;
  final Map<String, double> families;

  bool get isEmpty => artists.isEmpty && families.isEmpty;

  double of({String? artist, String? family}) =>
      (artist == null ? 1.0 : artists[artist] ?? 1.0) *
      (family == null ? 1.0 : families[family] ?? 1.0);
}
