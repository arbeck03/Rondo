import 'package:jplayer/src/domain/models/models.dart';

/// The songs ticked to be added to a playlist, in the order they were ticked.
class SongBasket {
  SongBasket({Iterable<String> inside = const []}) : _inside = {...inside};

  /// What the playlist already holds; these can't be ticked.
  final Set<String> _inside;
  final _ticked = <String, LibraryItem>{};

  List<LibraryItem> get songs => [..._ticked.values];
  int get length => _ticked.length;
  bool get isEmpty => _ticked.isEmpty;

  bool has(String id) => _ticked.containsKey(id);
  bool isInside(String id) => _inside.contains(id);

  /// Whether [song] is ticked now.
  bool toggle(LibraryItem song) {
    if (isInside(song.id)) return false;
    if (_ticked.remove(song.id) != null) return false;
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
      _ticked.remove(song.id);
    }
  }
}
