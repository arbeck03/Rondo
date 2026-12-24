import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/presentation/design/design.dart';

/// What the ring is called while it plays [start].
String driftName(S s, DriftStart start) => switch (start) {
  DriftStart.calm => s.driftCalm,
  DriftStart.loud => s.driftLoud,
  DriftStart.forgotten => s.driftForgotten,
  DriftStart.neverPlayed => s.driftNeverPlayed,
  _ => s.drift,
};

/// Its name in the row "Start from".
String driftStartName(S s, DriftStart start) => switch (start) {
  DriftStart.everything => s.driftEverything,
  DriftStart.song => s.driftASong,
  DriftStart.artist => s.driftAnArtist,
  _ => driftName(s, start),
};

/// [reason] in words, with the fact behind it.
({RondoIcons icon, String title, String? note}) driftReasonText(
  S s,
  DriftReason reason, {
  required DateTime now,
}) {
  final name = reason.name ?? '';
  final other = reason.other ?? '';
  final artist = other.isEmpty ? null : other;
  switch (reason.kind) {
    case DriftReasonKind.sound:
      return (
        icon: RondoIcons.volume,
        title: s.driftWhySound(name),
        note: artist,
      );
    case DriftReasonKind.together:
      return (
        icon: RondoIcons.clock,
        title: s.driftWhyTogether(name),
        note: artist,
      );
    case DriftReasonKind.artistTogether:
      return (
        icon: RondoIcons.group,
        title: s.driftWhyArtistTogether(name, other),
        note: null,
      );
    case DriftReasonKind.similarArtist:
      return (
        icon: RondoIcons.group,
        title: s.driftWhySimilarArtist(name, other),
        note: s.driftWhySimilarArtistNote,
      );
    case DriftReasonKind.sameArtist:
      return (
        icon: RondoIcons.user,
        title: s.driftWhySameArtist(name),
        note: null,
      );
    case DriftReasonKind.genre:
      return (
        icon: RondoIcons.tag,
        title: s.driftWhyGenre(other, name),
        note: null,
      );
    case DriftReasonKind.loved:
      return (icon: RondoIcons.heart, title: s.driftWhyLoved, note: null);
    case DriftReasonKind.played:
      return (
        icon: RondoIcons.repeat,
        title: s.driftWhyPlayed(reason.count),
        note: null,
      );
    case DriftReasonKind.rarelySkipped:
      return (
        icon: RondoIcons.heart,
        title: s.driftWhyRarelySkipped(name),
        note: s.driftWhySkipsInPlays(reason.count, reason.total),
      );
    case DriftReasonKind.artistPlayed:
      return (
        icon: RondoIcons.heart,
        title: s.driftWhyArtistPlayed(name),
        note: s.driftWhyArtistPlays(reason.count),
      );
    case DriftReasonKind.soundTaste:
      return (icon: RondoIcons.volume, title: s.driftWhySoundTaste, note: null);
    case DriftReasonKind.notHeardSince:
      final at = reason.at ?? now;
      final months = (now.year - at.year) * 12 + now.month - at.month;
      return (
        icon: RondoIcons.clock,
        title: s.driftWhyNotSince(
          DateFormat(months > 11 ? 'MMMM yyyy' : 'MMMM', 'en_US').format(at),
        ),
        note: null,
      );
    case DriftReasonKind.neverPlayed:
      return (icon: RondoIcons.star, title: s.driftWhyNeverPlayed, note: null);
    case DriftReasonKind.calm:
      return (icon: RondoIcons.moon, title: s.driftWhyCalm, note: null);
    case DriftReasonKind.loud:
      return (icon: RondoIcons.volume, title: s.driftWhyLoud, note: null);
    case DriftReasonKind.startSong:
      return (icon: RondoIcons.disc, title: s.driftWhyStart, note: null);
  }
}
