import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';

/// What Drift is called while it plays from [start].
String driftName(S s, DriftStart start) => switch (start) {
  DriftStart.calm => s.driftCalm,
  DriftStart.loud => s.driftLoud,
  DriftStart.forgotten => s.driftForgotten,
  DriftStart.neverPlayed => s.driftNeverPlayed,
  DriftStart.song => s.driftASong,
  DriftStart.artist => s.driftAnArtist,
  DriftStart.everything => s.driftEverything,
};

/// [reason] as a short line. Always a fact the engine found.
String driftReasonText(S s, DriftReason reason, {required DateTime now}) {
  final name = reason.name ?? '';
  final other = reason.other ?? '';
  switch (reason.kind) {
    case DriftReasonKind.sound:
      return s.driftWhySound(name);
    case DriftReasonKind.together:
      return s.driftWhyTogether(name);
    case DriftReasonKind.artistTogether:
      return s.driftWhyArtistTogether(name, other);
    case DriftReasonKind.similarArtist:
      return s.driftWhySimilarArtist(name, other);
    case DriftReasonKind.sameArtist:
      return s.driftWhySameArtist(name);
    case DriftReasonKind.genre:
      return s.driftWhyGenre(other, name);
    case DriftReasonKind.loved:
      return s.driftWhyLoved;
    case DriftReasonKind.played:
      return s.driftWhyPlayed(reason.count);
    case DriftReasonKind.rarelySkipped:
      return s.driftWhyRarelySkipped(name);
    case DriftReasonKind.artistPlayed:
      return s.driftWhyArtistPlayed(name);
    case DriftReasonKind.soundTaste:
      return s.driftWhySoundTaste;
    case DriftReasonKind.notHeardSince:
      final at = reason.at ?? now;
      final months = (now.year - at.year) * 12 + now.month - at.month;
      return s.driftWhyNotSince(
        DateFormat(months > 11 ? 'MMMM yyyy' : 'MMMM', 'en_US').format(at),
      );
    case DriftReasonKind.neverPlayed:
      return s.driftWhyNeverPlayed;
    case DriftReasonKind.calm:
      return s.driftWhyCalm;
    case DriftReasonKind.loud:
      return s.driftWhyLoud;
    case DriftReasonKind.startSong:
      return s.driftWhyStart;
  }
}
