import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/search/library_search_index.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Precomputed local search engine over [librarySongsProvider], kept alive as
/// long as the library snapshot stays the same and disposed cleanly on change.
final librarySearchEngineProvider = Provider<LibrarySearchEngine?>((ref) {
  final songs = ref.watch(librarySongsProvider).valueOrNull;
  if (songs == null || songs.isEmpty) return null;
  final engine = LibrarySearchEngine(songs);
  ref.onDispose(engine.dispose);
  return engine;
});

/// Cached library/profile aggregates shared across search queries until the
/// recommender refreshes.
final _searchRankerStatsProvider = Provider<SearchRankerStats>((ref) {
  final recommender = ref.watch(recommenderProvider).valueOrNull;
  return SearchRankerStats(
    library: recommender?.library,
    profile: recommender?.profile,
    similarArtists: recommender?.similarArtists ?? const SimilarArtists(),
  );
});

/// What the user opened or played from search results on this server, kept
/// in preferences. Unlike the search history it is never shown; it only
/// orders later results.
class SearchPicksNotifier extends Notifier<SearchPicks> {
  SharedPreferences? _prefs;
  late String _key;

  @override
  SearchPicks build() {
    _prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
    _key = 'search_picks.${ref.watch(currentServerIdProvider) ?? ''}';
    final stored = _prefs?.getString(_key);
    if (stored == null) return const SearchPicks();
    try {
      return SearchPicks.fromJson(jsonDecode(stored));
    } on Object {
      return const SearchPicks();
    }
  }

  void add(String query, LibraryItem item) {
    if (item.octoExternal) return;
    final next = state.add(query, item);
    if (identical(next, state)) return;
    state = next;
    _prefs?.setString(_key, jsonEncode(next.toJson())).ignore();
  }
}

final searchPicksProvider = NotifierProvider<SearchPicksNotifier, SearchPicks>(
  SearchPicksNotifier.new,
);

/// The ranker for the words being searched for. It uses the taste profile
/// when the recommender is ready (and turned on) and never waits for it:
/// results are ranked by the words and earlier picks until then.
final AutoDisposeProvider<SearchRanker> searchRankerProvider =
    Provider.autoDispose<SearchRanker>((ref) {
      final query = ref.watch(searchProvider)?.trim() ?? '';
      final recommender = ref.watch(recommenderProvider).valueOrNull;
      final stats = ref.watch(_searchRankerStatsProvider);
      return SearchRanker(
        query: query,
        library: recommender?.library,
        profile: recommender?.profile,
        similarArtists: recommender?.similarArtists ?? const SimilarArtists(),
        picks: ref.watch(searchPicksProvider),
        stats: stats,
      );
    });
