import 'package:jplayer/generated/l10n.dart';

/// "2 h 51" or "38 min": how long a list of songs is. Null for nothing.
String? lengthLabel(S s, Duration length) {
  final minutes = (length.inSeconds / Duration.secondsPerMinute).round();
  if (minutes == 0) return null;
  if (minutes < Duration.minutesPerHour) return s.minutesOnly(minutes);
  return s.hoursMinutes(
    minutes ~/ Duration.minutesPerHour,
    (minutes % Duration.minutesPerHour).toString().padLeft(2, '0'),
  );
}

/// "2 h 51 min" or "38 min". Null for nothing.
String? longLengthLabel(S s, Duration length) {
  final minutes = (length.inSeconds / Duration.secondsPerMinute).round();
  if (minutes < Duration.minutesPerHour) return lengthLabel(s, length);
  return s.hoursMinutesLong(
    minutes ~/ Duration.minutesPerHour,
    minutes % Duration.minutesPerHour,
  );
}

/// "1,604 songs": commas in the thousands of every number in [text].
String withThousands(String text) => text.replaceAllMapped(
  RegExp(r'\d(?=(?:\d{3})+(?!\d))'),
  (match) => '${match[0]},',
);
