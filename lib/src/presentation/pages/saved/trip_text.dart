import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';

String tripName(S s, TripKind kind) => switch (kind) {
  TripKind.train => s.tripTrain,
  TripKind.flight => s.tripFlight,
  TripKind.weekend => s.tripWeekend,
  TripKind.longer => s.tripLonger,
};

String packingTitle(S s, TripKind kind) => switch (kind) {
  TripKind.train => s.savingTrain,
  TripKind.flight => s.savingFlight,
  TripKind.weekend => s.savingWeekend,
  TripKind.longer => s.savingLonger,
};

String packedTitle(S s, TripKind kind) => switch (kind) {
  TripKind.train => s.packedTrain,
  TripKind.flight => s.packedFlight,
  TripKind.weekend => s.packedWeekend,
  TripKind.longer => s.packedLonger,
};

String haltText(S s, SaveHalt halt) => switch (halt) {
  SaveHalt.paused => s.haltPaused,
  SaveHalt.noWifi => s.haltNoWifi,
  SaveHalt.offline => s.haltOffline,
  SaveHalt.noRoom => s.haltNoRoom,
};
