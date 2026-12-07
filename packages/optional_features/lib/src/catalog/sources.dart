import 'package:optional_features/src/catalog/cache.dart';
import 'package:optional_features/src/catalog/musicbrainz/musicbrainz_source.dart';
import 'package:optional_features/src/catalog/source.dart';

/// The installed catalogues. The first is the main one; MusicBrainz borrows
/// Deezer for album search, photos and previews, so Deezer is listed too, to
/// open the Deezer albums that search finds.
List<CatalogSource> catalogSources({
  CatalogCacheStore? cache,
  String? userAgent,
}) {
  final musicBrainz = MusicBrainzCatalogSource(
    cache: cache,
    userAgent: userAgent,
  );
  return [musicBrainz, musicBrainz.deezer];
}
