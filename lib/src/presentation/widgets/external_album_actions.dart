import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/external_library_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/server_files_provider.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/playlist_picker_sheet.dart';

/// What a library album's menu offers, for an album that is only browsed.
///
/// [notify] and [pickPlaylists] replace the phone's snack bar and playlist
/// sheet, as the desktop app's notices and dialog.
List<ContextMenuAction> externalAlbumActions(
  BuildContext context,
  WidgetRef ref,
  CatalogAlbum album, {
  void Function(String message)? notify,
  Future<List<LibraryItem>?> Function(BuildContext context)? pickPlaylists,
}) {
  // Read now: whatever showed the menu may be gone by the time it is used.
  final source = ref.read(catalogSourceProvider(album.source));
  final external = ref.read(externalPlaybackProvider.notifier);
  final library = ref.read(externalLibraryProvider);
  final files = ref.read(serverFilesProvider);
  final serverFiles = ref.read(serverFilesVisibleProvider);
  final playback = ref.read(playbackProvider.notifier);
  final downloads = ref.read(downloadManagerProvider);
  final container = ProviderScope.containerOf(context);
  final messenger = notify == null ? ScaffoldMessenger.maybeOf(context) : null;
  void say(String message) {
    if (notify != null) return notify(message);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> withTracks(
    Future<void> Function(CatalogAlbumDetail detail, List<LibraryItem> songs)
    action,
  ) async {
    final CatalogAlbumDetail? detail;
    try {
      detail = await source?.album(album.id);
    } on Object {
      say('Could not load "${album.title}"');
      return;
    }
    if (detail == null) return;
    final songs = await external.albumItems(detail);
    if (songs.isEmpty) return;
    await action(detail, songs);
  }

  ContextMenuAction action(
    ContextMenuEntry entry,
    IconData icon,
    String label,
    Future<void> Function() run,
  ) => ContextMenuAction(
    entry: entry,
    icon: Icon(icon),
    label: Text(label),
    run: run,
  );

  Future<void> queue({required bool next}) => withTracks((detail, songs) async {
    final set = external.setItemOf(detail);
    final queued = next
        ? await playback.playNextAll(songs, set: set)
        : await playback.addAllToQueue(songs, set: set);
    say(
      !queued
          ? 'Could not queue ${album.title}'
          : (next ? 'Playing next' : 'Added to queue'),
    );
  });

  return [
    action(
      ContextMenuEntry.play,
      Icons.play_arrow,
      'Play album',
      () => withTracks(
        (detail, songs) => playback.play(
          songs.first,
          songs,
          external.setItemOf(detail),
        ),
      ),
    ),
    action(
      ContextMenuEntry.playNext,
      Icons.playlist_play,
      'Play next',
      () => queue(next: true),
    ),
    action(
      ContextMenuEntry.addToQueue,
      Icons.playlist_add,
      'Add to queue',
      () => queue(next: false),
    ),
    if (serverFiles)
      action(
        ContextMenuEntry.downloadToServer,
        Icons.cloud_download_outlined,
        'Download to server',
        () => withTracks((detail, songs) async {
          if (!songs.any((song) => song.octoExternal)) {
            return say('You already have every song of this album');
          }
          final result = await files.downloadSongs(songs);
          say(
            result.started > 0
                ? serverDownloadMessage(result.started, failed: result.failed)
                : 'Could not download "${album.title}" to the server',
          );
        }),
      )
    else
      action(
        ContextMenuEntry.addToLibrary,
        Icons.library_add_outlined,
        'Add to library',
        () => withTracks((detail, songs) async {
          say(
            await library.addAlbum(detail, songs)
                ? addedToLibraryMessage
                : 'Could not add "${album.title}"',
          );
        }),
      ),
    action(
      ContextMenuEntry.addToPlaylist,
      Icons.playlist_add_check,
      'Add to playlist',
      () async {
        if (!context.mounted) return;
        final playlists = pickPlaylists != null
            ? await pickPlaylists(context)
            : switch (await showPlaylistPicker(context)) {
                final playlist? => [playlist],
                null => null,
              };
        if (playlists == null || playlists.isEmpty) return;
        await withTracks((detail, songs) async {
          say('Copying to your library…');
          for (final playlist in playlists) {
            var added = 0;
            for (final song in songs) {
              final ok = song.octoExternal
                  ? await library.addToPlaylist(playlist.id, song)
                  : await _addOwned(container, playlist.id, song);
              if (!ok) break;
              added++;
            }
            if (added < songs.length) {
              return say('Added $added of ${songs.length} songs to playlist');
            }
          }
          say(
            playlists.length == 1
                ? 'Added ${songs.length} songs to playlist'
                : 'Added to ${playlists.length} playlists',
          );
        });
      },
    ),
    action(
      ContextMenuEntry.download,
      JPlayer.download,
      'Download',
      () => withTracks((detail, songs) async {
        say('Downloading ${songs.length} songs');
        // One at a time: each external one is a fetch from Octo.
        final queued = container.read(queuedDownloadsProvider.notifier)
          ..update((ids) => {...ids, for (final song in songs) song.id});
        for (final song in songs) {
          await downloads.downloadSong(song);
          queued.update((ids) => {...ids}..remove(song.id));
        }
      }),
    ),
  ];
}

Future<bool> _addOwned(
  ProviderContainer container,
  String playlistId,
  LibraryItem song,
) async {
  try {
    await container
        .read(mediaServerClientProvider)
        .addPlaylistItems(playlistId: playlistId, itemIds: [song.id]);
    return true;
  } on Object {
    return false;
  }
}
