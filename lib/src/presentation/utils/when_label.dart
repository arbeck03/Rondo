import 'package:intl/intl.dart' show DateFormat;
import 'package:jplayer/generated/l10n.dart';

/// When something happened, to follow a verb: "today", "on Sunday", "in
/// November", "in 2023".
String whenLabel(S s, DateTime date, {DateTime? now}) {
  final day = date.toLocal();
  final today = (now ?? DateTime.now()).toLocal();
  // Counted in UTC, where every day has 24 hours.
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
  if (days <= 0) return s.today;
  if (days == 1) return s.yesterday;
  if (days < 7) return s.onWeekday(DateFormat('EEEE', 'en_US').format(day));
  final months = (today.year - day.year) * 12 + today.month - day.month;
  // Eleven, so "in May" is never last year's May while it is May.
  if (months <= 11) {
    return s.inMonth(DateFormat('MMMM', 'en_US').format(day));
  }
  return s.inYear('${day.year}');
}
