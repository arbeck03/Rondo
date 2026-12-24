import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';

String _keyOf(String genre) => genre.trim().toLowerCase();

/// An album for every genre of [albums], by the genre's name in small
/// letters. The genres choose from the one with the most albums down, each
/// the first album by name whose cover none before it has; one that has only
/// taken covers shows its first album. A genre without covers isn't in it.
///
/// It depends on the library alone, so another order of the list or another
/// visit changes nothing.
Map<String, LibraryItem> genreCoversOf(Iterable<HistoryAlbum> albums) {
  final byGenre = <String, List<LibraryItem>>{};
  for (final album in albums) {
    final genres = {
      for (final genre in album.item.genres) _keyOf(genre),
      for (final song in album.songs)
        for (final genre in song.genres) _keyOf(genre),
    };
    for (final genre in genres) {
      (byGenre[genre] ??= []).add(album.item);
    }
  }
  final genres = byGenre.keys.toList()
    ..sort((a, b) {
      final byCount = byGenre[b]!.length.compareTo(byGenre[a]!.length);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
  final taken = <String>{};
  final covers = <String, LibraryItem>{};
  for (final genre in genres) {
    final withCover = [
      for (final album in byGenre[genre]!)
        if (album.images.hasCover) album,
    ];
    if (withCover.isEmpty) continue;
    withCover.sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName != 0 ? byName : a.id.compareTo(b.id);
    });
    final album = withCover.firstWhere(
      (album) => !taken.contains(_coverOf(album)),
      orElse: () => withCover.first,
    );
    taken.add(_coverOf(album));
    covers[genre] = album;
  }
  return covers;
}

String _coverOf(LibraryItem album) =>
    album.images.primary ?? album.images.albumPrimary ?? album.id;

/// From the songs the phone already has, so the list asks the server nothing.
final _genreCoversProvider = Provider<Map<String, LibraryItem>>(
  (ref) => genreCoversOf(
    (ref.watch(libraryAlbumsProvider).valueOrNull ?? const {}).values,
  ),
);

/// The album whose cover stands for the genre called this in the list of
/// genres, or null when there is none to show.
final ProviderFamily<LibraryItem?, String> genreCoverProvider =
    Provider.family<LibraryItem?, String>(
      (ref, genre) => ref.watch(
        _genreCoversProvider.select((covers) => covers[_keyOf(genre)]),
      ),
    );
