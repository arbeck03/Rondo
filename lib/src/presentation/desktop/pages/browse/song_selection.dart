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
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/add_to_playlist_dialog.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';

/// The songs picked in a table, in the order they were picked.
class SongSelection extends ChangeNotifier {
  final _songs = <String, LibraryItem>{};

  List<LibraryItem> get songs => _songs.values.toList();
  bool get isNotEmpty => _songs.isNotEmpty;
  bool contains(LibraryItem song) => _songs.containsKey(song.id);

  void toggle(LibraryItem song) {
    if (_songs.remove(song.id) == null) _songs[song.id] = song;
    notifyListeners();
  }

  void addAll(Iterable<LibraryItem> songs) {
    for (final song in songs) {
      _songs[song.id] = song;
    }
    notifyListeners();
  }

  void clear() {
    _songs.clear();
    notifyListeners();
  }
}

/// The bar over the songs table while songs are selected: what can be done
/// to all of them at once.
class SongSelectionBar extends ConsumerWidget {
  const SongSelectionBar({required this.selection, super.key});

  final SongSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: selection,
    builder: (context, _) => selection.isNotEmpty
        ? _bar(context, ref, selection.songs)
        : const SizedBox.shrink(),
  );

  Widget _bar(BuildContext context, WidgetRef ref, List<LibraryItem> songs) {
    final onClear = selection.clear;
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
          final adding = await skipSongsThere(ref, playlist.id, songs);
          if (adding.isEmpty) continue;
          await client.addPlaylistItems(
            playlistId: playlist.id,
            itemIds: [for (final song in adding) song.id],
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
        DeskIconButton(
          icon: icon,
          label: label,
          size: 40,
          onPressed: () => unawaited(run()),
        );

    final time = songs.fold(Duration.zero, (sum, song) => sum + song.duration);
    return Semantics(
      container: true,
      label: s.songsSelected(songs.length),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 8, 10, 8),
        decoration: BoxDecoration(
          color: palette.elevated,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: palette.divider),
          boxShadow: DeskShadow.floating(palette),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Text(
              '${s.countSongs(songs.length, '${songs.length}')}, '
              '${formatDuration(time)}',
              style: DeskText.button.copyWith(color: palette.text),
            ),
            const SizedBox(width: 6),
            PillButton(
              label: s.play,
              icon: DeskIcons.play,
              style: PillStyle.primary,
              height: 40,
              onPressed: () {
                playSong(ref, songs.first, songs);
                onClear();
              },
            ),
            action(s.playNext, DeskIcons.playNext, () => queue(next: true)),
            action(s.addToQueue, DeskIcons.queue, () => queue(next: false)),
            action(s.addToPlaylist, DeskIcons.plus, addToPlaylist),
            action(s.download, DeskIcons.download, download),
            action(s.favourite, DeskIcons.heart, favourite),
            DeskIconButton(
              icon: DeskIcons.close,
              label: s.clearSelection,
              size: 40,
              iconSize: 18,
              color: palette.muted,
              onPressed: onClear,
            ),
          ],
        ),
      ),
    );
  }
}
