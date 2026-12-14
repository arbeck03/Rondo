import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

const _lookupsAtOnce = 4;

TrackQuery _queryOf(CatalogAlbum album, CatalogTrack track, int position) =>
    TrackQuery(
      title: track.title,
      artist: track.artistName ?? album.artistName ?? '',
      album: album.title,
      discNumber: track.discNumber ?? 1,
      trackNumber: track.trackNumber ?? position,
      duration: track.duration,
    );

/// The tracks of an external album that the library has after all, by track
/// key. They play from the media server and carry no "Not in library" mark.
final AutoDisposeFutureProviderFamily<Map<CatalogKey, LibraryItem>, CatalogKey>
ownedTracksProvider = FutureProvider.autoDispose
    .family<Map<CatalogKey, LibraryItem>, CatalogKey>((ref, key) async {
      if (ref.watch(isOfflineProvider)) return const {};
      if (ref.watch(currentUserProvider) == null) return const {};
      final detail = await ref.watch(catalogAlbumProvider(key).future);
      if (detail == null) return const {};
      final client = ref.watch(mediaServerClientProvider);
      final owned = <CatalogKey, LibraryItem>{};
      final tracks = detail.tracks;

      Future<void> find(int index) async {
        final track = tracks[index];
        final query = _queryOf(detail.album, track, index + 1);
        try {
          final page = await client.searchSongs(
            SearchQuery(
              term: '${query.title} ${query.artist}'.trim(),
              limit: 50,
            ),
          );
          final match = matchTrack<LibraryItem>(query, [
            for (final song in page.items)
              (
                value: song,
                title: song.name,
                artist: song.artistLabel,
                album: song.albumName ?? '',
                discNumber: song.discNumber ?? 1,
                trackNumber: song.indexNumber,
                duration: song.duration,
              ),
          ]);
          if (match != null) owned[track.key] = match.value;
        } on Object catch (error) {
          debugPrint('[Octo] library lookup failed: ${error.runtimeType}');
        }
      }

      for (var start = 0; start < tracks.length; start += _lookupsAtOnce) {
        await Future.wait([
          for (
            var index = start;
            index < start + _lookupsAtOnce && index < tracks.length;
            index++
          )
            find(index),
        ]);
      }
      return owned;
    });

/// Plays tracks of an external album through the main player. The state is
/// the key of the track being looked up, if one is.
class ExternalPlaybackNotifier extends StateNotifier<CatalogKey?> {
  ExternalPlaybackNotifier(this._ref) : super(null);

  final Ref _ref;
  var _request = 0;

  Future<void> play(
    CatalogAlbumDetail detail,
    CatalogTrack pressed,
  ) async {
    final session = _ref.read(octoProvider.notifier).session;
    if (session == null) return;
    final request = ++_request;
    state = pressed.key;
    try {
      final album = detail.album;
      final tracks = detail.tracks;
      final owned = await _ref.read(ownedTracksProvider(album.key).future);
      if (request != _request) return;

      final queries = {
        for (final (index, track) in tracks.indexed)
          if (!owned.containsKey(track.key))
            track.key: _queryOf(album, track, index + 1),
      };
      final ids = queries.isEmpty
          ? const <String, String>{}
          : await session.resolver.resolveAlbum(
              album: album.title,
              albumArtist: album.artistName ?? '',
              tracks: [...queries.values],
            );
      if (request != _request) return;

      final songs = <LibraryItem>[];
      LibraryItem? start;
      for (final track in tracks) {
        final query = queries[track.key];
        final song =
            owned[track.key] ??
            switch (ids[query?.key]) {
              final id? => _externalSong(id, album, query!),
              null => null,
            };
        if (song == null) continue;
        songs.add(song);
        if (track.key == pressed.key) start = song;
      }
      if (start == null) {
        _say(notStreamableMessage);
        return;
      }
      await _ref
          .read(playbackProvider.notifier)
          .play(start, songs, _externalAlbum(album));
    } on OctoException catch (error) {
      if (request != _request) return;
      if (error.error == OctoError.auth) {
        _ref.read(octoProvider.notifier).rejected();
      } else {
        _say(
          error.error == OctoError.notFound
              ? notStreamableMessage
              : octoUnavailableMessage,
        );
      }
    } on Object catch (error) {
      debugPrint('[Octo] starting playback failed: ${error.runtimeType}');
      if (request == _request) _say(octoUnavailableMessage);
    } finally {
      if (request == _request && mounted) state = null;
    }
  }

  void _say(String message) =>
      _ref.read(octoNoticeProvider.notifier).state = OctoNotice(message);

  static LibraryItem _externalSong(
    String id,
    CatalogAlbum album,
    TrackQuery query,
  ) => LibraryItem(
    id: id,
    name: query.title,
    kind: ItemKind.song,
    indexNumber: query.trackNumber,
    discNumber: query.discNumber,
    duration: query.duration,
    albumName: album.title,
    albumArtist: album.artistName,
    artists: [
      if (query.artist.isNotEmpty) ArtistRef(id: '', name: query.artist),
    ],
    externalCoverUrl: album.coverUrl,
    octoExternal: true,
  );

  /// The set an external queue plays from. Its ID is Rondo's own and goes to
  /// no server.
  static LibraryItem _externalAlbum(CatalogAlbum album) => LibraryItem(
    id: 'external-album:${album.source}:${album.id}',
    name: album.title,
    kind: ItemKind.album,
    albumArtist: album.artistName,
    externalCoverUrl: album.coverUrl,
    octoExternal: true,
  );
}

final externalPlaybackProvider =
    StateNotifierProvider<ExternalPlaybackNotifier, CatalogKey?>(
      ExternalPlaybackNotifier.new,
    );
