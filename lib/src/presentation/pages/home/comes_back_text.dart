import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/history/comes_back.dart';

String _month(DateTime date, DateTime now) {
  final months = (now.year - date.year) * 12 + now.month - date.month;
  // Eleven, so "June" is never last year's while it is June.
  return DateFormat(months > 11 ? 'MMMM yyyy' : 'MMMM', 'en_US').format(date);
}

/// The reason of [entry] as a title: "Not since June". [short] is the one on
/// Home, where nothing explains it.
String comeBackTitle(S s, ComeBack entry, {bool short = false, DateTime? now}) {
  final today = now ?? DateTime.now();
  final date = entry.date ?? today;
  switch (entry.kind) {
    case ComeBackKind.yearAgo:
      final years = entry.year ?? 1;
      final sameDay = date.day == today.day && date.month == today.month;
      return switch ((years == 1, sameDay)) {
        (true, true) => s.yearAgoToday,
        (true, false) => s.yearAgoThisWeek,
        (false, true) => s.yearsAgoToday(years),
        (false, false) => s.yearsAgoThisWeek(years),
      };
    case ComeBackKind.burst:
      final month = _month(date, today);
      return short
          ? s.burstShort(entry.count, month)
          : s.burstLong(entry.count, month);
    case ComeBackKind.notSince:
      return s.notSince(_month(date, today));
    case ComeBackKind.season:
      return switch (entry.season) {
        Season.spring => s.alwaysInSpring,
        Season.summer => s.alwaysInSummer,
        Season.autumn => s.alwaysInAutumn,
        _ => s.alwaysInWinter,
      };
    case ComeBackKind.unfinished:
      return s.neverFinished;
    case ComeBackKind.goesWith:
      return s.goesWithToday;
  }
}

/// The fact behind the reason: "14 plays before that".
String comeBackDetail(S s, ComeBack entry) {
  final date = entry.date;
  switch (entry.kind) {
    case ComeBackKind.yearAgo:
      if (entry.count == 2 && date != null && date.hour >= 18) {
        return s.playedTwiceThatEvening;
      }
      if (entry.count >= 2) return s.playedTimesThatDay(entry.count);
      return date == null
          ? ''
          : s.playedItOn(DateFormat('d MMMM y', 'en_US').format(date));
    case ComeBackKind.burst:
      return s.burstNote;
    case ComeBackKind.notSince:
      return s.playsBeforeThat(entry.count);
    case ComeBackKind.season:
      return switch (entry.season) {
        Season.spring => s.springsSoFar(entry.count),
        Season.summer => s.summersSoFar(entry.count),
        Season.autumn => s.autumnsSoFar(entry.count),
        _ => s.wintersSoFar(entry.count),
      };
    case ComeBackKind.unfinished:
      return s.stoppedAtSong(entry.count);
    case ComeBackKind.goesWith:
      if (entry.genre case final genre?) return s.alsoGenre(genre);
      final years = entry.yearsEarlier ?? 0;
      return years > 0
          ? s.sameArtistEarlier(years)
          : years < 0
          ? s.sameArtistLater(-years)
          : s.sameArtist;
  }
}
