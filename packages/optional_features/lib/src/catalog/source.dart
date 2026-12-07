import 'package:optional_features/src/catalog/models.dart';

class CatalogBrand {
  const CatalogBrand({
    required this.name,
    required this.color,
    required this.logoSvg,
    required this.description,
  });

  final String name;
  final int color;
  final String logoSvg;
  final String description;
}

class CatalogException implements Exception {
  const CatalogException(this.message);

  final String message;

  @override
  String toString() => 'CatalogException: $message';
}

abstract class CatalogSource {
  String get id;

  CatalogBrand get brand;

  /// The catalogue artist for a library artist named [name].
  ///
  /// [musicBrainzId], when the server knows it, names the artist exactly;
  /// sources that can use it skip the guessing from [name] and
  /// [albumTitles].
  Future<CatalogArtist?> findArtist(
    String name, {
    Iterable<String> albumTitles = const [],
    String? musicBrainzId,
  });

  Future<List<CatalogArtist>> searchArtists(String query, {int limit = 20});

  Future<List<CatalogAlbum>> searchAlbums(String query, {int limit = 20});

  Future<CatalogArtist?> artist(String id);

  Future<List<CatalogArtist>> relatedArtists(String artistId, {int limit = 20});

  Future<List<CatalogAlbum>> albums(String artistId);

  Future<CatalogAlbumDetail?> album(String id);

  Future<Uri?> previewUrl(String trackId);
}
