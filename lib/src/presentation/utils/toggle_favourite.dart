import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';

Future<LibraryItem> toggleFavourite(WidgetRef ref, LibraryItem item) async {
  final favorite = !item.userData.isFavorite;
  await ref
      .read(mediaServerClientProvider)
      .setFavorite(item.id, favorite: favorite);
  switch (item.kind) {
    case ItemKind.album:
      ref.invalidate(favouriteAlbumsProvider);
    case ItemKind.artist:
      ref.invalidate(favouriteArtistsProvider);
    case ItemKind.playlist:
      ref.invalidate(favouritePlaylistsProvider);
    case ItemKind.song:
      ref.invalidate(favouriteSongsProvider);
    case _:
      break;
  }
  ref.read(favouritesChangedProvider.notifier).state++;
  if (item.kind == ItemKind.song) syncQueuedFavourite(ref, item.id, favorite);
  return item.copyWith(
    userData: item.userData.copyWith(isFavorite: favorite),
  );
}

/// Keeps the queued copy of a song in step with a like made elsewhere, so
/// the player's heart shows it.
void syncQueuedFavourite(WidgetRef ref, String songId, bool favorite) {
  final queued = ref
      .read(playbackProvider)
      .songs
      .where((song) => song.id == songId)
      .firstOrNull;
  if (queued == null || queued.userData.isFavorite == favorite) return;
  ref
      .read(playbackProvider.notifier)
      .updateSong(
        queued.copyWith(
          userData: queued.userData.copyWith(isFavorite: favorite),
        ),
      );
}
