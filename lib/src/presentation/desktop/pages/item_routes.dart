import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';

/// Liked songs: a playlist in Browse, with a page of its own.
const likedSongsPath = '/favourites/songs';

/// The desktop path of an item's page. A song opens its album.
String itemPath(LibraryItem item) {
  if (item.kind == ItemKind.playlist && isLikedSongsId(item.id)) {
    return likedSongsPath;
  }
  final id = Uri.encodeComponent(
    item.kind == ItemKind.song ? item.albumId ?? item.id : item.id,
  );
  return switch (item.kind) {
    ItemKind.artist => '/artist/$id',
    ItemKind.playlist => '/playlist/$id',
    ItemKind.genre => '/genre/$id',
    _ => '/album/$id',
  };
}

/// Opens an item's page, handing it the item so it shows at once.
void openItem(BuildContext context, LibraryItem item) => GoRouter.of(
  context,
).go(itemPath(item), extra: item.kind == ItemKind.song ? null : item);
