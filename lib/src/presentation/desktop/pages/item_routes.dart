import 'package:jplayer/src/domain/models/models.dart';

/// The desktop path of an item's page.
String itemPath(LibraryItem item) {
  final id = Uri.encodeComponent(item.id);
  return switch (item.kind) {
    ItemKind.artist => '/artist/$id',
    ItemKind.playlist => '/playlist/$id',
    ItemKind.genre => '/genre/$id',
    _ => '/album/$id',
  };
}
