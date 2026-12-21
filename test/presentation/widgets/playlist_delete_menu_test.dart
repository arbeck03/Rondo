import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';

void main() {
  LibraryItem playlist(String id, {bool readOnly = false}) => LibraryItem(
    id: id,
    name: 'Mine',
    kind: ItemKind.playlist,
    readOnly: readOnly,
  );

  test('only server playlists the user owns can be deleted', () {
    expect(canDeletePlaylist(playlist('pl-1')), isTrue);
    expect(canDeletePlaylist(playlist('pl-2', readOnly: true)), isFalse);
    expect(
      canDeletePlaylist(playlist(EphemeralPlaylistId.likedSongs('u'))),
      isFalse,
    );
    expect(
      canDeletePlaylist(playlist(EphemeralPlaylistId.smart('rules'))),
      isFalse,
    );
    expect(
      canDeletePlaylist(
        playlist(EphemeralPlaylistId.dailyMix('daily-1', DateTime(2026))),
      ),
      isFalse,
    );
  });

  test('the playlist menu offers Delete in lists and on its own page', () {
    for (final scope in [
      ContextMenuScope.browse,
      ContextMenuScope.playlistPage,
    ]) {
      expect(
        contextMenuEntries(playlist('pl-1'), scope),
        contains(ContextMenuEntry.deletePlaylist),
      );
    }
  });
}
