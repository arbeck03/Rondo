import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';

/// Plays an album, artist, genre or playlist, as the phone's Play does, and
/// says so when there is nothing to play.
Future<void> playItem(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item,
) async {
  final playback = ref.read(setPlaybackProvider.notifier);
  void say(String message) {
    if (context.mounted) showDeskToast(context, message);
  }

  try {
    final mix = isInstantMixId(item.id)
        ? ref.read(instantMixesProvider.notifier).byId(item.id)
        : null;
    final result = await switch (item.kind) {
      ItemKind.album => playback.playAlbum(item),
      ItemKind.artist => playback.playArtist(item),
      ItemKind.genre => playback.playGenre(item),
      ItemKind.playlist when mix != null => playback.playInstantMix(mix),
      ItemKind.playlist when isLikedSongsId(item.id) =>
        playback.playFavouriteSongs(item),
      ItemKind.playlist => playback.playPlaylist(item),
      _ => Future.value(SetPlaybackResult.busy),
    };
    if (result == SetPlaybackResult.empty) {
      say(S.current.nothingToPlay(item.name));
    }
  } on Object {
    say(S.current.couldNotPlay(item.name));
  }
}

/// Plays [song] with [songs] queued around it, as a tap on the phone does.
/// [source] is what the player says it plays from.
void playSong(
  WidgetRef ref,
  LibraryItem song,
  List<LibraryItem> songs, {
  Duration? from,
  LibraryItem? source,
}) {
  // Songs from many albums don't play "from" the album of the first one.
  final many = songs.any((other) => other.albumId != song.albumId);
  final library = many ? ref.read(currentLibraryProvider).valueOrNull : null;
  final album =
      source ??
      library ??
      LibraryItem(
        id: song.albumId ?? song.id,
        name: song.albumName ?? '',
        kind: ItemKind.album,
        albumArtist: song.albumArtist,
        albumArtists: song.albumArtists,
        images: song.images,
      );
  unawaited(
    ref
        .read(playbackProvider.notifier)
        .play(song, songs, album, initialPosition: from),
  );
}

/// "3:42"; hours when the length has them.
String formatDuration(Duration d) {
  final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
  if (d.inHours > 0) {
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    return '${d.inHours}:$minutes:$seconds';
  }
  return '${d.inMinutes}:$seconds';
}
