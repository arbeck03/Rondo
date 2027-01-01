import 'dart:math' as math;

import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:optional_features/catalog.dart' show normalizeCatalogName;

/// Latin letters that look like Cyrillic ones (UTF-16 code units).
const _lookAlikeUnits = <int, int>{
  0x61: 0x0430, // a -> а
  0x62: 0x0432, // b -> в
  0x63: 0x0441, // c -> с
  0x65: 0x0435, // e -> е
  0x68: 0x043D, // h -> н
  0x6B: 0x043A, // k -> к
  0x6D: 0x043C, // m -> м
  0x6F: 0x043E, // o -> о
  0x70: 0x0440, // p -> р
  0x74: 0x0442, // t -> т
  0x78: 0x0445, // x -> х
  0x79: 0x0443, // y -> у
};

/// A name reduced for matching: lower case, letters and digits only. A name
/// with Cyrillic letters gets its Latin look-alikes folded to Cyrillic, so
/// "Слава KПСС" typed with a Latin K is the same artist as "Слава КПСС".
String nameKey(String name) {
  final key = normalizeCatalogName(name);
  var hasCyrillic = false;
  var hasLookAlike = false;
  for (var i = 0; i < key.length; i++) {
    final unit = key.codeUnitAt(i);
    if (unit >= 0x0400 && unit <= 0x04FF) {
      hasCyrillic = true;
    } else if (_lookAlikeUnits.containsKey(unit)) {
      hasLookAlike = true;
    }
  }
  if (!hasCyrillic || !hasLookAlike) return key;
  final buffer = StringBuffer();
  for (var i = 0; i < key.length; i++) {
    final unit = key.codeUnitAt(i);
    buffer.writeCharCode(_lookAlikeUnits[unit] ?? unit);
  }
  return buffer.toString();
}

final _titleNoise = RegExp(
  r'\s*[\(\[][^\)\]]*(remaster|live|edit|version|mix|mono|stereo|feat|ft\.)[^\)\]]*[\)\]]\s*',
  caseSensitive: false,
);

/// A song title reduced for matching across sources, without
/// "(Remastered 2011)" and the like.
String titleKey(String title) => nameKey(title.replaceAll(_titleNoise, ' '));

/// The genre family of the song's first genre that has one; null for a
/// song without a recognisable genre.
GenreFamily? familyOf(LibraryItem song) {
  GenreFamily? fallback;
  for (final genre in song.genres) {
    final family = GenreFamily.of(genre);
    if (family != GenreFamily.other) return family;
    fallback = family;
  }
  return fallback;
}

int? decadeOf(LibraryItem song) {
  final year = song.productionYear ?? song.originalReleaseDate?.year;
  if (year == null || year < 1900 || year > 2100) return null;
  return year ~/ 10 * 10;
}

/// Separators of credits tagged as one artist: "A, B", "A & B",
/// "A feat. B", "A x B".
final creditSeparators = RegExp(
  r'\s*(?:,|&|;|/|\bfeat\.?|\bft\.?|\bfeaturing|\bx\b|\bvs\.?|\bwith)\s+',
  caseSensitive: false,
);

/// The first name of a credit: "A feat. B" → "A".
String firstCredit(String credit) {
  for (final part in credit.split(creditSeparators)) {
    if (part.trim().isNotEmpty) return part.trim();
  }
  return credit.trim();
}

/// One key per song, the same in every source: the first credited artist
/// and the title, both reduced for matching ("rammstein|sonne"). Plays,
/// skips and likes are counted per key, so a song keeps its history whether
/// it came from the library, from Octo or from ListenBrainz, and two copies
/// of one song in the library share it. Null without an artist or title.
String? trackKey(String artist, String title) {
  final a = nameKey(firstCredit(artist));
  final t = titleKey(title);
  if (a.isEmpty || t.isEmpty) return null;
  return '$a|$t';
}

/// The artist part of a [trackKey].
String artistOfKey(String key) {
  final bar = key.indexOf('|');
  return bar < 0 ? key : key.substring(0, bar);
}

/// The title part of a [trackKey].
String titleOfKey(String key) {
  final bar = key.indexOf('|');
  return bar < 0 ? '' : key.substring(bar + 1);
}

/// Genre names and their words, reduced for matching: "Industrial Metal" →
/// {"industrialmetal": 1, "industrial": 0.5, "metal": 0.5}. Words let
/// "Heavy Metal" and "Metal" overlap.
Map<String, double> genreTokens(Iterable<String> genres) {
  final tokens = <String, double>{};
  for (final genre in genres) {
    final key = nameKey(genre);
    if (key.isEmpty) continue;
    tokens[key] = (tokens[key] ?? 0) + 1;
    final raw = [
      for (final word in genre.split(_wordBreak))
        if (word.isNotEmpty) word,
    ];
    if (raw.length < 2) continue;
    for (final word in [
      for (final w in raw)
        if (nameKey(w) case final k when k.length >= 3) k,
    ]) {
      tokens[word] = (tokens[word] ?? 0) + 0.5;
    }
  }
  return tokens;
}

final _wordBreak = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Cosine of two token weight maps, 0–1.
double tokenCosine(Map<String, double> a, Map<String, double> b) {
  if (a.isEmpty || b.isEmpty) return 0;
  var dot = 0.0;
  var na = 0.0;
  var nb = 0.0;
  for (final MapEntry(:key, :value) in a.entries) {
    na += value * value;
    final other = b[key];
    if (other != null) dot += value * other;
  }
  for (final value in b.values) {
    nb += value * value;
  }
  if (dot == 0) return 0;
  return dot / math.sqrt(na * nb);
}

String? recordingMbidOf(LibraryItem song) {
  final raw = song.externalIds[ExternalIdProvider.musicBrainzRecording];
  if (raw == null || raw.isEmpty) return null;
  return raw.toLowerCase();
}
