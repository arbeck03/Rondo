import 'package:jplayer/src/domain/models/models.dart';

/// The songs ticked to be added to a playlist, in the order they were ticked,
/// and the similar songs shown under them.
class SongBasket {
  SongBasket({Iterable<String> inside = const []}) : _inside = {...inside};

  /// What the playlist already holds; these can't be ticked.
  final Set<String> _inside;
  final _ticked = <String, LibraryItem>{};

  /// Similar songs by the song they were found for.
  final _similar = <String, List<LibraryItem>>{};

  List<LibraryItem> get songs => [..._ticked.values];
  int get length => _ticked.length;
  bool get isEmpty => _ticked.isEmpty;

  bool has(String id) => _ticked.containsKey(id);
  bool isInside(String id) => _inside.contains(id);

  /// Whether [song] is ticked now.
  bool toggle(LibraryItem song) {
    if (isInside(song.id)) return false;
    if (_ticked.remove(song.id) != null) {
      _dropSimilar(song.id);
      return false;
    }
    _ticked[song.id] = song;
    return true;
  }

  /// Ticks those of [songs] that aren't yet.
  void tickAll(Iterable<LibraryItem> songs) {
    for (final song in songs) {
      if (!isInside(song.id)) _ticked.putIfAbsent(song.id, () => song);
    }
  }

  void untickAll(Iterable<LibraryItem> songs) {
    for (final song in songs) {
      if (_ticked.remove(song.id) != null) _dropSimilar(song.id);
    }
  }

  /// The songs shown under [id].
  List<LibraryItem> similarTo(String id) => _similar[id] ?? const [];

  /// Every song that is ticked or has something to do with one that is.
  Set<String> get known => {
    ..._inside,
    ..._ticked.keys,
    ..._similar.keys,
    for (final songs in _similar.values)
      for (final song in songs) song.id,
  };

  /// Shows the first [count] of [songs] under [song], without repeating any.
  void showSimilar(
    LibraryItem song,
    Iterable<LibraryItem> songs, {
    int count = 3,
  }) {
    if (!has(song.id) || _similar.containsKey(song.id)) return;
    final known = this.known;
    final fresh = [
      for (final similar in songs)
        if (known.add(similar.id)) similar,
    ];
    if (fresh.isNotEmpty) _similar[song.id] = fresh.take(count).toList();
  }

  /// Takes away what is under [id], unless one of those is ticked.
  void _dropSimilar(String id) {
    if (_anyTickedUnder(id)) return;
    for (final song in _similar.remove(id) ?? const <LibraryItem>[]) {
      _dropSimilar(song.id);
    }
  }

  bool _anyTickedUnder(String id) =>
      similarTo(id).any((song) => has(song.id) || _anyTickedUnder(song.id));
}
