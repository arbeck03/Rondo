import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/search/library_search_index.dart';
import 'package:jplayer/src/core/search/plain_words.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/domain/models/models.dart';

LibraryItem _song(
  String id,
  String title,
  String artist, {
  String? album,
  String? albumId,
  String? genre,
  int playCount = 0,
  bool favorite = false,
  int rating = 0,
}) => LibraryItem(
  id: id,
  name: title,
  kind: ItemKind.song,
  artists: [ArtistRef(id: 'ar-$artist', name: artist)],
  albumId: albumId ?? 'al-${album ?? artist}',
  albumName: album ?? '$artist Album',
  albumArtist: artist,
  albumArtists: [ArtistRef(id: 'ar-$artist', name: artist)],
  genres: [?genre],
  productionYear: 2010,
  userData: PlaybackUserData(
    playCount: playCount,
    isFavorite: favorite,
    rating: rating,
  ),
);

void main() {
  final songs = [
    _song(
      's1',
      'Крылья',
      'Наутилус Помпилиус',
      album: 'Крылья',
      genre: 'Rock',
      playCount: 40,
      favorite: true,
    ),
    _song(
      's2',
      'Дыхание',
      'Наутилус Помпилиус',
      album: 'Титаник',
      genre: 'Rock',
      playCount: 15,
    ),
    _song(
      's3',
      'Lose Yourself (Remastered 2011)',
      'Eminem',
      album: '8 Mile',
      genre: 'Hip Hop',
      playCount: 80,
      rating: 5,
    ),
    _song(
      's4',
      'Stan',
      'Eminem',
      album: 'The Marshall Mathers LP',
      genre: 'Hip Hop',
      playCount: 55,
    ),
    _song(
      's5',
      'Eminem Show',
      'Слава КПСС',
      album: 'Солнце мёртвых',
      genre: 'Rap',
      playCount: 10,
    ),
    _song(
      's6',
      'Lazy Boy',
      'B.B. King',
      album: 'Blues Summit',
      genre: 'Blues',
      playCount: 3,
    ),
  ];

  final queries = [
    'eminem',
    'emienm',
    'eminem stan',
    'lose yourself',
    'наутилус',
    'наутилиус',
    'титаник',
    'слава kпсс',
    'krylya',
    'blues',
    'marshall',
    'nonexistent',
  ];

  test('LibrarySearchEngine (local) matches unindexed functions identically', () async {
    final engine = LibrarySearchEngine(songs, isolateThreshold: 10000);
    addTearDown(engine.dispose);

    final serverSong = [songs[2]];
    final serverArtist = [
      const LibraryItem(
        id: 'ar-B.B. King',
        name: 'B.B. King',
        kind: ItemKind.artist,
      ),
    ];
    final serverAlbum = [
      const LibraryItem(
        id: 'al-8 Mile',
        name: '8 Mile',
        kind: ItemKind.album,
        albumArtist: 'Eminem',
      ),
    ];

    for (final q in queries) {
      final expectedSongs = withLibraryMatches(serverSong, songs, q);
      final actualSongs = await engine.matchSongs(serverSong, q);
      expect(
        actualSongs.map((s) => s.id).toList(),
        expectedSongs.map((s) => s.id).toList(),
        reason: 'songs mismatch for "$q"',
      );

      final expectedArtists = withLibraryArtists(serverArtist, songs, q);
      final actualArtists = await engine.matchArtists(serverArtist, q);
      expect(
        actualArtists.map((a) => '${a.id}:${a.name}').toList(),
        expectedArtists.map((a) => '${a.id}:${a.name}').toList(),
        reason: 'artists mismatch for "$q"',
      );

      final expectedAlbums = withLibraryAlbums(serverAlbum, songs, q);
      final actualAlbums = await engine.matchAlbums(serverAlbum, q);
      expect(
        actualAlbums.map((a) => a.id).toList(),
        expectedAlbums.map((a) => a.id).toList(),
        reason: 'albums mismatch for "$q"',
      );

      final expectedSuggestion = closestName(q, {
        for (final song in songs) ...[
          for (final artist in song.effectiveArtists) artist.name,
          ?song.albumName,
          song.name,
        ],
      });
      final actualSuggestion = await engine.closestSuggestion(q);
      expect(
        actualSuggestion,
        expectedSuggestion,
        reason: 'suggestion mismatch for "$q"',
      );
    }
  });

  test('LibrarySearchEngine (isolate worker) matches unindexed functions identically', () async {
    final engine = LibrarySearchEngine(songs, useIsolate: true);
    addTearDown(engine.dispose);

    for (final q in ['emienm', 'наутилиус', 'eminem stan', 'титаник']) {
      final expectedSongs = withLibraryMatches(const [], songs, q);
      final actualSongs = await engine.matchSongs(const [], q);
      expect(
        actualSongs.map((s) => s.id).toList(),
        expectedSongs.map((s) => s.id).toList(),
      );

      final expectedArtists = withLibraryArtists(const [], songs, q);
      final actualArtists = await engine.matchArtists(const [], q);
      expect(
        actualArtists.map((a) => a.name).toList(),
        expectedArtists.map((a) => a.name).toList(),
      );

      final expectedAlbums = withLibraryAlbums(const [], songs, q);
      final actualAlbums = await engine.matchAlbums(const [], q);
      expect(
        actualAlbums.map((a) => a.id).toList(),
        expectedAlbums.map((a) => a.id).toList(),
      );
    }
    expect(await engine.closestSuggestion('emienm'), 'Eminem');
  });

  test('LibrarySearchIndex scales cleanly on 20,000 songs', () async {
    final bigLibrary = [
      ...songs,
      for (var i = 0; i < 20000; i++)
        _song(
          'bulk-$i',
          'Track Title Number $i',
          'Artist ${i % 500}',
          album: 'Album ${i % 2000}',
          albumId: 'al-bulk-${i % 2000}',
          playCount: i % 25,
        ),
    ];
    final index = LibrarySearchIndex.build(bigLibrary);
    final watch = Stopwatch()..start();
    final matched = index.matchSongIndices(const {}, 'наутилиус');
    final artists = index.matchArtistRecords(const {}, const {}, 'наутилиус');
    final albums = index.matchAlbumSongIndices(const {}, 'наутилиус');
    watch.stop();

    expect(matched, [0, 1]);
    expect(artists.single.name, 'Наутилус Помпилиус');
    expect(albums, containsAll([0, 1]));
    // Sanity bound: indexed fuzzy search over 20k songs stays fast even in JIT.
    expect(watch.elapsedMilliseconds, lessThan(2000));
  });
}
