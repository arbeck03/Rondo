import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:optional_features/optional_features.dart';

/// An album's artist by what the album itself says.
typedef AlbumArtistKey = ({String source, String name, String title});

AlbumArtistKey albumArtistKey(CatalogAlbum album) => (
  source: album.source,
  name: album.artistName ?? '',
  title: album.title,
);

/// The catalogue's artist behind an album. A catalogue album only carries
/// the name, so the same catalogue is asked who made it.
final AutoDisposeFutureProviderFamily<CatalogArtist?, AlbumArtistKey>
catalogAlbumArtistProvider = FutureProvider.autoDispose
    .family<CatalogArtist?, AlbumArtistKey>((ref, key) async {
      if (key.name.isEmpty) return null;
      final source = ref.watch(catalogSourceProvider(key.source));
      try {
        return await source?.findArtist(key.name, albumTitles: [key.title]);
      } on Object {
        return null;
      }
    });
