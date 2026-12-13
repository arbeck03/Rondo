import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/lidarr_dialog.dart';

/// The desktop path of a catalogue artist, which survives back and forward.
String catalogueArtistPath(CatalogArtist artist) =>
    '/catalog/artist/${Uri.encodeComponent(artist.source)}'
    '/${Uri.encodeComponent(artist.id)}';

String catalogueAlbumPath(CatalogAlbum album) =>
    '/catalog/album/${Uri.encodeComponent(album.source)}'
    '/${Uri.encodeComponent(album.id)}';

/// Opens a catalogue artist, showing it at once from the item in hand.
void openCatalogueArtist(BuildContext context, CatalogArtist artist) =>
    GoRouter.of(context).go(catalogueArtistPath(artist), extra: artist);

void openCatalogueAlbum(BuildContext context, CatalogAlbum album) =>
    GoRouter.of(context).go(catalogueAlbumPath(album), extra: album);

/// The Add to Lidarr dialog of the catalogue pages.
Future<void> showCatalogueLidarr(BuildContext context, LidarrTarget target) =>
    showDeskLidarrDialog(context, target);
