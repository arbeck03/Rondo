import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/add_to_playlist_dialog.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';

/// The bar above the songs table while songs are selected: what can be done
/// to all of them at once.
class SongSelectionBar extends ConsumerWidget {
  const SongSelectionBar({
    required this.songs,
    required this.onClear,
    super.key,
  });

  final List<LibraryItem> songs;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final playback = ref.read(playbackProvider.notifier);
    void say(String message) {
      if (context.mounted) showDeskToast(context, message);
    }

    Future<void> queue({required bool next}) async {
      final done = next
          ? await playback.playNextAll(songs)
          : await playback.addAllToQueue(songs);
      say(done ? (next ? s.playingNext : s.addedToQueue) : s.couldNotQueue);
      onClear();
    }

    Future<void> addToPlaylist() async {
      final playlists = await showAddToPlaylistDialog(
        context,
        title: s.addSongsToPlaylist(songs.length),
        songIds: [for (final song in songs) song.id],
      );
      if (playlists == null || playlists.isEmpty) return;
      final client = ref.read(mediaServerClientProvider);
      try {
        for (final playlist in playlists) {
          await client.addPlaylistItems(
            playlistId: playlist.id,
            itemIds: [for (final song in songs) song.id],
          );
          ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
        }
        say(
          playlists.length == 1
              ? s.addedToPlaylist(playlists.single.name)
              : s.addedToPlaylists(playlists.length),
        );
        onClear();
      } on Object {
        say(s.couldNotAddToPlaylist);
      }
    }

    Future<void> download() async {
      final manager = ref.read(downloadManagerProvider);
      for (final song in songs) {
        await manager.downloadSong(song);
      }
      onClear();
    }

    Future<void> favourite() async {
      final client = ref.read(mediaServerClientProvider);
      try {
        for (final song in songs) {
          await client.setFavorite(song.id, favorite: true);
          syncQueuedFavourite(ref, song.id, true);
        }
        ref.invalidate(favouriteSongsProvider);
        ref.read(favouritesChangedProvider.notifier).state++;
        onClear();
      } on Object {
        say(s.couldNotFavourite);
      }
    }

    Widget action(String label, DeskIcons icon, Future<void> Function() run) =>
        DeskPressable(
          onPressed: () => unawaited(run()),
          builder: (context, hovered) => Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: hovered ? hoverFill(palette) : null,
              borderRadius: BorderRadius.circular(DeskRadius.button),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                DeskIcon(icon, size: 17, color: palette.text),
                Text(
                  label,
                  style: DeskText.button.copyWith(color: palette.text),
                ),
              ],
            ),
          ),
        );

    return Semantics(
      container: true,
      label: s.songsSelected(songs.length),
      child: Container(
        height: 50,
        padding: const EdgeInsets.only(left: 16, right: 10),
        decoration: BoxDecoration(
          color: palette.selection,
          borderRadius: BorderRadius.circular(DeskRadius.menu),
          border: Border.all(color: palette.selectionLine),
        ),
        child: Row(
          spacing: 14,
          children: [
            Text(
              s.songsSelected(songs.length),
              style: DeskText.button.copyWith(color: palette.accent),
            ),
            action(s.playNext, DeskIcons.playNext, () => queue(next: true)),
            action(s.addToQueue, DeskIcons.plus, () => queue(next: false)),
            action(s.addToPlaylist, DeskIcons.lines, addToPlaylist),
            action(s.download, DeskIcons.download, download),
            action(s.favourite, DeskIcons.heart, favourite),
            const Spacer(),
            DeskIconButton(
              icon: DeskIcons.close,
              label: s.clearSelection,
              iconSize: 18,
              onPressed: onClear,
            ),
          ],
        ),
      ),
    );
  }
}
