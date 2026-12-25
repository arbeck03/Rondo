import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/offline/pending_changes.dart';
import 'package:jplayer/src/data/backend/subsonic/mappers/subsonic_item_mapper.dart';
import 'package:jplayer/src/data/backend/subsonic/offline_edits_client.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/pending_changes_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Goes up each time waiting changes reached the server, for pages that show
/// what they changed.
final offlineEditsSentProvider = StateProvider<int>((ref) => 0);

/// Sends the waiting changes as soon as the server is back.
class OfflineEditsSender {
  OfflineEditsSender(this._ref, {this.retryInterval = defaultRetryInterval}) {
    _ref
      ..listen<bool>(isOfflineProvider, (previous, offline) {
        if (!offline) unawaited(send());
      })
      ..listen<List<PendingChange>>(pendingChangesProvider, (previous, next) {
        _keepTrying(next.isNotEmpty);
        // While offline, coming back online starts it.
        if (next.isNotEmpty && !_ref.read(isOfflineProvider)) _soon();
      }, fireImmediately: true);
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(send()));
  }

  static const defaultRetryInterval = Duration(minutes: 1);

  final Ref _ref;
  final Duration retryInterval;
  late final AppLifecycleListener _lifecycle;
  Timer? _retry;
  Timer? _next;
  var _disposed = false;

  void _keepTrying(bool waiting) {
    if (!waiting) {
      _retry?.cancel();
      _retry = null;
      return;
    }
    // Nothing else notices that a server with a single address is back.
    _retry ??= Timer.periodic(retryInterval, (_) async {
      if (_ref.read(isOfflineProvider)) {
        await _ref.read(connectivityProvider.notifier).refresh();
      } else {
        await send();
      }
    });
  }

  void _soon() {
    _next ??= Timer(const Duration(seconds: 2), () {
      _next = null;
      unawaited(send());
    });
  }

  Future<void> send() async {
    if (_disposed || _ref.read(isOfflineProvider)) return;
    final client = _ref.read(mediaServerClientProvider);
    if (client is! OfflineEditsClient) return;
    await client.changes.loaded;
    if (_disposed || client.changes.pending.isEmpty) return;
    final (:sent, :serverAway) = await client.flush();
    if (_disposed) return;
    if (serverAway) {
      unawaited(_ref.read(connectivityProvider.notifier).refresh());
    }
    if (sent.isEmpty) return;
    if (sent.any((change) => change.kind == PendingKind.like)) {
      _ref
        ..invalidate(favouriteSongsProvider)
        ..invalidate(favouriteAlbumsProvider)
        ..invalidate(favouriteArtistsProvider);
      _ref.read(favouritesChangedProvider.notifier).state++;
    }
    final playlists = {
      for (final change in sent)
        if (change.isPlaylistEdit) change.id,
    };
    playlists.forEach(_ref.read(downloadSyncProvider).syncPlaylist);
    _ref.read(offlineEditsSentProvider.notifier).state++;
  }

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    _next?.cancel();
    _lifecycle.dispose();
  }
}

final offlineEditsSenderProvider = Provider<OfflineEditsSender>((ref) {
  final sender = OfflineEditsSender(ref);
  ref.onDispose(sender.dispose);
  return sender;
});

/// The downloaded songs of a playlist or of the liked songs, with the changes
/// that still wait for the server.
Future<List<LibraryItem>> downloadedPlaylistWithEdits(
  Ref ref,
  String playlistId,
) async {
  final database = ref.read(downloadDatabaseProvider);
  final songs = [
    for (final song in await database.getDownloadedPlaylistSongs(playlistId))
      song.item,
  ];
  final kind = EphemeralPlaylistId.parse(playlistId)?.kind;
  if (kind != null && kind != EphemeralPlaylistKind.likedSongs) return songs;

  final changes = ref.read(pendingChangesProvider.notifier);
  await changes.loaded;
  if (kind == EphemeralPlaylistKind.likedSongs) {
    final likes = [
      for (final change in changes.pending)
        if (change.kind == PendingKind.like) change,
    ];
    if (likes.isEmpty) return songs;
    final known = {for (final song in songs) song.id};
    final added = await database.getSongsByIds([
      for (final change in likes.reversed)
        if (change.liked && !known.contains(change.id)) change.id,
    ]);
    return [
      for (final song in added) song.item,
      for (final song in songs)
        if (changes.likeOf(song.id) ?? true) song,
    ];
  }

  // A song keeps the entry ID of wherever it was first downloaded from.
  final ids = await database.getPlaylistSongIds(playlistId);
  final positions = <String, List<int>>{};
  for (final (index, id) in ids.indexed) {
    positions.putIfAbsent(id, () => []).add(index);
  }
  final taken = <String, int>{};
  var entries = <(int, LibraryItem)>[];
  for (final song in songs) {
    final places = positions[song.id] ?? const [];
    final nth = taken.update(song.id, (n) => n + 1, ifAbsent: () => 0);
    entries.add((nth < places.length ? places[nth] : entries.length, song));
  }
  var end = ids.length;
  for (final change in changes.pending) {
    if (change.id != playlistId) continue;
    switch (change.kind) {
      case PendingKind.addToPlaylist:
        for (final song in await database.getSongsByIds(change.songIds)) {
          entries.add((end++, song.item));
        }
      case PendingKind.removeFromPlaylist:
        final songId = change.songIds.single;
        (int, LibraryItem)? nearest;
        for (final entry in entries) {
          if (entry.$2.id != songId) continue;
          if (nearest == null ||
              (entry.$1 - change.position).abs() <
                  (nearest.$1 - change.position).abs()) {
            nearest = entry;
          }
        }
        if (nearest != null) {
          entries = [
            for (final entry in entries)
              if (!identical(entry, nearest)) entry,
          ];
        }
      case PendingKind.like || PendingKind.rating:
        break;
    }
  }
  return [
    for (final (position, song) in entries)
      song.copyWith(playlistItemId: subsonicPlaylistEntryId(position, song.id)),
  ];
}
