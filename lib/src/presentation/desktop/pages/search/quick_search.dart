import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/recommendations/listening_graph.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/offline_search.dart';

/// How long typing pauses before the server is asked.
@visibleForTesting
const quickSearchPause = Duration(milliseconds: 220);

/// The most rows the panel shows.
const quickSearchRows = 6;

/// The most songs it shows for a line of their lyrics.
const quickLyricsRows = 2;

/// What the server finds for the words in the search field, most likely
/// first and before any filter. Only the user's own server is asked: the
/// catalogue waits for the results page.
final AutoDisposeFutureProviderFamily<List<LibraryItem>, String>
quickSearchProvider = FutureProvider.autoDispose
    .family<List<LibraryItem>, String>((ref, words) async {
      final query = words.trim();
      if (query.isEmpty) return const [];
      if (ref.watch(deskOfflineProvider)) {
        final saved = ref.watch(savedSearchProvider(query));
        return [...saved.albums.take(quickSearchRows ~/ 2), ...saved.songs];
      }
      var typedOn = false;
      ref.onDispose(() => typedOn = true);
      await Future<void>.delayed(quickSearchPause);
      if (typedOn) return const [];

      final client = ref.read(mediaServerClientProvider);
      final library = (await ref.read(currentLibraryProvider.future))?.id;
      if (typedOn) return const [];
      final search = SearchQuery(term: query, libraryId: library);
      Future<List<LibraryItem>> found(Future<LibraryPage> page) async {
        try {
          return (await page).items;
        } on Object {
          return const [];
        }
      }

      final lists = await Future.wait([
        found(client.searchSongs(search)),
        found(client.searchAlbums(search)),
        found(
          client.searchArtists(
            SearchQuery(
              term: query,
              libraryId: library,
              artistScope: ref.read(effectiveArtistScopeProvider),
            ),
          ),
        ),
        if (ref.read(serverCapabilitiesProvider).playlistSearch)
          found(client.searchPlaylists(search)),
      ]);
      if (typedOn) return const [];
      final recommender = ref.read(recommenderProvider).valueOrNull;
      final ranker = SearchRanker(
        query: query,
        library: recommender?.library,
        profile: recommender?.profile,
        similarArtists: recommender?.similarArtists ?? const SimilarArtists(),
        picks: ref.read(searchPicksProvider),
      );
      final ranked = [
        for (final list in lists) ...ranker.rank(list),
      ]..sort((a, b) => b.score.compareTo(a.score));
      return [for (final entry in ranked) entry.item];
    });

/// The panel's rows: the finds the filters let through.
final AutoDisposeProviderFamily<AsyncValue<List<LibraryItem>>, String>
quickResultsProvider = Provider.autoDispose
    .family<AsyncValue<List<LibraryItem>>, String>((ref, words) {
      final filters = ref.watch(searchFiltersProvider);
      final saved = ref.watch(downloadedIdsProvider);
      return ref
          .watch(quickSearchProvider(words))
          .whenData(
            (items) => items
                .where((item) => filters.matches(item, saved))
                .take(quickSearchRows)
                .toList(),
          );
    });

/// The songs with the words in their lyrics; offline only the saved ones.
final AutoDisposeProviderFamily<List<LyricsMatch>, String>
deskLyricsMatchesProvider = Provider.autoDispose
    .family<List<LyricsMatch>, String>((ref, words) {
      final found = ref.watch(shownLyricsMatchesProvider(words));
      if (!ref.watch(deskOfflineProvider)) return found;
      final saved = ref.watch(downloadedIdsProvider);
      return [
        for (final match in found)
          if (saved.contains(match.song)) match,
      ];
    });
