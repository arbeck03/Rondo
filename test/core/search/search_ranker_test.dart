import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/domain/models/models.dart';

final _now = DateTime.utc(2026, 12, 16, 12);

LibraryItem _song(
  String id,
  String title,
  String artist, {
  String? genre,
  String? album,
  bool liked = false,
}) => LibraryItem(
  id: id,
  name: title,
  kind: ItemKind.song,
  artists: [ArtistRef(id: 'ar-$artist', name: artist)],
  albumId: 'al-${album ?? artist}',
  albumName: album ?? '$artist album',
  genres: [?genre],
  productionYear: 2004,
  userData: PlaybackUserData(isFavorite: liked),
);

LibraryItem _artist(String name) =>
    LibraryItem(id: 'ar-$name', name: name, kind: ItemKind.artist);

LibraryItem _album(String id, String title, String artist, {String? genre}) =>
    LibraryItem(
      id: id,
      name: title,
      kind: ItemKind.album,
      albumArtist: artist,
      albumArtists: [ArtistRef(id: 'ar-$artist', name: artist)],
      genres: [?genre],
    );

/// A rap listener's library: Eminem and Oxxxymiron get played, the blues
/// and rock artists are there but never played.
final _library = [
  for (var i = 0; i < 10; i++)
    _song('em-$i', 'Eminem song $i', 'Eminem', genre: 'Hip Hop'),
  for (var i = 0; i < 10; i++)
    _song('ox-$i', 'Oxxxymiron song $i', 'Oxxxymiron', genre: 'Rap'),
  for (var i = 0; i < 10; i++)
    _song('bb-$i', 'Blues song $i', 'B.B. King', genre: 'Blues'),
  for (var i = 0; i < 10; i++)
    _song('kr-$i', 'Rock song $i', 'Крематорий', genre: 'Rock'),
  // Same title, two artists; neither of these songs was ever played.
  _song('em-lazy', 'Lazy Boy', 'Eminem'),
  _song('bb-lazy', 'Lazy Boy', 'B.B. King'),
  // A rap artist never played: only the genre says the user may like it.
  _song('rap-zombie', 'Зомби', '2rbina 2rista', genre: 'Rap'),
  _song('rock-zombie', 'Зомби', 'Ария', genre: 'Rock'),
  _song('kpss-show', 'Eminem Show', 'Слава КПСС', genre: 'Rap'),
];

final _index = LibraryIndex(_library);

String _key(String id) => _index.keyOf(_index.byId[id]!)!;

List<PlayRecord> _plays(Map<String, int> perSong) => [
  for (final MapEntry(key: id, value: count) in perSong.entries)
    for (var i = 0; i < count; i++)
      (key: _key(id), at: _now.subtract(Duration(days: 1 + i))),
];

SearchRanker _ranker(
  String query, {
  bool taste = true,
  SearchPicks picks = const SearchPicks(),
  List<SkipRecord> skips = const [],
}) {
  final library = LibraryIndex(_library);
  final profile = TasteProfile.build(
    library: library,
    plays: _plays({
      for (var i = 0; i < 10; i++) 'em-$i': 6,
      for (var i = 0; i < 10; i++) 'ox-$i': 4,
      'bb-0': 1,
    }),
    skips: skips,
    now: _now,
  );
  return SearchRanker(
    query: query,
    library: taste ? library : null,
    profile: taste ? profile : null,
    picks: picks,
    now: _now,
  );
}

List<String> _ids(List<RankedItem> ranked) => [
  for (final entry in ranked) entry.item.id,
];

LibraryItem _byId(String id) => _library.firstWhere((song) => song.id == id);

void main() {
  group('matching words', () {
    test('searchKey folds case, punctuation and Latin look-alikes', () {
      expect(searchKey('  Eminem,  Snoop-Dogg '), 'eminem snoop dogg');
      expect(searchKey('Слава KПСС'), searchKey('Слава КПСС'));
    });

    test('the whole name beats its start, a word, and a substring', () {
      final exact = nameMatch('eminem', 'Eminem');
      final start = nameMatch('eminem', 'Eminem, Snoop Dogg');
      final word = nameMatch('eminem', 'The Eminem Show');
      final inside = nameMatch('min', 'Eminem');
      expect(exact, 1);
      expect(start, lessThan(exact));
      expect(word, lessThan(start));
      expect(inside, lessThan(word));
      expect(nameMatch('blues', 'Eminem'), 0);
    });

    test('remaster notes do not hide an exact title', () {
      expect(nameMatch('lazy boy', 'Lazy Boy (Remastered 2011)'), 0.95);
    });

    test('songs are found by artist, then by album, below their title', () {
      final song = _song('x', 'Stan', 'Eminem', album: 'The Marshall Mathers');
      expect(searchRelevance('stan', song), 1);
      expect(searchRelevance('eminem', song), closeTo(0.6, 1e-9));
      expect(searchRelevance('marshall', song), lessThan(0.6));
      expect(
        searchRelevance(searchKey('eminem stan'), song),
        greaterThanOrEqualTo(0.7),
      );
    });
  });

  group('ranking songs by taste', () {
    test('a title shared with a blues song puts the rap one first', () {
      final ranked = _ranker(
        'lazy boy',
      ).rank([_byId('bb-lazy'), _byId('em-lazy')]);
      expect(_ids(ranked), ['em-lazy', 'bb-lazy']);
    });

    test('an unplayed artist in the favourite genre beats one in another', () {
      final ranked = _ranker(
        'зомби',
      ).rank([_byId('rock-zombie'), _byId('rap-zombie')]);
      expect(_ids(ranked), ['rap-zombie', 'rock-zombie']);
    });

    test('without any listening the server order stays', () {
      final ranked = _ranker(
        'lazy boy',
        taste: false,
      ).rank([_byId('bb-lazy'), _byId('em-lazy')]);
      expect(_ids(ranked), ['bb-lazy', 'em-lazy']);
    });

    test('a liked song wins even with no listening history', () {
      final liked = _byId('em-lazy').copyWith(
        userData: const PlaybackUserData(isFavorite: true),
      );
      final ranked = _ranker(
        'lazy boy',
        taste: false,
      ).rank([_byId('bb-lazy'), liked]);
      expect(_ids(ranked), ['em-lazy', 'bb-lazy']);
    });

    test('a better word match still beats a favourite artist', () {
      // "Lazy Boy" by a stranger is what was typed; a favourite's song that
      // only mentions "boy" is not.
      final loose = _song('em-boy', 'Boy Lazy Again', 'Eminem');
      final ranked = _ranker(
        'lazy boy',
        taste: false,
      ).rank([loose, _byId('bb-lazy')]);
      expect(_ids(ranked).first, 'bb-lazy');
    });

    test('recent skips push a song down', () {
      final skips = [
        for (var i = 0; i < 6; i++)
          (key: _key('em-lazy'), at: _now.subtract(Duration(hours: i))),
      ];
      final plain = _ranker('lazy boy').score(_byId('em-lazy'));
      final skipped = _ranker(
        'lazy boy',
        skips: skips,
      ).score(_byId('em-lazy'));
      expect(skipped, lessThan(plain));
    });
  });

  group('similar artists', () {
    test('ListenBrainz-similar artists of favourites count as liked', () {
      final library = LibraryIndex(_library);
      final profile = TasteProfile.build(
        library: library,
        plays: _plays({'em-0': 10}),
        now: _now,
      );
      final similar = SearchRanker(
        query: 'зомби',
        library: library,
        profile: profile,
        similarArtists: SimilarArtists({
          'eminem': {'ария': 1.0},
        }),
        now: _now,
      );
      final ranked = similar.rank([_byId('rap-zombie'), _byId('rock-zombie')]);
      expect(ranked.first.item.id, 'rock-zombie');
    });
  });

  group('searching an artist', () {
    final artists = [
      _artist('Eminem, Snoop Dogg'),
      _artist('Eminem'),
      _artist('Eminem featuring Dido'),
    ];
    final albums = [
      _album('al-kpss', 'Eminem Show', 'Слава КПСС', genre: 'Rap'),
      _album('al-encore', 'Encore', 'Eminem', genre: 'Rap'),
    ];
    final songs = [
      _byId('kpss-show'),
      _byId('bb-0'),
      _byId('em-3'),
      _byId('em-lazy'),
    ];

    test('the artist comes first, then songs, then albums', () {
      final ranker = _ranker('Eminem');
      final order = ranker.orderSections({
        ItemList.albums: ranker.rank(albums),
        ItemList.artists: ranker.rank(artists),
        ItemList.playlists: const [],
        ItemList.songs: ranker.rank(songs),
      });
      expect(order.take(3), [
        ItemList.artists,
        ItemList.songs,
        ItemList.albums,
      ]);
      expect(order.last, ItemList.playlists);
    });

    test('the artist themself leads, their collaborations follow', () {
      final ranked = _ranker('Eminem').rank(artists);
      expect(ranked.first.item.name, 'Eminem');
    });

    test('their songs and songs named after them beat the rest', () {
      final ranked = _ids(_ranker('Eminem').rank(songs));
      expect(ranked.last, 'bb-0');
      expect(ranked.take(3), containsAll(['kpss-show', 'em-3', 'em-lazy']));
    });

    test('a song title search puts songs first', () {
      final ranker = _ranker('Lazy Boy', taste: false);
      final order = ranker.orderSections({
        ItemList.albums: ranker.rank(albums),
        ItemList.artists: const [],
        ItemList.songs: ranker.rank([_byId('em-lazy')]),
      });
      expect(order.first, ItemList.songs);
    });
  });

  group('learning from picks', () {
    test('what was picked for the same words comes first next time', () {
      final picks = const SearchPicks().add(
        'lazy b',
        _byId('bb-lazy'),
        at: _now.subtract(const Duration(days: 2)),
      );
      final ranked = _ranker(
        'lazy boy',
        picks: picks,
      ).rank([_byId('em-lazy'), _byId('bb-lazy')]);
      expect(_ids(ranked), ['bb-lazy', 'em-lazy']);
    });

    test('a user who always opens albums sees albums first', () {
      var picks = const SearchPicks();
      for (var i = 0; i < 12; i++) {
        picks = picks.add(
          'artist $i',
          _album('al-$i', 'Album $i', 'Artist $i'),
          at: _now.subtract(Duration(days: i)),
        );
      }
      final ranker = _ranker('Eminem', picks: picks);
      // An artist and an album that both name the words only partly.
      final order = ranker.orderSections({
        ItemList.artists: ranker.rank([_artist('Eminem Tribute Band')]),
        ItemList.albums: ranker.rank([
          _album('al-x', 'Eminem Tribute', 'Various'),
        ]),
      });
      expect(order.first, ItemList.albums);
      expect(
        ranker.kindWeight(ItemList.albums),
        greaterThan(ranker.kindWeight(ItemList.artists)),
      );
    });

    test('old picks fade', () {
      final fresh = const SearchPicks().add(
        'lazy boy',
        _byId('bb-lazy'),
        at: _now,
      );
      final old = const SearchPicks().add(
        'lazy boy',
        _byId('bb-lazy'),
        at: _now.subtract(const Duration(days: 365)),
      );
      expect(
        _ranker('lazy boy', picks: old).score(_byId('bb-lazy')),
        lessThan(_ranker('lazy boy', picks: fresh).score(_byId('bb-lazy'))),
      );
    });

    test('picks survive JSON and keep at most maxPicks', () {
      var picks = const SearchPicks();
      for (var i = 0; i < SearchPicks.maxPicks + 5; i++) {
        picks = picks.add('q $i', _byId('em-0'), at: _now);
      }
      expect(picks.picks, hasLength(SearchPicks.maxPicks));
      final back = SearchPicks.fromJson(picks.toJson());
      expect(back.picks.first, picks.picks.first);
      expect(back.picks.first.query, 'q ${SearchPicks.maxPicks + 4}');
      expect(SearchPicks.fromJson('nonsense').isEmpty, isTrue);
    });
  });

  group('songs from the library copy', () {
    test('adds named songs the server missed, without duplicates', () {
      final merged = withLibraryMatches(
        [_byId('em-0')],
        _library,
        'eminem',
      );
      expect(merged.first.id, 'em-0');
      expect(merged.where((s) => s.id == 'em-0'), hasLength(1));
      expect(merged.map((s) => s.id), contains('em-lazy'));
      expect(merged.map((s) => s.id), contains('kpss-show'));
      expect(merged.map((s) => s.id), isNot(contains('bb-0')));
    });

    test('keeps the server results when there is no copy', () {
      final found = [_byId('em-0')];
      expect(withLibraryMatches(found, null, 'eminem'), same(found));
    });
  });
}
