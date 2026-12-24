import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Every album of a genre, by name. Read whole, for what the page says
/// about them: which are played most and which never.
class GenreAlbumsNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<LibraryItem>, String> {
  static const pageSize = 500;

  /// Past this many albums the list stops.
  static const most = 5000;

  @override
  FutureOr<List<LibraryItem>> build(String arg) async {
    if (ref.watch(isOfflineProvider)) throw const OfflineException();
    final client = ref.watch(mediaServerClientProvider);
    final libraryId = ref.watch(currentLibraryProvider).valueOrNull?.id;
    final albums = <String, LibraryItem>{};
    for (var start = 0; start < most; start += pageSize) {
      final page = await client.getAlbums(
        LibraryQuery(
          libraryId: libraryId,
          genreIds: [arg],
          startIndex: start,
          limit: pageSize,
        ),
      );
      for (final album in page.items) {
        albums.putIfAbsent(album.id, () => album);
      }
      if (page.items.length < pageSize) break;
    }
    return albums.values.toList()..sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
  }

  void updateItem(LibraryItem updated) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData([
      for (final item in current) item.id == updated.id ? updated : item,
    ]);
  }
}

final genreAlbumsProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      GenreAlbumsNotifier,
      List<LibraryItem>,
      String
    >(GenreAlbumsNotifier.new);

/// The played albums of [albums], most played first.
List<LibraryItem> mostPlayedAlbums(List<LibraryItem> albums) => [
  for (final album in albums)
    if (album.userData.playCount > 0) album,
]..sort((a, b) => b.userData.playCount.compareTo(a.userData.playCount));

/// The albums of [albums] nobody has played, newest in the library first.
List<LibraryItem> unplayedAlbums(List<LibraryItem> albums) =>
    [
      for (final album in albums)
        if (album.userData.playCount == 0) album,
    ]..sort(
      (a, b) =>
          (b.dateAdded ?? DateTime(0)).compareTo(a.dateAdded ?? DateTime(0)),
    );

/// The artists of [albums]: the most played first, then the ones with the
/// most albums. An album of several artists counts for each.
List<LibraryItem> artistsOfAlbums(List<LibraryItem> albums) {
  final artists = <String, ({String name, int plays, int albums})>{};
  for (final album in albums) {
    for (final artist in album.albumArtists) {
      final id = artist.id;
      if (id.isEmpty) continue;
      final seen = artists[id] ?? (name: artist.name, plays: 0, albums: 0);
      artists[id] = (
        name: seen.name,
        plays: seen.plays + album.userData.playCount,
        albums: seen.albums + 1,
      );
    }
  }
  final order = artists.entries.toList()
    ..sort((a, b) {
      final byPlays = b.value.plays.compareTo(a.value.plays);
      if (byPlays != 0) return byPlays;
      final byAlbums = b.value.albums.compareTo(a.value.albums);
      return byAlbums != 0 ? byAlbums : a.value.name.compareTo(b.value.name);
    });
  return [
    for (final MapEntry(:key, :value) in order)
      LibraryItem(id: key, name: value.name, kind: ItemKind.artist),
  ];
}
