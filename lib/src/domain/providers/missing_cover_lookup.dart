import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/full_album_provider.dart';

/// Deezer's cover for [item]'s album (an album, or a song's album), for when
/// the server has none of its own: the album with the same artist and title,
/// edition notes and all, else the same title without them. Null when
/// Discover is off, the app is offline or Deezer has no such album.
Future<Uri?> deezerCoverFor(Ref ref, LibraryItem item) async {
  final deezer = ref
      .read(catalogSourcesProvider)
      .whereType<DeezerCatalogSource>()
      .firstOrNull;
  if (deezer == null) return null;
  final album = item.kind == ItemKind.album;
  final title = (album ? item.name : item.albumName ?? '').trim();
  final artist = (item.albumArtist ?? item.artistLabel).trim();
  if (title.isEmpty || artist.isEmpty) return null;
  final found = closestCatalogAlbum(
    await _queue.run(() => deezer.searchAlbums('$artist $title', limit: 25)),
    title: title,
    artist: artist,
    songCount: 0,
  );
  final url = found?.coverUrl;
  return url == null || url.isEmpty ? null : Uri.tryParse(url);
}

/// A screen of albums without covers asks for many at once: five searches at
/// a time stays well under Deezer's 40 requests per 5 seconds while avoiding
/// queueing timeouts on large lists.
final _queue = _Queue(5);

class _Queue {
  _Queue(this.width);

  final int width;
  int _running = 0;
  final Queue<Completer<void>> _waiting = Queue();

  Future<T> run<T>(Future<T> Function() task) async {
    if (_running >= width) {
      final turn = Completer<void>();
      _waiting.add(turn);
      await turn.future;
    } else {
      _running++;
    }
    try {
      return await task();
    } finally {
      if (_waiting.isNotEmpty) {
        _waiting.removeFirst().complete();
      } else {
        _running--;
      }
    }
  }
}
