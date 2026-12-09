import 'package:jplayer/src/core/genres/genre_family.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:optional_features/catalog.dart' show normalizeCatalogName;

/// A name reduced for matching: lower case, letters and digits only.
String nameKey(String name) => normalizeCatalogName(name);

final _titleNoise = RegExp(
  r'\s*[\(\[][^\)\]]*(remaster|live|edit|version|mix|mono|stereo|feat|ft\.)[^\)\]]*[\)\]]\s*',
  caseSensitive: false,
);

/// A song title reduced for matching across sources, without
/// "(Remastered 2011)" and the like.
String titleKey(String title) => nameKey(title.replaceAll(_titleNoise, ' '));

/// The artists a song is credited to, as name keys, main artist first.
List<String> artistKeysOf(LibraryItem song) {
  final keys = <String>[];
  for (final artist in song.effectiveArtists) {
    final key = nameKey(artist.name);
    if (key.isNotEmpty && !keys.contains(key)) keys.add(key);
  }
  if (keys.isEmpty) {
    final key = nameKey(song.albumArtist ?? '');
    if (key.isNotEmpty) keys.add(key);
  }
  return keys;
}

String? mainArtistKeyOf(LibraryItem song) {
  final keys = artistKeysOf(song);
  return keys.isEmpty ? null : keys.first;
}

String mainArtistNameOf(LibraryItem song) {
  final artists = song.effectiveArtists;
  if (artists.isNotEmpty) return artists.first.name;
  return song.albumArtist ?? '';
}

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
