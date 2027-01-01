import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/octo_resolver.dart';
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
const libraryCheckFailedMessage = 'Could not check your library';

TrackQuery _queryOf(CatalogAlbum album, CatalogTrack track, int position) =>
    TrackQuery(
      title: track.title,
      artist: track.artistName ?? album.artistName ?? '',
      album: album.title,
      discNumber: track.discNumber ?? 1,
      trackNumber: track.trackNumber ?? position,
      duration: track.duration,
    );

/// What the library has of an external album.
class LibraryCheck {
  const LibraryCheck({
    this.owned = const {},
    this.songs = const {},
    this.unchecked = const {},
  });

  /// The tracks the library has, by track key.
  final Map<CatalogKey, LibraryItem> owned;

  /// Every library song the lookups returned, by ID. Octo's search includes
  /// the library's own results, so an ID it answers with that is in here is
  /// played from the media server.
  final Map<String, LibraryItem> songs;

  /// Tracks the library could not be asked about. They are not streamed from
  /// Octo, as the library might have them.
  final Set<CatalogKey> unchecked;

  bool isExternal(CatalogKey track) =>
      !owned.containsKey(track) && !unchecked.contains(track);
}

/// The ID Octo has for [album], known only for Deezer's.
String? octoIdOf(CatalogAlbum album) =>
    album.source == DeezerCatalogSource.sourceId
    ? OctoResolver.deezerAlbumId(album.id)
    : null;

/// Looks up the tracks at [indexes] of [detail] in the library, with the same
/// words Octo is searched with.
Future<LibraryCheck> checkLibrary(
  Ref ref,
  CatalogAlbumDetail detail,
  List<int> indexes,
) async {
  final client = ref.read(mediaServerClientProvider);
  final songs = <String, LibraryItem>{};
  final owned = <CatalogKey, LibraryItem>{};
  final unchecked = <CatalogKey>{};

  Future<List<LibraryItem>?> search(String term, int limit) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final page = await client.searchSongs(
          SearchQuery(term: term.trim(), limit: limit),
        );
        for (final song in page.items) {
          songs[song.id] = song;
        }
        return page.items;
      } on Object catch (error) {
        debugPrint('[Octo] library lookup failed: ${error.runtimeType}');
      }
    }
    return null;
  }

  final onAlbum = search(detail.album.title, 100);

  Future<void> find(int index) async {
    final track = detail.tracks[index];
    final query = _queryOf(detail.album, track, index + 1);
    final named = await search('${query.title} ${query.artist}', 50);
    final album = await onAlbum;
    if (named == null || album == null) {
      unchecked.add(track.key);
      return;
    }
    final match = matchTrack<LibraryItem>(query, [
      for (final song in [...named, ...album])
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
  }

  for (var start = 0; start < indexes.length; start += _lookupsAtOnce) {
    await Future.wait(indexes.skip(start).take(_lookupsAtOnce).map(find));
  }
  return LibraryCheck(owned: owned, songs: songs, unchecked: unchecked);
}

/// The library check of a whole external album.
final AutoDisposeFutureProviderFamily<LibraryCheck, CatalogKey>
ownedTracksProvider = FutureProvider.autoDispose
    .family<LibraryCheck, CatalogKey>((ref, key) async {
      if (ref.watch(isOfflineProvider)) return const LibraryCheck();
      if (ref.watch(currentUserProvider) == null) return const LibraryCheck();
      final detail = await ref.watch(catalogAlbumProvider(key).future);
      if (detail == null) return const LibraryCheck();
      ref.watch(mediaServerClientProvider);
      return checkLibrary(ref, detail, [
        for (var i = 0; i < detail.tracks.length; i++) i,
      ]);
    });

/// Finds an external album on Octo while its page is open, so that a tap on a
/// track need not wait for it. Watched by the page; only the album is looked
/// up, not track by track. The streams of the tracks Octo found are warmed
/// as well, so a tap need not wait for Octo's first byte either.
final AutoDisposeFutureProviderFamily<void, CatalogKey> preparedAlbumProvider =
    FutureProvider.autoDispose.family<void, CatalogKey>((ref, key) async {
      if (!ref.watch(octoProvider.select((octo) => octo.isReady))) return;
      final detail = await ref.watch(catalogAlbumProvider(key).future);
      final session = ref.read(octoProvider.notifier).session;
      if (detail == null || session == null) return;
      final library = await ref.watch(ownedTracksProvider(key).future);
      if (!detail.tracks.any((track) => library.isExternal(track.key))) return;
      final album = detail.album;
      try {
        final queries = ExternalPlaybackNotifier.queriesOf(detail);
        await session.resolver.prepare(
          album: album.title,
          albumArtist: album.artistName ?? '',
          tracks: queries,
          octoId: octoIdOf(album),
        );
        // Warm the first byte of every track Octo found (one byte each,
        // two at a time, in the background): a tap then plays at once
        // instead of waiting for Octo to fetch the file first.
        final ids = await session.resolver.known(queries);
        for (final (index, track) in detail.tracks.indexed) {
          if (!library.isExternal(track.key)) continue;
          final id = ids[queries[index].key];
          if (id == null || library.songs.containsKey(id)) continue;
          unawaited(
            session.relay.prefetch(
              ExternalPlaybackNotifier.externalSong(id, album, queries[index]),
            ),
          );
        }
      } on Object catch (error) {
        // The tap will try again, and say so if it fails too.
        debugPrint('[Octo] preparing an album failed: ${error.runtimeType}');
      }
    });

/// Plays tracks of an external album through the main player. The state is
/// the key of the track being looked up, if one is.
class ExternalPlaybackNotifier extends StateNotifier<CatalogKey?> {
  ExternalPlaybackNotifier(this._ref) : super(null);

  final Ref _ref;
  var _request = 0;

  /// Starts [pressed] as soon as it is found, then fills in the rest of the
  /// album around it.
  Future<void> play(CatalogAlbumDetail detail, CatalogTrack pressed) async {
    final session = _ref.read(octoProvider.notifier).session;
    if (session == null) return;
    final request = ++_request;
    state = pressed.key;
    void retry() => _retry(detail, () => play(detail, pressed));
    int? generation;
    final LibraryItem first;
    final playback = _ref.read(playbackProvider.notifier);
    final pressedIndex = detail.tracks.indexWhere((t) => t.key == pressed.key);
    final hasBefore = pressedIndex > 0;
    final hasAfter =
        pressedIndex >= 0 && pressedIndex + 1 < detail.tracks.length;
    var filling = false;
    try {
      final song = await _find(session, detail, pressed, retry);
      if (song == null || request != _request) return;
      first = song;
      generation = await playback.play(
        first,
        [first],
        _externalAlbum(detail),
        fillBefore: hasBefore,
        fillAfter: hasAfter,
      );
      if (generation == null || request != _request) return;
      filling = true;
    } on Object catch (error) {
      if (request == _request) _failed(error, retry);
      return;
    } finally {
      if (request == _request && mounted) state = null;
      if (!filling && generation != null) playback.cancelFill(generation);
    }
    await _fill(session, detail, pressed, first, generation);
  }

  /// Puts [track] next in the queue, or at its end.
  Future<void> enqueue(
    CatalogAlbumDetail detail,
    CatalogTrack track, {
    required bool playNext,
  }) async {
    final session = _ref.read(octoProvider.notifier).session;
    if (session == null) return;
    void retry() => _retry(
      detail,
      () => enqueue(detail, track, playNext: playNext),
    );
    try {
      final song = await _find(session, detail, track, retry);
      if (song == null) return;
      final playback = _ref.read(playbackProvider.notifier);
      final set = _externalAlbum(detail);
      await (playNext
          ? playback.playNextAll([song], set: set)
          : playback.addAllToQueue([song], set: set));
    } on Object catch (error) {
      _failed(error, retry);
    }
  }

  /// The item behind one track of a browsed album: the library's song when it
  /// has it, else the external one. Null, having said why, when there is none.
  /// [library] is the track's check when there is one already.
  Future<LibraryItem?> itemFor(
    CatalogAlbumDetail detail,
    CatalogTrack track, {
    LibraryCheck? library,
  }) async {
    final session = _ref.read(octoProvider.notifier).session;
    if (session == null) return null;
    void retry() => _retry(detail, () => itemFor(detail, track));
    try {
      return await _find(
        session,
        detail,
        track,
        retry,
        checked: library,
      );
    } on Object catch (error) {
      _failed(error, retry);
      return null;
    }
  }

  /// Like [itemFor], but says nothing when the track can't be found: for
  /// filling a queue around a song that already plays.
  Future<LibraryItem?> quietItemFor(
    CatalogAlbumDetail detail,
    CatalogTrack track, {
    LibraryCheck? library,
  }) async {
    final session = _ref.read(octoProvider.notifier).session;
    if (session == null) return null;
    try {
      return await _find(
        session,
        detail,
        track,
        () {},
        quiet: true,
        checked: library,
      );
    } on OctoException catch (error) {
      if (error.error == OctoError.auth) {
        _ref.read(octoProvider.notifier).rejected();
      }
      return null;
    } on Object {
      return null;
    }
  }

  /// Every track of [detail] that can be played, in album order.
  Future<List<LibraryItem>> albumItems(CatalogAlbumDetail detail) async {
    final session = _ref.read(octoProvider.notifier).session;
    if (session == null) return const [];
    void retry() => _retry(detail, () => albumItems(detail));
    try {
      final album = detail.album;
      var library = _ref.read(ownedTracksProvider(album.key)).valueOrNull;
      if (library == null || library.unchecked.isNotEmpty) {
        library = await checkLibrary(_ref, detail, [
          for (var i = 0; i < detail.tracks.length; i++) i,
        ]);
      }
      final queries = queriesOf(detail);
      final ids = await session.resolver.resolveAlbum(
        album: album.title,
        albumArtist: album.artistName ?? '',
        tracks: queries,
        octoId: octoIdOf(album),
        fill: {
          for (final (index, track) in detail.tracks.indexed)
            if (library.isExternal(track.key)) queries[index].key,
        },
      );
      final items = <String, LibraryItem>{};
      for (final (index, track) in detail.tracks.indexed) {
        final query = queries[index];
        final id = library.isExternal(track.key) ? ids[query.key] : null;
        final song =
            library.owned[track.key] ??
            (id == null
                ? null
                : library.songs[id] ?? externalSong(id, album, query));
        if (song != null) items[song.id] = song;
      }
      final external = [
        for (final (index, track) in detail.tracks.indexed)
          if (library.isExternal(track.key)) queries[index].key,
      ];
      // Nothing at all, or nothing beyond what the library has: say so.
      if (items.isEmpty ||
          (external.isNotEmpty && !external.any(ids.containsKey))) {
        _say(notStreamableMessage, retry);
      }
      return [...items.values];
    } on Object catch (error) {
      _failed(error, retry);
      return const [];
    }
  }

  /// The set item standing for a browsed album.
  LibraryItem setItemOf(CatalogAlbumDetail detail) => _externalAlbum(detail);

  /// The queue item for one track, saying why when there is none.
  Future<LibraryItem?> _find(
    OctoSession session,
    CatalogAlbumDetail detail,
    CatalogTrack wanted,
    void Function() retry, {
    bool quiet = false,
    LibraryCheck? checked,
  }) async {
    final album = detail.album;
    final index = detail.tracks.indexWhere((t) => t.key == wanted.key);
    if (index < 0) return null;
    var library =
        checked ?? _ref.read(ownedTracksProvider(album.key)).valueOrNull;
    if (library == null || library.unchecked.contains(wanted.key)) {
      library = await checkLibrary(_ref, detail, [index]);
    }
    if (library.unchecked.contains(wanted.key)) {
      if (!quiet) _say(libraryCheckFailedMessage, retry);
      return null;
    }
    if (library.owned[wanted.key] case final owned?) return owned;
    final queries = queriesOf(detail);
    final query = queries[index];
    final ids = await session.resolver.resolveAlbum(
      album: album.title,
      albumArtist: album.artistName ?? '',
      tracks: queries,
      pressed: query.key,
      octoId: octoIdOf(album),
    );
    final id = ids[query.key];
    if (id == null) {
      if (!quiet) _say(notStreamableMessage, retry);
      return null;
    }
    return library.songs[id] ?? externalSong(id, album, query);
  }

  Future<void> _fill(
    OctoSession session,
    CatalogAlbumDetail detail,
    CatalogTrack pressed,
    LibraryItem anchor,
    int generation,
  ) async {
    final playback = _ref.read(playbackProvider.notifier);
    bool stale() => !mounted || playback.queueGeneration != generation;
    try {
      await playback.fillQueue(generation, (fill) async {
        final album = detail.album;
        var library = _ref.read(ownedTracksProvider(album.key)).valueOrNull;
        library ??= await checkLibrary(_ref, detail, [
          for (var i = 0; i < detail.tracks.length; i++) i,
        ]);
        if (stale()) return;
        final queries = queriesOf(detail);
        // An external track that was found without finding its album: the
        // lookup has just failed, so only what is known is queued.
        final lost =
            anchor.octoExternal &&
            await session.resolver.albumId(
                  album.title,
                  album.artistName ?? '',
                ) ==
                null;
        final ids = lost
            ? await session.resolver.known(queries)
            : await session.resolver.resolveAlbum(
                album: album.title,
                albumArtist: album.artistName ?? '',
                tracks: queries,
                octoId: octoIdOf(album),
                fill: {
                  for (final (index, track) in detail.tracks.indexed)
                    if (track.key != pressed.key &&
                        library.isExternal(track.key))
                      queries[index].key,
                },
              );
        if (stale()) return;

        final before = <LibraryItem>[];
        final after = <LibraryItem>[];
        final queued = {anchor.id};
        var passed = false;
        for (final (index, track) in detail.tracks.indexed) {
          if (track.key == pressed.key) {
            passed = true;
            continue;
          }
          final query = queries[index];
          final id = library.isExternal(track.key) ? ids[query.key] : null;
          final song =
              library.owned[track.key] ??
              (id == null
                  ? null
                  : library.songs[id] ?? externalSong(id, album, query));
          if (song == null || !queued.add(song.id)) continue;
          (passed ? after : before).add(song);
        }
        await playback.completeQueue(
          anchor,
          generation: generation,
          before: before,
          after: after,
        );
        fill
          ..before = false
          ..after = false;
        // Warm the next track's first byte while this one plays, so the
        // change of track need not wait for Octo to fetch the file.
        if (!stale() && after.isNotEmpty && after.first.octoExternal) {
          unawaited(session.relay.prefetch(after.first));
        }
      });
    } on Object catch (error) {
      // The tapped track is playing; a refused login is still worth saying.
      if (error is OctoException && error.error == OctoError.auth) {
        _ref.read(octoProvider.notifier).rejected();
      }
      debugPrint('[Octo] filling the queue failed: ${error.runtimeType}');
    }
  }

  void _retry(CatalogAlbumDetail detail, Future<void> Function() again) {
    if (!mounted) return;
    _ref.invalidate(ownedTracksProvider(detail.album.key));
    unawaited(again());
  }

  void _failed(Object error, void Function() retry) {
    final octo = error is OctoException ? error.error : null;
    if (octo == OctoError.auth) {
      _ref.read(octoProvider.notifier).rejected();
      return;
    }
    debugPrint('[Octo] starting playback failed: ${error.runtimeType}');
    _say(
      octo == OctoError.notFound
          ? notStreamableMessage
          : octoUnavailableMessage,
      retry,
    );
  }

  void _say(String message, void Function() retry) =>
      _ref.read(octoNoticeProvider.notifier).state = OctoNotice(
        message,
        retry: retry,
      );

  /// What each track of [detail] is looked up by.
  static List<TrackQuery> queriesOf(CatalogAlbumDetail detail) => [
    for (final (index, track) in detail.tracks.indexed)
      _queryOf(detail.album, track, index + 1),
  ];

  /// The queue item holding Octo ID [id] for [query] of [album].
  static LibraryItem externalSong(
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
    externalAlbum: album.toJson(),
    octoExternal: true,
  );

  /// The set an external queue plays from. Its ID is Rondo's own and goes to
  /// no server.
  static LibraryItem _externalAlbum(CatalogAlbumDetail detail) => LibraryItem(
    id: 'external-album:${detail.album.source}:${detail.album.id}',
    name: detail.album.title,
    kind: ItemKind.album,
    albumArtist: detail.album.artistName,
    externalCoverUrl: detail.album.coverUrl,
    externalAlbum: detail.album.toJson(),
    octoExternal: true,
  );
}

final externalPlaybackProvider =
    StateNotifierProvider<ExternalPlaybackNotifier, CatalogKey?>(
      ExternalPlaybackNotifier.new,
    );
