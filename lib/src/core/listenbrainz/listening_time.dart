import 'package:flutter/foundation.dart';

/// One artist credited on a listen.
typedef CreditedArtist = ({String name, String? mbid});

/// The parts of a ListenBrainz listen that listening time needs.
@immutable
class HistoryListen {
  const HistoryListen({
    required this.listenedAt,
    required this.artists,
    this.duration,
    this.trackName,
    this.albumName,
    this.recordingMbid,
    this.artistCredit,
  });

  /// Seconds since the epoch, as ListenBrainz stores it.
  final int listenedAt;

  /// The track's length, if the client that sent the listen said.
  final Duration? duration;
  final List<CreditedArtist> artists;
  final String? trackName;
  final String? albumName;

  /// The credit as sent, such as "A feat. B".
  final String? artistCredit;

  /// MusicBrainz's match when ListenBrainz mapped the listen, else the
  /// id the client sent.
  final String? recordingMbid;

  /// Null for an entry without a timestamp or any artist.
  static HistoryListen? fromJson(Map<String, Object?> json) {
    final listenedAt = json['listened_at'];
    final metadata = json['track_metadata'];
    if (listenedAt is! num || metadata is! Map) return null;
    final info = metadata['additional_info'];
    final artists = _artists(metadata, info is Map ? info : const {});
    if (artists.isEmpty) return null;
    final mapping = metadata['mbid_mapping'];
    return HistoryListen(
      listenedAt: listenedAt.toInt(),
      duration: _duration(info is Map ? info : const {}),
      artists: artists,
      trackName: _string(metadata['track_name']),
      albumName: _string(metadata['release_name']),
      artistCredit: _string(metadata['artist_name']),
      recordingMbid:
          (mapping is Map ? _string(mapping['recording_mbid']) : null) ??
          (info is Map ? _string(info['recording_mbid']) : null),
    );
  }

  static String? _string(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static Duration? _duration(Map<Object?, Object?> info) {
    final ms = info['duration_ms'];
    if (ms is num && ms > 0) return Duration(milliseconds: ms.toInt());
    final seconds = info['duration'];
    if (seconds is num && seconds > 0) {
      return Duration(milliseconds: (seconds * 1000).round());
    }
    return null;
  }

  /// MusicBrainz's split of the credit when ListenBrainz mapped the listen,
  /// else the names and ids the client sent, else the credit as one artist.
  static List<CreditedArtist> _artists(
    Map<Object?, Object?> metadata,
    Map<Object?, Object?> info,
  ) {
    final mapping = metadata['mbid_mapping'];
    if (mapping is Map && mapping['artists'] is List) {
      final mapped = [
        for (final artist in mapping['artists'] as List)
          if (artist is Map)
            if (_string(artist['artist_credit_name']) case final name?)
              (name: name, mbid: _string(artist['artist_mbid'])),
      ];
      if (mapped.isNotEmpty) return mapped;
    }
    final names = info['artist_names'];
    final mbids = info['artist_mbids'];
    if (names is List && names.isNotEmpty) {
      final ids = mbids is List && mbids.length == names.length ? mbids : null;
      final sent = [
        for (final (i, name) in names.indexed)
          if (_string(name) case final name?)
            (name: name, mbid: ids == null ? null : _string(ids[i])),
      ];
      if (sent.isNotEmpty) return sent;
    }
    final credit = _string(metadata['artist_name']);
    if (credit == null) return const [];
    final mbid = mbids is List && mbids.length == 1 ? _string(mbids[0]) : null;
    return [(name: credit, mbid: mbid)];
  }
}

@immutable
class ArtistTime {
  const ArtistTime({
    required this.name,
    required this.time,
    required this.listens,
    this.mbid,
  });

  final String name;
  final String? mbid;
  final Duration time;
  final int listens;
}

@immutable
class ListeningTime {
  const ListeningTime({
    required this.artists,
    required this.total,
    required this.listens,
    required this.estimatedListens,
  });

  /// Most listened first.
  final List<ArtistTime> artists;

  /// Time across all listens; a song by two artists counts once here but
  /// fully for each of them.
  final Duration total;
  final int listens;

  /// Listens sent without a track length, counted at a typical length.
  final int estimatedListens;
}

/// Used for listens without a length when none in the period has one.
const typicalTrackLength = Duration(minutes: 3, seconds: 30);

ListeningTime listeningTimeOf(Iterable<HistoryListen> listens) {
  final all = listens.toList();
  final known = [
    for (final listen in all) ?listen.duration,
  ]..sort();
  final fallback = known.isEmpty
      ? typicalTrackLength
      : known[known.length ~/ 2];

  final names = <String, String>{};
  final mbids = <String, String>{};
  final times = <String, Duration>{};
  final counts = <String, int>{};
  var total = Duration.zero;
  for (final listen in all) {
    final length = listen.duration ?? fallback;
    total += length;
    final seen = <String>{};
    for (final artist in listen.artists) {
      final key = artist.name.toLowerCase();
      if (!seen.add(key)) continue;
      names.putIfAbsent(key, () => artist.name);
      if (artist.mbid case final mbid?) mbids.putIfAbsent(key, () => mbid);
      times[key] = (times[key] ?? Duration.zero) + length;
      counts[key] = (counts[key] ?? 0) + 1;
    }
  }
  final artists =
      [
        for (final key in times.keys)
          ArtistTime(
            name: names[key]!,
            mbid: mbids[key],
            time: times[key]!,
            listens: counts[key]!,
          ),
      ]..sort((a, b) {
        final byTime = b.time.compareTo(a.time);
        return byTime != 0 ? byTime : b.listens.compareTo(a.listens);
      });
  return ListeningTime(
    artists: artists,
    total: total,
    listens: all.length,
    estimatedListens: all.length - known.length,
  );
}

/// "3 h 12 min", "45 min", "under 1 min".
String formatListeningTime(Duration time) {
  final minutes = time.inMinutes;
  if (minutes < 1) return 'under 1 min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest min';
  if (hours >= 100 || rest == 0) return '$hours h';
  return '$hours h $rest min';
}
