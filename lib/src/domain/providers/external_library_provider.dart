import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';

const addedToLibraryMessage = 'Saved; it will appear in your library shortly';

/// The actions that change the library with tracks it doesn't have yet. All of
/// them go to Octo, which copies a track before using it.
class ExternalLibrary {
  ExternalLibrary(this._ref);

  final Ref _ref;

  Future<OctoSession?> _session() async {
    final octo = _ref.read(octoProvider.notifier);
    await octo.ready;
    return octo.session;
  }

  Future<bool> _run(Future<void> Function(OctoSession session) action) async {
    final session = await _session();
    if (session == null) return false;
    try {
      await action(session);
      return true;
    } on OctoException catch (error) {
      if (error.error == OctoError.auth) {
        _ref.read(octoProvider.notifier).rejected();
      }
      return false;
    }
  }

  Future<bool> addSong(LibraryItem song) =>
      _run((session) => session.client.star(song.id, starred: true));

  /// Copies the album of [detail], whose tracks are [songs]: as one album when
  /// Octo knows it as one, else track by track.
  Future<bool> addAlbum(CatalogAlbumDetail detail, List<LibraryItem> songs) =>
      _run((session) async {
        final missing = [
          for (final song in songs)
            if (song.octoExternal) song,
        ];
        if (missing.isEmpty) return;
        final id = await session.resolver.albumId(
          detail.album.title,
          detail.album.artistName ?? '',
        );
        if (id != null) return session.client.starAlbum(id);
        for (final song in missing) {
          await session.client.star(song.id, starred: true);
        }
      });

  Future<bool> addToPlaylist(String playlistId, LibraryItem song) =>
      _run((session) => session.client.addToPlaylist(playlistId, song.id));
}

final externalLibraryProvider = Provider<ExternalLibrary>(ExternalLibrary.new);
