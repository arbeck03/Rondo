import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

/// The file with the songs' sound could not be used as it is.
class SoundDataException implements Exception {
  const SoundDataException(this.message);

  final String message;

  @override
  String toString() => 'SoundDataException: $message';
}

/// How the songs of the library sound, as the server worked it out: a vector
/// per song and how calm or loud it is. Read once from `vectors.bin` and kept
/// in memory; nothing here asks the network.
@immutable
class SoundData {
  const SoundData._({
    required this.projection,
    required this.dims,
    required Map<String, int> rows,
    required Float32List vectors,
    required Float32List loudness,
  }) : _rows = rows,
       _vectors = vectors,
       _loudness = loudness;

  /// Reads the `RSV1` format; throws [SoundDataException] when anything about
  /// it is not as promised.
  factory SoundData.parse(Uint8List bytes) {
    Never bad(String why) => throw SoundDataException(why);
    if (bytes.length < 8 || ascii.decode(bytes.sublist(0, 4)) != _magic) {
      bad('not a sound file');
    }
    final view = ByteData.sublistView(bytes);
    final headerLength = view.getUint32(4, Endian.little);
    if (headerLength == 0 || headerLength > bytes.length - 8) {
      bad('header length');
    }
    final Object? header;
    try {
      header = jsonDecode(utf8.decode(bytes.sublist(8, 8 + headerLength)));
    } on FormatException {
      bad('header');
    }
    if (header is! Map<String, dynamic>) bad('header');
    final format = header['format'];
    final dims = header['dims'];
    final count = header['count'];
    final projection = header['projection'];
    final moods = header['moods'];
    if (format != 1) bad('format');
    if (dims is! int || dims <= 0 || dims > 4096) bad('dims');
    if (count is! int || count < 0 || count > 10000000) bad('count');
    if (projection is! String || projection.isEmpty) bad('projection');
    if (moods is! List || moods.length != _moodCount) bad('moods');

    var at = 8 + headerLength;
    final rows = <String, int>{};
    for (var row = 0; row < count; row++) {
      if (at >= bytes.length) bad('ids');
      final length = bytes[at];
      if (at + 1 + length > bytes.length) bad('ids');
      try {
        rows[utf8.decode(bytes.sublist(at + 1, at + 1 + length))] = row;
      } on FormatException {
        bad('ids');
      }
      at += 1 + length;
    }
    if (bytes.length - at != count * (dims + _moodCount)) bad('length');

    final raw = Int8List.sublistView(bytes, at, at + count * dims);
    final vectors = Float32List(count * dims);
    for (var row = 0; row < count; row++) {
      _normalise(
        vectors,
        row * dims,
        dims,
        (i) => raw[row * dims + i] / 127,
      );
    }
    final names = moods.cast<Object?>();
    int column(String name) {
      final index = names.indexOf(name);
      return index < 0 ? bad('mood $name') : index;
    }

    final aggressive = column('aggressive');
    final party = column('party');
    final danceable = column('danceable');
    final relaxed = column('relaxed');
    final base = at + count * dims;
    double mood(int row, int column) =>
        bytes[base + row * _moodCount + column] / 255;
    final energy = [
      for (var row = 0; row < count; row++)
        (mood(row, aggressive) + mood(row, party) + mood(row, danceable)) / 3 -
            mood(row, relaxed),
    ];
    return SoundData._(
      projection: projection,
      dims: dims,
      rows: rows,
      vectors: vectors,
      loudness: _ranks(energy),
    );
  }

  static const _magic = 'RSV1';
  static const _moodCount = 6;

  /// Vectors with the same projection can be compared; others can't.
  final String projection;
  final int dims;
  final Map<String, int> _rows;

  /// Unit vectors, one after another.
  final Float32List _vectors;
  final Float32List _loudness;

  int get length => _rows.length;
  bool get isEmpty => _rows.isEmpty;
  bool contains(String songId) => _rows.containsKey(songId);

  /// 0–1: the song's place in the library from the calmest to the loudest.
  double? loudnessOf(String songId) {
    final row = _rows[songId];
    return row == null ? null : _loudness[row];
  }

  /// The mean of [weights] by song id as a unit vector; null when none of the
  /// songs is known.
  Float32List? mean(Map<String, double> weights) {
    final sum = Float64List(dims);
    var found = false;
    for (final MapEntry(key: id, value: weight) in weights.entries) {
      final row = _rows[id];
      if (row == null || weight <= 0) continue;
      found = true;
      for (var i = 0; i < dims; i++) {
        sum[i] += weight * _vectors[row * dims + i];
      }
    }
    if (!found) return null;
    final result = Float32List(dims);
    _normalise(result, 0, dims, (i) => sum[i]);
    return result;
  }

  /// 0–1: how much [songId] sounds like [vector]; null when it isn't known.
  double? likeness(String songId, Float32List vector) {
    final row = _rows[songId];
    if (row == null) return null;
    var dot = 0.0;
    final base = row * dims;
    for (var i = 0; i < dims; i++) {
      dot += _vectors[base + i] * vector[i];
    }
    return dot.clamp(0.0, 1.0);
  }

  /// 0–1: how much two songs sound alike; null when one isn't known.
  double? likenessOfSongs(String a, String b) {
    final row = _rows[a];
    if (row == null) return null;
    return likeness(
      b,
      Float32List.sublistView(_vectors, row * dims, (row + 1) * dims),
    );
  }

  /// The middles of what the user likes: [weights] by song id, sorted into
  /// up to [groups] groups of songs that sound alike.
  List<Float32List> centres(
    Map<String, double> weights, {
    int groups = 6,
    int rounds = 8,
  }) {
    final songs =
        [
          for (final entry in weights.entries)
            if (entry.value > 0 && _rows.containsKey(entry.key)) entry,
        ]..sort((a, b) {
          final byWeight = b.value.compareTo(a.value);
          return byWeight != 0 ? byWeight : a.key.compareTo(b.key);
        });
    if (songs.isEmpty) return const [];
    final used = songs.take(600).toList();
    // Starts at the best liked song, then each time at the one least like
    // the starts before it.
    final centres = <Float32List>[
      mean({used.first.key: 1})!,
    ];
    final closest = List<double>.filled(used.length, 0);
    final wanted = math.min(groups, math.max(1, used.length ~/ 5));
    while (centres.length < wanted) {
      var farthest = 0;
      for (final (i, song) in used.indexed) {
        closest[i] = math.max(closest[i], likeness(song.key, centres.last)!);
        if (closest[i] < closest[farthest]) farthest = i;
      }
      if (closest[farthest] > 0.98) break;
      centres.add(mean({used[farthest].key: 1})!);
    }
    for (var round = 0; round < rounds; round++) {
      final members = [for (final _ in centres) <String, double>{}];
      for (final MapEntry(key: id, value: weight) in used) {
        var best = 0;
        var bestLikeness = -1.0;
        for (final (i, centre) in centres.indexed) {
          final value = likeness(id, centre)!;
          if (value > bestLikeness) {
            bestLikeness = value;
            best = i;
          }
        }
        members[best][id] = weight;
      }
      for (final (i, group) in members.indexed) {
        if (mean(group) case final centre?) centres[i] = centre;
      }
    }
    return centres;
  }

  static void _normalise(
    Float32List into,
    int offset,
    int dims,
    double Function(int index) valueAt,
  ) {
    var sum = 0.0;
    for (var i = 0; i < dims; i++) {
      final value = valueAt(i);
      sum += value * value;
    }
    final scale = sum > 0 ? 1 / math.sqrt(sum) : 0.0;
    for (var i = 0; i < dims; i++) {
      into[offset + i] = valueAt(i) * scale;
    }
  }

  /// Each value's place among all, 0–1; equal values share theirs.
  static Float32List _ranks(List<double> values) {
    final result = Float32List(values.length);
    if (values.length < 2) {
      return result..fillRange(0, values.length, 0.5);
    }
    final order = [for (var i = 0; i < values.length; i++) i]
      ..sort((a, b) => values[a].compareTo(values[b]));
    var start = 0;
    while (start < order.length) {
      var end = start;
      while (end + 1 < order.length &&
          values[order[end + 1]] == values[order[start]]) {
        end++;
      }
      final rank = (start + end) / 2 / (values.length - 1);
      for (var i = start; i <= end; i++) {
        result[order[i]] = rank;
      }
      start = end + 1;
    }
    return result;
  }
}
