import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/offline/pending_changes.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_exception.dart';
import 'package:jplayer/src/data/backend/subsonic/mappers/subsonic_item_mapper.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// Whether [error] says the server could not be reached, rather than that it
/// refused. A proxy in front of a server that is down answers 502 to 504
/// (Cloudflare: 520 to 530).
bool isServerAway(Object error) {
  if (error is TimeoutException || error is SocketException) return true;
  if (error is MediaServerException) {
    return error.kind == MediaServerErrorKind.unavailable;
  }
  if (error is! DioException) return false;
  final status = error.response?.statusCode ?? 0;
  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => true,
    DioExceptionType.unknown => error.error is! FormatException,
    DioExceptionType.badResponse =>
      status == 429 ||
          (status >= 502 && status <= 504) ||
          (status >= 520 && status <= 530),
    DioExceptionType.badCertificate || DioExceptionType.cancel => false,
  };
}

/// Whether the request may have reached the server before [error].
bool _mayHaveArrived(Object error) =>
    !(error is DioException &&
        (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.connectionError));

String _brief(Object error) => error is DioException
    ? '${error.type.name} ${error.response?.statusCode ?? ''}'
    : '$error';

typedef FlushResult = ({List<PendingChange> sent, bool serverAway});

/// A [SubsonicClient] whose likes, ratings and playlist edits also work while
/// the server is away: they are kept in [changes] and sent by [flush].
class OfflineEditsClient extends SubsonicClient {
  OfflineEditsClient({
    required super.dio,
    required super.baseUrl,
    required super.userId,
    required super.token,
    required super.deviceId,
    required this.changes,
    required this.isOffline,
    this.onChanged,
    this.onServerAway,
    this.onPlaylists,
    super.random,
    super.now,
  });

  /// How long a change may wait for an answer before it is kept instead.
  static const ratingPatience = Duration(seconds: 4);
  static const playlistPatience = Duration(seconds: 10);
  static const _flushPatience = Duration(seconds: 20);
  static const maxFailures = 3;

  final PendingChanges changes;
  final bool Function() isOffline;

  /// Called for each like and rating, sent or kept, so the downloads show it.
  final Future<void> Function(PendingChange change)? onChanged;
  final void Function()? onServerAway;

  /// Called with the playlists the server lists.
  final void Function(List<LibraryItem> playlists)? onPlaylists;

  @override
  Future<void> setFavorite(String itemId, {required bool favorite}) => _apply(
    PendingChange.like(itemId, liked: favorite),
    () => super.setFavorite(itemId, favorite: favorite),
  );

  @override
  Future<void> setRating(String itemId, int rating) => _apply(
    PendingChange.rating(itemId, rating.clamp(0, 5)),
    () => super.setRating(itemId, rating),
  );

  @override
  Future<void> addPlaylistItems({
    required String playlistId,
    required List<String> itemIds,
  }) => _apply(
    PendingChange.addToPlaylist(playlistId, itemIds),
    () => super.addPlaylistItems(playlistId: playlistId, itemIds: itemIds),
  );

  @override
  Future<void> removePlaylistItem({
    required String playlistId,
    required String entryId,
  }) {
    final entry = subsonicPlaylistEntryOf(entryId);
    if (entry == null) {
      throw const MediaServerException(MediaServerErrorKind.notFound);
    }
    return _apply(
      PendingChange.removeFromPlaylist(
        playlistId,
        songId: entry.songId,
        position: entry.index,
      ),
      () => super.removePlaylistItem(playlistId: playlistId, entryId: entryId),
    );
  }

  Future<void> _apply(
    PendingChange change,
    Future<void> Function() send,
  ) async {
    await changes.loaded;
    if (isOffline() || changes.hasFor(change)) {
      await changes.add(change);
    } else {
      try {
        await send().timeout(
          change.isPlaylistEdit ? playlistPatience : ratingPatience,
        );
      } on Object catch (error) {
        if (!isServerAway(error)) rethrow;
        debugPrint(
          '[Offline] ${change.kind.name} kept for later: ${_brief(error)}',
        );
        await changes.add(change.copyWith(maybeSent: _mayHaveArrived(error)));
        onServerAway?.call();
      }
    }
    if (!change.isPlaylistEdit) await _noted(change);
  }

  Future<void> _noted(PendingChange change) async {
    try {
      await onChanged?.call(change);
    } on Object catch (error) {
      debugPrint('[Offline] updating the downloads failed: $error');
    }
  }

  /// Sends what is waiting, oldest first, until all is sent or the server
  /// turns out to be away. A change the server refuses [maxFailures] times is
  /// given up, so it can't hold up the ones after it.
  Future<FlushResult> flush() async {
    await changes.loaded;
    final sent = <PendingChange>[];
    if (changes.flushing) return (sent: sent, serverAway: false);
    changes.flushing = true;
    final skipped = <PendingChange>[];
    var away = false;
    try {
      while (changes.mounted) {
        final change = changes.pending
            .where((change) => !skipped.any(change.sameTarget))
            .firstOrNull;
        if (change == null) break;
        changes.sending = change;
        try {
          await _send(change).timeout(_flushPatience);
          await changes.remove(change);
          sent.add(change);
        } on Object catch (error) {
          if (isServerAway(error)) {
            if (_mayHaveArrived(error)) {
              await changes.update(change, change.copyWith(maybeSent: true));
            }
            away = true;
            break;
          }
          if (error is DioException &&
              MediaServerException.fromDio(error).isUnauthorized) {
            break;
          }
          debugPrint('[Offline] ${change.kind.name} refused: ${_brief(error)}');
          if (_isNotFound(error) || change.failures + 1 >= maxFailures) {
            await changes.remove(change);
          } else {
            final next = change.copyWith(failures: change.failures + 1);
            await changes.update(change, next);
            skipped.add(next);
          }
        }
      }
    } finally {
      changes
        ..sending = null
        ..flushing = false;
    }
    if (sent.isNotEmpty) debugPrint('[Offline] sent ${sent.length} changes');
    return (sent: sent, serverAway: away);
  }

  static bool _isNotFound(Object error) => switch (error) {
    MediaServerException() => error.isNotFound,
    DioException() => MediaServerException.fromDio(error).isNotFound,
    _ => false,
  };

  Future<void> _send(PendingChange change) async {
    switch (change.kind) {
      case PendingKind.like:
        await super.setFavorite(change.id, favorite: change.liked);
      case PendingKind.rating:
        await super.setRating(change.id, change.rating);
      case PendingKind.addToPlaylist:
        if (change.maybeSent && await _endsWith(change)) return;
        await super.addPlaylistItems(
          playlistId: change.id,
          itemIds: change.songIds,
        );
      case PendingKind.removeFromPlaylist:
        final entryId = await _entryToRemove(change);
        if (entryId == null) return;
        await super.removePlaylistItem(
          playlistId: change.id,
          entryId: entryId,
        );
    }
  }

  /// Whether the songs already are at the end of the playlist, because the
  /// first attempt did arrive.
  Future<bool> _endsWith(PendingChange change) async {
    final songs = (await super.getPlaylistSongs(change.id)).items;
    if (songs.length < change.songIds.length) return false;
    final tail = songs.skip(songs.length - change.songIds.length);
    return listEquals([for (final song in tail) song.id], change.songIds);
  }

  /// The song's entry nearest to where it was; the playlist may have changed
  /// since. Null when there is nothing left to remove.
  Future<String?> _entryToRemove(PendingChange change) async {
    final songs = (await super.getPlaylistSongs(change.id)).items;
    final songId = change.songIds.single;
    int? nearest;
    for (final (index, song) in songs.indexed) {
      if (song.id != songId) continue;
      if (nearest == null ||
          (index - change.position).abs() < (nearest - change.position).abs()) {
        nearest = index;
      }
    }
    if (nearest == null) return null;
    if (change.maybeSent && nearest != change.position) return null;
    return subsonicPlaylistEntryId(nearest, songId);
  }

  // What the server lists is behind until the changes are sent.

  LibraryPage _page(LibraryPage page) =>
      changes.pending.isEmpty ? page : page.copyWith(items: _items(page.items));

  List<LibraryItem> _items(List<LibraryItem> items) =>
      changes.pending.isEmpty ? items : items.map(changes.overlay).toList();

  @override
  Future<LibraryPage> getSongs(String albumId) async =>
      _page(await super.getSongs(albumId));

  @override
  Future<LibraryPage> getAllSongs(LibraryQuery query) async =>
      _page(await super.getAllSongs(query));

  @override
  Future<LibraryPage> getAlbums(LibraryQuery query) async =>
      _page(await super.getAlbums(query));

  @override
  Future<LibraryPage> getArtists(LibraryQuery query) async =>
      _page(await super.getArtists(query));

  @override
  Future<LibraryPage> getPlaylistSongs(String playlistId) async =>
      _page(await super.getPlaylistSongs(playlistId));

  @override
  Future<LibraryItem> getItem(String itemId, {required ItemKind kind}) async =>
      changes.overlay(await super.getItem(itemId, kind: kind));

  @override
  Future<List<LibraryItem>> getItemsByIds(List<String> ids) async =>
      _items(await super.getItemsByIds(ids));

  @override
  Future<LibraryPage> searchSongs(SearchQuery query) async =>
      _page(await super.searchSongs(query));

  @override
  Future<LibraryPage> getPlaylists(LibraryQuery query) async {
    final page = await super.getPlaylists(query);
    if (query.startIndex == 0 && page.items.isNotEmpty) {
      onPlaylists?.call(page.items);
    }
    return page;
  }
}
