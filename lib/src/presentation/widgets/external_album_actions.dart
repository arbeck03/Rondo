import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/external_library_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/core/share/share_client.dart';
import 'package:jplayer/src/domain/providers/server_files_provider.dart';
import 'package:jplayer/src/domain/providers/share_provider.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/playlist_picker_sheet.dart';
import 'package:share_plus/share_plus.dart';

/// What a library album's menu offers, for an album that is only browsed.
List<ContextMenuAction> externalAlbumActions(
  BuildContext context,
  WidgetRef ref,
  CatalogAlbum album,
) {
  // Read now: whatever showed the menu may be gone by the time it is used.
  final source = ref.read(catalogSourceProvider(album.source));
  final external = ref.read(externalPlaybackProvider.notifier);
  final library = ref.read(externalLibraryProvider);
  final files = ref.read(serverFilesProvider);
  final serverFiles = ref.read(serverFilesVisibleProvider);
  final playback = ref.read(playbackProvider.notifier);
  final downloads = ref.read(downloadManagerProvider);
  final shareMaker = ref.read(shareMakerProvider);
  final container = ProviderScope.containerOf(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  void say(String message) => messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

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
        final playlists = await showPlaylistPicker(context, title: album.title);
        if (playlists == null) return;
        await withTracks((detail, songs) async {
          say(S.current.copyingToLibrary);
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
              say(
                S.current.addedSomeToPlaylist(
                  '$added',
                  '${songs.length}',
                  playlist.name,
                ),
              );
              return;
            }
          }
          say(addedToPlaylistsMessage(songs.length, playlists));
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
    if (shareMaker != null)
      action(
        ContextMenuEntry.shareLink,
        Icons.share_outlined,
        'Share link',
        () => withTracks((detail, songs) async {
          try {
            final link = await shareMaker.linkCatalogAlbum(detail, songs);
            await SharePlus.instance.share(
              ShareParams(text: link.toString(), subject: album.title),
            );
          } on ShareException catch (error) {
            say(switch (error.error) {
              ShareError.auth => 'The share service didn’t accept your login',
              ShareError.notSupported => 'This can’t be shared as a link',
              ShareError.unavailable => 'Couldn’t reach the share service',
            });
          } on Object {
            say('Couldn’t make the link');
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
