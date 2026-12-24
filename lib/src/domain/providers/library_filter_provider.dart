import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/play_history_database_provider.dart';
import 'package:jplayer/src/domain/providers/downloaded_albums_provider.dart';
import 'package:jplayer/src/domain/providers/downloaded_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/downloaded_songs_provider.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';

/// What a Library list leaves out. Kept until the app closes, so nobody
/// wonders next week where their albums went.
@immutable
class LibraryFilter {
  const LibraryFilter({this.onPhone = false, this.unfinished = false});

  final bool onPhone;
  final bool unfinished;

  bool get active => onPhone || unfinished;

  LibraryFilter copyWith({bool? onPhone, bool? unfinished}) => LibraryFilter(
    onPhone: onPhone ?? this.onPhone,
    unfinished: unfinished ?? this.unfinished,
  );

  @override
  bool operator ==(Object other) =>
      other is LibraryFilter &&
      other.onPhone == onPhone &&
      other.unfinished == unfinished;

  @override
  int get hashCode => Object.hash(onPhone, unfinished);
}

final StateProviderFamily<LibraryFilter, ItemList> libraryFilterProvider =
    StateProvider.family<LibraryFilter, ItemList>(
      (ref, list) => const LibraryFilter(),
    );

/// The ids of what is saved on this phone, for the lists that can be
/// narrowed to it.
final AutoDisposeFutureProviderFamily<Set<String>, ItemList>
savedItemIdsProvider = FutureProvider.autoDispose.family<Set<String>, ItemList>(
  (ref, list) async => switch (list) {
    ItemList.albums => {
      for (final album in await ref.watch(downloadedAlbumsProvider.future))
        album.item.id,
    },
    ItemList.playlists => {
      for (final playlist in await ref.watch(
        downloadedPlaylistsProvider.future,
      ))
        playlist.item.id,
    },
    ItemList.songs => {
      for (final song in await ref.watch(downloadedSongsProvider.future))
        song.item.id,
    },
    ItemList.artists || ItemList.genres => const {},
  },
);

/// How many different songs of each album this phone has played.
final AutoDisposeFutureProvider<Map<String, int>> playedSongsPerAlbumProvider =
    FutureProvider.autoDispose((ref) {
      ref.watch(playHistoryChangedProvider);
      return ref.watch(playHistoryDatabaseProvider).playedSongsPerAlbum();
    });
