import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The covers Rondo draws itself: Liked songs, On Repeat and playlists with
/// rules, while the listener made none for them. Null for everything else.
Widget? drawnCover(
  WidgetRef ref,
  LibraryItem item, {
  double? size,
  double radius = DeskRadius.cover,
}) {
  if (item.kind != ItemKind.playlist) return null;
  final (icon, ground) = isLikedSongsId(item.id)
      ? (DeskIcons.heartFilled, DeskArt.likedGround)
      : isOnRepeatId(item.id)
      ? (DeskIcons.repeat, DeskArt.onRepeatGround)
      : EphemeralPlaylistId.isSmart(item.id)
      ? (DeskIcons.refresh, DeskArt.smartGround)
      : (null, DeskArt.smartGround);
  if (icon == null) return null;
  if (ref.watch(imageServiceProvider).itemImageOrNull(item) != null) {
    return null;
  }
  return DeskIconCover(icon: icon, ground: ground, size: size, radius: radius);
}

/// Whether the song that plays comes from [id]: an album, artist or playlist.
final AutoDisposeProviderFamily<bool, String> playingFromProvider = Provider
    .autoDispose
    .family<bool, String>(
      (ref, id) =>
          ref.watch(barHasQueueProvider) &&
          ref.watch(playbackProvider.select((state) => state.sourceId == id)),
    );

/// The songs saved on this computer, by ID.
final savedSongIdsProvider = Provider<Set<String>>(
  (ref) => {
    for (final song
        in ref.watch(downloadedSongsProvider).valueOrNull ??
            const <DownloadedSong>[])
      song.item.id,
  },
);
