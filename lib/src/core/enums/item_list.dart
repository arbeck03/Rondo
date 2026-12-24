import 'package:jplayer/src/core/enums/browse_layout.dart';
import 'package:jplayer/src/core/enums/entities.dart';

enum ItemList {
  albums(
    defaultSortField: EntityFilter.dateCreated,
    defaultSortDescending: true,
  ),
  artists(
    defaultSortField: EntityFilter.sortName,
    defaultSortDescending: false,
  ),
  genres(
    defaultSortField: EntityFilter.albumCount,
    defaultSortDescending: true,
  ),
  playlists(
    defaultSortField: EntityFilter.dateLastContentAdded,
    defaultSortDescending: true,
  ),
  songs(
    defaultSortField: EntityFilter.playCount,
    defaultSortDescending: true,
  );

  const ItemList({
    required this.defaultSortField,
    required this.defaultSortDescending,
  });

  final EntityFilter defaultSortField;

  final bool defaultSortDescending;

  /// The ways this list can be shown. A genre has no cover of its own and a
  /// song no page, so they stay rows.
  Set<BrowseLayout> get layouts => switch (this) {
    ItemList.albums ||
    ItemList.artists ||
    ItemList.playlists => const {...BrowseLayout.values},
    ItemList.genres => const {BrowseLayout.cards, BrowseLayout.rows},
    ItemList.songs => const {BrowseLayout.rows},
  };

  List<EntityFilter> sortOptions({
    bool albumRatingSort = false,
    bool albumCountSort = false,
  }) => switch (this) {
    ItemList.albums => [
      EntityFilter.dateCreated,
      EntityFilter.sortName,
      EntityFilter.albumArtist,
      EntityFilter.releaseYear,
      EntityFilter.longestSincePlayed,
      EntityFilter.playCount,
      if (albumRatingSort) EntityFilter.rating,
      EntityFilter.random,
    ],
    ItemList.artists => [
      EntityFilter.sortName,
      if (albumCountSort) EntityFilter.albumCount else EntityFilter.dateCreated,
    ],
    ItemList.genres => [
      if (albumCountSort) EntityFilter.albumCount,
      EntityFilter.sortName,
    ],
    ItemList.playlists => const [
      EntityFilter.dateLastContentAdded,
      EntityFilter.sortName,
      EntityFilter.dateCreated,
    ],
    ItemList.songs => const [
      EntityFilter.playCount,
      EntityFilter.sortName,
      EntityFilter.albumArtist,
      EntityFilter.dateCreated,
      EntityFilter.releaseYear,
      EntityFilter.longestSincePlayed,
      EntityFilter.random,
    ],
  };
}
