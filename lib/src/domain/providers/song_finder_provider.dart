import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/core/playlists/song_lines.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_ranking_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// What a search found. `onPhoneOnly`: the server didn't answer, so these are
/// from the phone's own copy of the library.
typedef FoundSongs = ({
  List<LibraryItem> songs,
  List<LibraryItem> albums,
  bool onPhoneOnly,
});

/// Songs to start from; `lately` when they are what was played last instead
/// of what fits the playlist.
typedef SuggestedSongs = ({List<LibraryItem> songs, bool lately});

/// The songs a line of a list may mean. `sure` is false when there are none
/// but the server, which may know more, didn't answer.
typedef LineMatch = ({List<LibraryItem> songs, bool sure});

/// Finds songs of the library to put into a playlist. Only songs the server
/// has: anything else can't be in a playlist.
class SongFinder {
  SongFinder(this._ref);

  static const suggested = 30;
  static const _albums = 10;

  /// How alike two songs are when one is shown under the other: the same
  /// artist, a similar one, or the same style rather than a related one.
  static const _alike = 0.2;
  static const _patience = Duration(seconds: 8);

  final Ref _ref;
  Recommender? _prepared;

  /// The library as it was indexed for [matchLine].
  List<LibraryItem>? _indexed;
  Future<SongLineIndex>? _index;

  bool get _offline => _ref.read(isOfflineProvider);

  static bool _addable(LibraryItem song) =>
      song.kind == ItemKind.song && !song.octoExternal && !song.isRadioStream;

  /// The phone's copy of the library. Not waited for while the server can
  /// answer instead.
  Future<List<LibraryItem>> _library({bool wait = false}) async {
    try {
      if (!wait) return _ref.read(librarySongsProvider).valueOrNull ?? const [];
      return await _ref.read(librarySongsProvider.future).timeout(_patience);
    } on Object {
      return const [];
    }
  }

  Future<FoundSongs> search(String term) async {
    if (_offline) return _searchPhone(term, const OfflineException());
    final client = _ref.read(mediaServerClientProvider);
    final query = SearchQuery(
      term: term,
      libraryId: _ref.read(currentLibraryProvider).valueOrNull?.id,
    );
    try {
      final albums = client
          .searchAlbums(query)
          .then((page) => page.items, onError: (_) => const <LibraryItem>[]);
      final songs = (await client.searchSongs(query)).items;
      return _ranked(
        term,
        withLibraryMatches(songs, await _library(), term),
        await albums,
        onPhoneOnly: false,
      );
    } on Object catch (error) {
      return _searchPhone(term, error);
    }
  }

  Future<FoundSongs> _searchPhone(String term, Object reason) async {
    final library = await _library(wait: true);
    // Without songs of its own the phone can't say that nothing fits.
    if (library.isEmpty) return Future.error(reason);
    return _ranked(
      term,
      withLibraryMatches(const [], library, term),
      _albumsOf(library, term),
      onPhoneOnly: true,
    );
  }

  FoundSongs _ranked(
    String term,
    List<LibraryItem> songs,
    List<LibraryItem> albums, {
    required bool onPhoneOnly,
  }) {
    final recommender = _ref.read(recommenderProvider).valueOrNull;
    final ranker = SearchRanker(
      query: term,
      library: recommender?.library,
      profile: recommender?.profile,
      similarArtists: recommender?.similarArtists ?? const SimilarArtists(),
      picks: _ref.read(searchPicksProvider),
    );
    return (
      songs: [
        for (final found in ranker.rank([...songs.where(_addable)])) found.item,
      ],
      albums: [
        for (final found in ranker.rank([
          for (final album in albums)
            if (!album.octoExternal) album,
        ]))
          found.item,
      ].take(_albums).toList(),
      onPhoneOnly: onPhoneOnly,
    );
  }

  /// Albums put together from [library] whose name or artist fits [term].
  static List<LibraryItem> _albumsOf(List<LibraryItem> library, String term) {
    final key = searchKey(term);
    final songs = <String, List<LibraryItem>>{};
    for (final song in library) {
      if (song.albumId case final id?) (songs[id] ??= []).add(song);
    }
    final albums = <LibraryItem>[];
    for (final MapEntry(key: id, value: inside) in songs.entries) {
      final first = inside.first;
      final album = LibraryItem(
        id: id,
        name: first.albumName ?? '',
        kind: ItemKind.album,
        albumArtist: first.albumArtist,
        albumArtists: first.albumArtists,
        artists: first.albumArtists,
        images: first.images,
        songCount: inside.length,
      );
      if (searchRelevance(key, album) >= 0.45) albums.add(album);
    }
    return albums;
  }

  /// The songs of [album] in its order.
  Future<List<LibraryItem>> songsOf(LibraryItem album) async {
    Object reason = const OfflineException();
    if (!_offline) {
      try {
        final page = await _ref
            .read(mediaServerClientProvider)
            .getSongs(album.id);
        return [...page.items.where(_addable)];
      } on Object catch (error) {
        reason = error;
      }
    }
    final songs = [
      for (final song in await _library(wait: true))
        if (song.albumId == album.id && _addable(song)) song,
    ];
    if (songs.isEmpty) return Future.error(reason);
    return songs..sort((a, b) {
      final disc = (a.discNumber ?? 1).compareTo(b.discNumber ?? 1);
      return disc != 0 ? disc : a.indexNumber.compareTo(b.indexNumber);
    });
  }

  /// Songs that go with [playlist]; without any, or for an empty playlist,
  /// the songs played last.
  Future<SuggestedSongs> suggestions(List<LibraryItem> playlist) async {
    if (playlist.isNotEmpty) {
      final fitting = await _fitting(playlist);
      if (fitting.isNotEmpty) return (songs: fitting, lately: false);
    }
    return (
      songs: await _playedLately({for (final song in playlist) song.id}),
      lately: true,
    );
  }

  Future<List<LibraryItem>> _fitting(List<LibraryItem> playlist) async {
    final inside = {for (final song in playlist) song.id};
    final songs = [...playlist.where(_addable)];
    if (songs.isEmpty) return const [];
    // From all over the playlist, not only its end.
    final seeds = [
      for (var i = 0; i < 5 && i < songs.length; i++)
        songs[songs.length <= 5 ? i : i * (songs.length - 1) ~/ 4],
    ];
    Recommender? recommender;
    try {
      recommender = await _ref
          .read(recommenderProvider.future)
          .timeout(_patience);
    } on Object catch (error) {
      debugPrint('[AddSongs] recommender unavailable: $error');
    }
    if (recommender != null) {
      await _prepare(recommender);
      final fitting = recommender.continueFrom(
        seeds: seeds,
        pool: recommender.library.songs.where(_addable),
        exclude: inside,
        excludeKeys: {for (final song in songs) ?recommender.keyOf(song)},
        count: suggested,
      );
      if (fitting.isNotEmpty) return fitting;
    }
    if (_offline) return const [];
    final mixes = await Future.wait([
      for (final seed in seeds.take(3)) _mixOf(seed),
    ]);
    return mergeInfinitePlayMixes(
      [
        for (final mix in mixes) [...mix.where(_addable)],
      ],
      exclude: inside,
      limit: suggested,
    );
  }

  /// Works out what the recommender needs to know about every song, a few
  /// milliseconds at a time: done in one go, the first tick in a large
  /// library would freeze the screen.
  Future<void> _prepare(Recommender recommender) async {
    if (identical(_prepared, recommender)) return;
    final watch = Stopwatch()..start();
    for (final song in recommender.library.songs) {
      recommender.keyOf(song);
      recommender.library.styleOf(song);
      if (watch.elapsedMilliseconds < 4) continue;
      await Future<void>.delayed(Duration.zero);
      watch.reset();
    }
    _prepared = recommender;
  }

  /// Library songs like [song], best first, without [exclude]. Empty when
  /// nothing is really alike.
  Future<List<LibraryItem>> similarTo(
    LibraryItem song, {
    Iterable<LibraryItem> exclude = const [],
    int count = 10,
  }) async {
    final ids = {song.id, for (final item in exclude) item.id};
    final recommender = _ref.read(recommenderProvider).valueOrNull;
    if (recommender != null) {
      await _prepare(recommender);
      final alike = [
        for (final (song: other, score: _, isNew: _) in recommender.rank(
          seeds: [song],
          pool: recommender.library.songs.where(
            (other) => recommender.similarity(song, other) >= _alike,
          ),
          exclude: ids,
          excludeKeys: {for (final item in exclude) ?recommender.keyOf(item)},
        ))
          if (_addable(other)) other,
      ];
      if (alike.isNotEmpty) {
        // Not all by one artist while others fit too.
        final perArtist = <String?, int>{};
        final first = <LibraryItem>[];
        final rest = <LibraryItem>[];
        for (final other in alike) {
          final artist = recommender.mainArtistOf(other);
          final n = perArtist.update(artist, (n) => n + 1, ifAbsent: () => 1);
          (n <= 2 ? first : rest).add(other);
        }
        return [...first, ...rest].take(count).toList();
      }
    }
    if (_offline) return const [];
    return [
      for (final other in await _mixOf(song))
        if (_addable(other) && !ids.contains(other.id)) other,
    ].take(count).toList();
  }

  /// The songs [line] of a list means: from the phone's copy of the library,
  /// and from the server what that doesn't have. [askServer] is for when it
  /// is known not to answer.
  Future<LineMatch> matchLine(String line, {bool askServer = true}) async {
    final library = await _library(wait: true);
    if (!identical(library, _indexed) || _index == null) {
      _indexed = library;
      _index = SongLineIndex.inSteps(library.where(_addable));
    }
    final index = await _index!;
    final songs = index.find(line);
    if (songs.isNotEmpty) return (songs: songs, sure: true);
    if (_offline) return (songs: songs, sure: !index.isEmpty);
    if (!askServer) return (songs: songs, sure: false);
    try {
      for (final term in SongLineIndex.termsOf(line)) {
        final page = await _ref
            .read(mediaServerClientProvider)
            .searchSongs(
              SearchQuery(
                term: term,
                libraryId: _ref.read(currentLibraryProvider).valueOrNull?.id,
              ),
            )
            .timeout(_patience);
        final found = SongLineIndex(page.items.where(_addable)).find(line);
        if (found.isNotEmpty) return (songs: found, sure: true);
      }
      return (songs: songs, sure: true);
    } on Object catch (error) {
      debugPrint('[AddSongs] line not looked up: $error');
      return (songs: songs, sure: false);
    }
  }

  Future<List<LibraryItem>> _mixOf(LibraryItem song) async {
    try {
      return await _ref
          .read(mediaServerClientProvider)
          .getInstantMix(song.id, limit: suggested)
          .timeout(_patience);
    } on Object catch (error) {
      debugPrint('[AddSongs] no mix: $error');
      return const [];
    }
  }

  Future<List<LibraryItem>> _playedLately(Set<String> inside) async {
    final history = _ref.read(playHistoryDatabaseProvider);
    try {
      final last = (await history.lastPlays()).entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final ids = [
        for (final play in last)
          if (!inside.contains(play.key)) play.key,
      ].take(suggested * 3).toList();
      final known = await history.playedSongsByIds(ids);
      final library = {for (final song in await _library()) song.id: song};
      final songs = [
        for (final id in ids)
          // A song that left the library can't be added.
          if (library.isEmpty ? known[id] : library[id] case final song?
              when _addable(song))
            song,
      ];
      if (songs.isNotEmpty) return songs.take(suggested).toList();
    } on Object catch (error) {
      debugPrint('[AddSongs] history unreadable: $error');
    }
    if (_offline) return const [];
    // Nothing played on this phone yet: what the server remembers.
    try {
      final page = await _ref
          .read(mediaServerClientProvider)
          .getAllSongs(
            LibraryQuery(
              libraryId: _ref.read(currentLibraryProvider).valueOrNull?.id,
              sort: ItemSort.datePlayed,
              direction: SortDirection.descending,
              filters: const {ItemFilterFlag.played},
              limit: suggested,
            ),
          )
          .timeout(_patience);
      return [
        for (final song in page.items)
          if (_addable(song) && !inside.contains(song.id)) song,
      ];
    } on Object {
      return const [];
    }
  }
}

final songFinderProvider = Provider<SongFinder>(SongFinder.new);
