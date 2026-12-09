import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:optional_features/catalog.dart' show normalizeCatalogName;

/// Latin letters that look like Cyrillic ones.
const _lookAlikes = {
  'a': 'а', 'b': 'в', 'c': 'с', 'e': 'е', 'h': 'н', 'k': 'к', 'm': 'м', //
  'o': 'о', 'p': 'р', 't': 'т', 'x': 'х', 'y': 'у',
};

final _cyrillic = RegExp(r'[\u0400-\u04FF]');

/// A name reduced for matching: lower case, letters and digits only. A name
/// with Cyrillic letters gets its Latin look-alikes folded to Cyrillic, so
/// "Слава KПСС" typed with a Latin K is the same artist as "Слава КПСС".
String nameKey(String name) {
  final key = normalizeCatalogName(name);
  if (!_cyrillic.hasMatch(key)) return key;
  return key.split('').map((c) => _lookAlikes[c] ?? c).join();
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

String? recordingMbidOf(LibraryItem song) {
  final raw = song.externalIds[ExternalIdProvider.musicBrainzRecording];
  if (raw == null || raw.isEmpty) return null;
  return raw.toLowerCase();
}
