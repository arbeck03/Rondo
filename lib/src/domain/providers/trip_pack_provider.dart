import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/platform/phone_storage.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';

/// What goes in the bag (board `Pack`).
typedef PackWish = ({int hours, bool middle, bool due, bool unplayed});

/// Albums nothing was ever played of. The artists who are played most come
/// first, and among equals another order every day.
final unplayedAlbumsProvider = Provider<List<HistoryAlbum>>((ref) {
  final history = ref.watch(listeningHistoryProvider).valueOrNull;
  if (history == null) return const [];
  final played = {for (final play in history.plays) play.song.albumId};
  final byArtist = <String, int>{};
  for (final play in history.plays) {
    final key = nameKey(play.song.albumArtist ?? play.song.artistLabel);
    byArtist[key] = (byArtist[key] ?? 0) + 1;
  }
  int plays(HistoryAlbum album) => byArtist[nameKey(album.artist)] ?? 0;
  return [
      for (final album in history.albums.values)
        if (album.length > 1 &&
            !played.contains(album.id) &&
            album.songs.every((song) => song.userData.playCount == 0))
          album,
    ]
    ..shuffle(Random(ref.watch(currentDayProvider).hashCode))
    ..sort((a, b) => plays(b).compareTo(plays(a)));
});

/// Albums saved as a whole, not for a playlist or as single songs.
final wholeAlbumIdsProvider = FutureProvider<Set<String>>((ref) {
  ref.watch(downloadsRevisionProvider);
  return ref.watch(downloadDatabaseProvider).albumIds();
});

/// The bag for a trip, before anything is saved.
final AutoDisposeProviderFamily<AsyncValue<PackPlan>, PackWish>
packPlanProvider = Provider.autoDispose.family((ref, wish) {
  final history = ref.watch(listeningHistoryProvider);
  final saved = ref.watch(wholeAlbumIdsProvider);
  final due = ref.watch(allComeBacksProvider);
  if (!history.hasValue || !saved.hasValue) {
    final error = history.error;
    return error == null
        ? const AsyncLoading()
        : AsyncError(error, history.stackTrace ?? StackTrace.empty);
  }
  final albums = history.requireValue.albums;
  final quality = ref.watch(downloadQualityProvider).maxBitRate;
  return AsyncData(
    planPack(
      need: Duration(hours: wish.hours),
      bytesOf: (song) => savedBytesOf(song, maxBitRate: quality),
      middle: [
        if (wish.middle)
          for (final point in ref.watch(jumpBackInProvider))
            ?albums[point.item.id],
      ],
      due: [
        if (wish.due)
          for (final entry in due.valueOrNull ?? const [])
            ?albums[entry.album.id],
      ],
      unplayed: wish.unplayed ? ref.watch(unplayedAlbumsProvider) : const [],
      onPhone: saved.requireValue,
    ),
  );
});

/// Room on the phone, asked again when something was saved or deleted.
final phoneRoomProvider = FutureProvider.autoDispose<PhoneRoom?>((ref) {
  ref.watch(downloadsRevisionProvider);
  return ref.watch(phoneRoomReaderProvider)();
});

final AutoDisposeFutureProviderFamily<int, String>
savedPlaylistSongCountProvider = FutureProvider.autoDispose.family((
  ref,
  playlistId,
) async {
  ref.watch(downloadsRevisionProvider);
  final ids = await ref
      .watch(downloadDatabaseProvider)
      .getPlaylistSongIds(playlistId);
  return ids.length;
});
