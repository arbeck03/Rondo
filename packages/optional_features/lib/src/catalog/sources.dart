import 'package:optional_features/src/catalog/cache.dart';
import 'package:optional_features/src/catalog/deezer/deezer_source.dart';
import 'package:optional_features/src/catalog/source.dart';

List<CatalogSource> catalogSources({
  CatalogCacheStore? cache,
  String? userAgent,
}) => [DeezerCatalogSource(cache: cache, userAgent: userAgent)];
