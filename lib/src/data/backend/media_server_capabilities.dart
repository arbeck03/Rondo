import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';

class MediaServerCapabilities {
  const MediaServerCapabilities({
    this.lyrics = true,
    this.similarAlbums = true,
    this.playlistSearch = true,
    this.playlistFavourites = true,
    this.soundSearch = false,
    this.ratings = false,
    this.albumRatingSort = false,
    this.albumCountSort = false,
    this.quickLetterIndex = false,
    this.likedTimestamp = false,
    this.artistScopes = const {ArtistScope.albumArtists},
    this.songScanSorts = const {},
    this.songArtistFilter = false,
    this.songPlayedFilter = false,
  });

  final bool lyrics;
  final bool similarAlbums;
  final bool playlistSearch;
  final bool playlistFavourites;
  final bool soundSearch;
  final bool ratings;
  final bool albumRatingSort;

  /// Artists and genres can be ordered by how many albums they have.
  final bool albumCountSort;

  /// Which letters are used is known without a request for each of them.
  final bool quickLetterIndex;
  final bool likedTimestamp;
  final Set<ArtistScope> artistScopes;
  final Set<ItemSort> songScanSorts;
  final bool songArtistFilter;
  final bool songPlayedFilter;

  MediaServerCapabilities copyWith({
    bool? lyrics,
    bool? similarAlbums,
    bool? playlistSearch,
    bool? playlistFavourites,
    bool? soundSearch,
    bool? ratings,
    bool? albumRatingSort,
    bool? albumCountSort,
    bool? quickLetterIndex,
    bool? likedTimestamp,
    Set<ArtistScope>? artistScopes,
    Set<ItemSort>? songScanSorts,
    bool? songArtistFilter,
    bool? songPlayedFilter,
  }) => MediaServerCapabilities(
    lyrics: lyrics ?? this.lyrics,
    similarAlbums: similarAlbums ?? this.similarAlbums,
    playlistSearch: playlistSearch ?? this.playlistSearch,
    playlistFavourites: playlistFavourites ?? this.playlistFavourites,
    soundSearch: soundSearch ?? this.soundSearch,
    ratings: ratings ?? this.ratings,
    albumRatingSort: albumRatingSort ?? this.albumRatingSort,
    albumCountSort: albumCountSort ?? this.albumCountSort,
    quickLetterIndex: quickLetterIndex ?? this.quickLetterIndex,
    likedTimestamp: likedTimestamp ?? this.likedTimestamp,
    artistScopes: artistScopes ?? this.artistScopes,
    songScanSorts: songScanSorts ?? this.songScanSorts,
    songArtistFilter: songArtistFilter ?? this.songArtistFilter,
    songPlayedFilter: songPlayedFilter ?? this.songPlayedFilter,
  );
}
