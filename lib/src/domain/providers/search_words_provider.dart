import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/search/plain_words.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/play_history_signals.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';

final _libraryGenresProvider = Provider<Set<String>>((ref) {
  final songs = ref.watch(librarySongsProvider).valueOrNull ?? const [];
  return {for (final song in songs) ...song.genres};
});

/// The chips taken off the search in words, for the words they came from.
/// Taking off the last one, or [PlainWordsEdit.asWords], searches normally.
class PlainWordsEdit {
  const PlainWordsEdit({
    this.query = '',
    this.removed = const {},
    this.asWords = false,
  });

  final String query;
  final Set<SmartField> removed;
  final bool asWords;
}

final plainWordsEditProvider = StateProvider<PlainWordsEdit>(
  (ref) => const PlainWordsEdit(),
);

/// What is searched for, read as rules (board `Ask`); null for a normal
/// search.
final AutoDisposeProvider<PlainWords?> plainWordsProvider =
    Provider.autoDispose<PlainWords?>((ref) {
      final query = ref.watch(searchProvider)?.trim() ?? '';
      if (query.isEmpty) return null;
      // Only what can be answered: without the songs it stays a search.
      if (ref.watch(librarySongsProvider).valueOrNull?.isEmpty ?? true) {
        return null;
      }
      final words = readPlainWords(
        query,
        genres: ref.watch(_libraryGenresProvider),
      );
      final edit = ref.watch(plainWordsEditProvider);
      if (words == null || edit.query != query) return words;
      if (edit.asWords) return null;
      final left = [
        for (final rule in words.rules)
          if (!edit.removed.contains(rule.field)) rule,
      ];
      return left.isEmpty ? null : PlainWords(left, sort: words.sort);
    });

class _LibraryCatalog implements SongCatalog {
  const _LibraryCatalog(this.songs);

  final List<LibraryItem> songs;

  @override
  Stream<CatalogPage> candidates(
    SmartRules rules, {
    required int maxScanned,
  }) => Stream.value(CatalogPage(songs: songs, scanned: songs.length));
}

class _NoPlaylists implements PlaylistMembership {
  const _NoPlaylists();

  @override
  Future<List<LibraryItem>> songsOf(String playlistId) async => const [];
}

/// The songs that fit [plainWordsProvider], worked out on this computer.
final AutoDisposeFutureProvider<List<LibraryItem>> plainWordsSongsProvider =
    FutureProvider.autoDispose<List<LibraryItem>>((ref) async {
      final words = ref.watch(plainWordsProvider);
      if (words == null) return const [];
      final query = ref.read(searchProvider)?.trim() ?? '';
      final songs = await ref.watch(librarySongsProvider.future);
      final result =
          await SmartEvaluator(
            catalog: _LibraryCatalog(songs),
            signals: PlayHistorySignals(ref.read(playHistoryDatabaseProvider)),
            playlists: const _NoPlaylists(),
          ).evaluate(
            words.smartRules,
            // The same words give the same order.
            seed:
                query.codeUnits.fold(7, (sum, unit) => sum * 31 + unit) %
                (1 << 31),
          );
      return result.songs;
    });

/// The words of [line] around [query], short enough for one row:
/// "…harbor kept its lights on…".
String lineAround(String line, String query, {int length = 34}) {
  if (line.length <= length) return line;
  final at = line.toLowerCase().indexOf(query.toLowerCase());
  final words = line.split(' ');
  // Whole words, starting one before the match.
  var start = 0;
  var offset = 0;
  for (final (index, word) in words.indexed) {
    if (offset + word.length >= at) {
      start = index > 0 ? index - 1 : 0;
      break;
    }
    offset += word.length + 1;
  }
  var end = start;
  var text = '';
  while (end < words.length &&
      (end - start < 2 || '$text ${words[end]}'.length <= length)) {
    text = text.isEmpty ? words[end] : '$text ${words[end]}';
    end++;
  }
  while (start > 0 && '${words[start - 1]} $text'.length <= length) {
    start--;
    text = '${words[start]} $text';
  }
  return '${start > 0 ? '…' : ''}$text${end < words.length ? '…' : ''}';
}

/// Songs saved on this computer whose lyrics hold [words]: the server can't be
/// asked for lyrics by their words.
final AutoDisposeFutureProviderFamily<List<LyricsMatch>, String>
lyricsMatchesProvider = FutureProvider.autoDispose
    .family<List<LyricsMatch>, String>((ref, words) async {
      final query = words.trim();
      if (query.length < 3) return const [];
      var typedOn = false;
      ref.onDispose(() => typedOn = true);
      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (typedOn) return const [];
      final found = await ref
          .watch(downloadDatabaseProvider)
          .searchLyrics(query);
      return [
        for (final (:song, :line, :at) in found)
          (song: song, line: lineAround(line, query, length: 60), at: at),
      ];
    });

/// [lyricsMatchesProvider] with the filters of the search page.
final AutoDisposeProviderFamily<List<LyricsMatch>, String>
shownLyricsMatchesProvider = Provider.autoDispose
    .family<List<LyricsMatch>, String>((ref, words) {
      final filters = ref.watch(searchFiltersProvider);
      final saved = ref.watch(downloadedIdsProvider);
      final found =
          ref.watch(lyricsMatchesProvider(words)).valueOrNull ??
          const <LyricsMatch>[];
      return [
        for (final match in found)
          if (filters.matches(match.song, saved)) match,
      ];
    });

/// A name in the library spelled almost like the search, for "Did you mean".
final AutoDisposeProvider<String?> searchSuggestionProvider =
    Provider.autoDispose<String?>((ref) {
      final query = ref.watch(searchProvider)?.trim() ?? '';
      final songs = ref.watch(librarySongsProvider).valueOrNull ?? const [];
      return closestName(query, {
        for (final song in songs) ...[
          for (final artist in song.effectiveArtists) artist.name,
          ?song.albumName,
          song.name,
        ],
      });
    });
