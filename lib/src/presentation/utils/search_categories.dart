import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/providers.dart';

const searchCategories = [
  ItemList.albums,
  ItemList.artists,
  ItemList.playlists,
  ItemList.songs,
];

int searchSongsPreviewLimit({required bool isMobile}) => isMobile ? 8 : 20;

const soundSearchLabel = 'Sounds like';

String searchCategoryLabel(ItemList category) => switch (category) {
  ItemList.albums => 'Albums',
  ItemList.artists => 'Artists',
  ItemList.genres => 'Genres',
  ItemList.playlists => 'Playlists',
  ItemList.songs => 'Songs',
};

void openSearchResult(
  BuildContext context,
  WidgetRef ref,
  ItemList category,
  LibraryItem item,
) {
  rememberSearch(ref, opened: item);
  switch (category) {
    case ItemList.albums:
      context.pushNamed(
        branchAwareName(context, Routes.album),
        extra: {'album': item},
      );
    case ItemList.artists:
      context.pushNamed(
        branchAwareName(context, Routes.artist),
        extra: {'artist': item},
      );
    case ItemList.playlists:
      ref.read(currentPlaylistProvider.notifier).setPlaylist(item);
      context.pushNamed(
        branchAwareName(context, Routes.playlist),
        extra: {'playlist': item},
      );
    case ItemList.genres:
      context.pushNamed(
        branchAwareName(context, Routes.genre),
        extra: {'genre': item},
      );
    case ItemList.songs:
      break;
  }
}

/// Notes a search worth keeping: its words, once something was opened or
/// played from its results, and that item. The item is also a pick, which
/// ranks later results.
void rememberSearch(WidgetRef ref, {LibraryItem? opened}) {
  final history = ref.read(searchHistoryProvider.notifier);
  final query = ref.read(searchProvider)?.trim() ?? '';
  if (query.isNotEmpty) history.addQuery(query);
  if (opened != null) {
    history.addOpened(opened);
    if (query.isNotEmpty) {
      ref.read(searchPicksProvider.notifier).add(query, opened);
    }
  }
}

/// Plays [song] from search, with [queue] after it, as its album would.
void playSearchSong(
  WidgetRef ref,
  LibraryItem song,
  List<LibraryItem> queue,
) {
  rememberSearch(ref, opened: song);
  final album = LibraryItem(
    id: song.albumId ?? song.id,
    name: song.albumName ?? '',
    kind: ItemKind.album,
    albumArtist: song.albumArtist,
    albumArtists: song.albumArtists,
    images: song.images,
  );
  ref.read(playbackProvider.notifier).play(song, queue, album).ignore();
}
