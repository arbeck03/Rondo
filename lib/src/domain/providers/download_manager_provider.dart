import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/core/lyrics/lyrics_source.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/queue_cache_database_provider.dart';
import 'package:jplayer/src/data/services/download_service.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/lyrics_provider.dart';
import 'package:jplayer/src/providers/download_service_provider.dart';

class DownloadManager {
  DownloadManager({
    required DownloadService service,
    required DownloadDatabase database,
    required DownloadActivityNotifier activity,
    required DownloadsRevision revision,
    required MediaServerClient Function() client,
    bool Function()? blocked,
    StreamPreference Function()? preference,
    List<LyricsSource> Function()? lyricsSources,
    Future<Uri?> Function(LibraryItem song)? externalUrl,
    void Function(String message)? onProblem,
    Future<bool> Function()? full,
    void Function(String albumId)? onAlbumDeleted,
    void Function(LibraryItem collection)? onStart,
  }) : _onProblem = onProblem ?? _ignore,
       _full = full ?? _neverFull,
       _onAlbumDeleted = onAlbumDeleted ?? _ignore,
       _onStart = onStart ?? _ignoreItem,
       _service = service,
       _database = database,
       _activity = activity,
       _revision = revision,
       _client = client,
       _blocked = blocked ?? _never,
       _preference = preference ?? _original,
       _lyricsSources = lyricsSources ?? _noLyrics,
       _externalUrl = externalUrl ?? _noUrl;

  static bool _never() => false;

  static Future<bool> _neverFull() async => false;

  static void _ignore(String _) {}

  static void _ignoreItem(LibraryItem _) {}

  static Future<Uri?> _noUrl(LibraryItem _) async => null;

  static StreamPreference _original() => StreamPreference.original;

  static List<LyricsSource> _noLyrics() => const [];

  final DownloadService _service;
  final DownloadDatabase _database;
  final DownloadActivityNotifier _activity;
  final DownloadsRevision _revision;
  final MediaServerClient Function() _client;
  final bool Function() _blocked;
  final StreamPreference Function() _preference;
  final List<LyricsSource> Function() _lyricsSources;

  /// Where an external track is downloaded from, when Octo can be asked.
  final Future<Uri?> Function(LibraryItem song) _externalUrl;
  final void Function(String message) _onProblem;

  /// Whether "Never use more than" is reached.
  final Future<bool> Function() _full;

  /// Told when somebody deletes an album, not when Rondo lets one go.
  final void Function(String albumId) _onAlbumDeleted;

  /// Told what is being saved, so a page can name it.
  final void Function(LibraryItem collection) _onStart;

  static const _fullReason = 'over your limit for saved music';
  final _active = <String>{};
  final _cancelled = <String>{};
  final _currentSongs = <String, Set<String>>{};
  final _failures = <String, String>{};

  /// How many songs of an album or playlist download at once.
  static const parallelDownloads = 3;
  final _fetching = <String>{};

  Future<void> cancelAll() async {
    _cancelled.addAll(_active);
    for (final id in _fetching.toList()) {
      await _service.cancelDownload(id);
    }
  }

  Future<void> downloadSong(LibraryItem song) =>
      _attempt('downloadSong', () async {
        if (song.isRadioStream || _blocked()) return;
        if (await _full()) {
          _onProblem('Could not download "${song.name}": $_fullReason');
          return;
        }
        final client = _client();
        final fetched = await _downloadSongFile(song, client);
        if (fetched == null) {
          if (_failures.remove(song.id) case final reason?) {
            _onProblem('Could not download "${song.name}": $reason');
          }
          return;
        }
        await _database.insertDownloadedSong(
          fetched.song,
          file: fetched.file,
          lyrics: fetched.lyrics,
        );
        final albumId = song.albumId;
        if (albumId != null && !song.octoExternal) {
          await _service.downloadAlbumCover(
            albumId,
            client.imageUri(song),
          );
        }
        _revision.bump();
      });

  Future<void> downloadAlbum(LibraryItem album, List<LibraryItem> songs) =>
      _attempt('downloadAlbum', () async {
        if (_blocked()) return;
        final client = _client();
        _onStart(album);
        await _downloadCollection(album.id, _downloadable(songs), (
          stored,
        ) async {
          if (stored.isEmpty) return;
          await _database.insertDownloadedAlbum(
            album,
            files: [for (final (_, file) in stored) file],
          );
          // A song's own picture: an album without a cover of its own gets a
          // picture shared with the artist's other albums from the server.
          await _service.downloadAlbumCover(
            album.id,
            client.imageUri(stored.first.$1) ?? client.imageUri(album),
          );
        });
      });

  Future<void> downloadPlaylist(
    LibraryItem playlist,
    List<LibraryItem> songs,
  ) => _attempt('downloadPlaylist', () async {
    if (_blocked()) return;
    await _storePlaylist(playlist, _downloadable(songs));
  });

  Future<bool> syncPlaylist(
    LibraryItem playlist,
    List<LibraryItem> songs, {
    bool keepLocalOrder = false,
  }) async {
    if (_blocked()) return false;
    final wantedSongs = _downloadable(songs);
    final localIds = await _database.getPlaylistSongIds(playlist.id);
    final ordered = keepLocalOrder
        ? mergeLikedOrder(localIds, wantedSongs)
        : wantedSongs;
    final wantedIds = [for (final song in ordered) song.id];
    if (listEquals(localIds, wantedIds)) return false;

    await _storePlaylist(playlist, ordered);

    final wanted = wantedIds.toSet();
    await _database.pruneSongs(localIds.where((id) => !wanted.contains(id)));
    _revision.bump();
    return true;
  }

  /// How many of [songs] a downloaded album or playlist still lacks:
  /// songs added after it was downloaded, or ones that failed back then.
  Future<int> missingFrom(
    LibraryItem collection,
    List<LibraryItem> songs,
  ) async {
    final wanted = [for (final song in _downloadable(songs)) song.id];
    if (wanted.isEmpty) return 0;
    final have = collection.kind == ItemKind.album
        ? await _database.downloadedIds(wanted)
        : (await _database.getPlaylistSongIds(collection.id)).toSet();
    return wanted.where((id) => !have.contains(id)).length;
  }

  /// Downloads only what [missingFrom] counts; songs already on the phone
  /// are kept, not fetched again.
  Future<void> downloadRemaining(
    LibraryItem collection,
    List<LibraryItem> songs,
  ) async {
    if (collection.kind == ItemKind.album) {
      return downloadAlbum(collection, songs);
    }
    return _attempt('downloadRemaining', () async {
      await syncPlaylist(
        collection,
        songs,
        keepLocalOrder:
            UserPlaylist.of(collection.id)?.keepsLocalOrder ?? false,
      );
    });
  }

  Future<void> deleteSong(String id) => _attempt('deleteSong', () async {
    await _database.deleteDownloadedSong(id);
    _activity.untrackSong(id);
    _revision.bump();
  });

  /// Stops saving [id]; what already came of it goes too.
  Future<void> cancelCollection(String id) => _cancelCollection(id);

  /// Lets go of an album Rondo saved by itself ([songIds] are its songs that
  /// weren't there before).
  Future<void> releaseAlbum(String albumId, Iterable<String> songIds) =>
      _attempt('releaseAlbum', () async {
        await _cancelCollection(albumId);
        await _database.releaseAlbum(albumId, songIds);
        final left = await _database.getDownloadedSongs(albumId);
        if (left.isEmpty) await DownloadPaths.deleteAlbumDirectory(albumId);
        _activity.pruneSettled();
        _revision.bump();
      });

  Future<void> deleteAlbum(String albumId) => _attempt('deleteAlbum', () async {
    _onAlbumDeleted(albumId);
    await _cancelCollection(albumId);
    await _database.deleteDownloadedAlbum(albumId);
    await DownloadPaths.deleteAlbumDirectory(albumId);
    _activity.pruneSettled();
    _revision.bump();
  });

  Future<void> deletePlaylist(String playlistId) =>
      _attempt('deletePlaylist', () async {
        await _cancelCollection(playlistId);
        await _database.deleteDownloadedPlaylist(playlistId);
        await DownloadPaths.deleteAlbumDirectory(playlistId);
        _activity.pruneSettled();
        _revision.bump();
      });

  Future<void> _attempt(String operation, Future<void> Function() body) async {
    try {
      await body();
    } on Object catch (error, stackTrace) {
      debugPrint('[Downloads] $operation failed: $error\n$stackTrace');
      _onProblem('Download problem ($operation): $error');
    }
  }

  Future<void> _storePlaylist(LibraryItem playlist, List<LibraryItem> songs) {
    final client = _client();
    _onStart(playlist);
    return _downloadCollection(playlist.id, songs, (stored) async {
      if (stored.isEmpty) return;
      await _database.insertDownloadedPlaylist(
        playlist,
        songs: [for (final (song, _) in stored) song],
        files: [for (final (_, file) in stored) file],
      );
      final covers = <String, LibraryItem>{
        for (final (song, _) in stored) ?song.albumId: song,
      };
      for (final MapEntry(key: albumId, value: song) in covers.entries) {
        await _service.downloadAlbumCover(
          albumId,
          client.imageUri(song),
        );
      }
      await _service.downloadAlbumCover(playlist.id, client.imageUri(playlist));
    });
  }

  static List<LibraryItem> _downloadable(List<LibraryItem> songs) => [
    for (final song in songs)
      if (!song.isRadioStream && !song.octoExternal) song,
  ];

  Future<void> _downloadCollection(
    String id,
    List<LibraryItem> songs,
    Future<void> Function(List<(LibraryItem, File)> stored) save,
  ) async {
    final client = _client();
    final results = List<(LibraryItem, File)?>.filled(songs.length, null);
    final inserted = <String>[];
    final progress = List<double>.filled(songs.length, 0);
    var saved = false;
    var failed = 0;
    String? firstFailure;
    var next = 0;
    _active.add(id);
    _currentSongs[id] = <String>{};
    _activity.setCollectionProgress(id, 0);

    void report(int index, double value) {
      progress[index] = value;
      _activity.setCollectionProgress(id, progress.sum / songs.length);
    }

    Future<void> fetchOne(int index) async {
      final song = songs[index];
      _currentSongs[id]?.add(song.id);
      try {
        final existing = await _existingDownload(song);
        if (existing == null && _cancelled.contains(id)) return;
        var entry = song;
        var file = existing;
        Lyrics? lyrics;
        if (file == null && await _full()) {
          _failures[song.id] = _fullReason;
        } else if (file == null) {
          final fetched = await _downloadSongFile(
            song,
            client,
            onProgress: (value) => report(index, value),
            isCancelled: () => _cancelled.contains(id),
          );
          if (fetched != null) {
            file = fetched.file;
            entry = fetched.song;
            lyrics = fetched.lyrics;
          }
        }
        report(index, 1);
        if (file == null) {
          final reason = _failures.remove(song.id);
          if (!_cancelled.contains(id)) {
            failed++;
            firstFailure ??= reason;
          }
          return;
        }

        results[index] = (entry, file);
        if (existing == null) {
          await _database.insertDownloadedSong(
            entry,
            file: file,
            pending: true,
            lyrics: lyrics,
          );
          inserted.add(song.id);
          _revision.bump();
        }
      } on Object catch (error) {
        debugPrint('[Downloads] "${song.name}" failed: $error');
        failed++;
        firstFailure ??= '$error';
      } finally {
        _currentSongs[id]?.remove(song.id);
      }
    }

    Future<void> worker() async {
      while (true) {
        if (_blocked()) _cancelled.add(id);
        if (_cancelled.contains(id) || next >= songs.length) return;
        await fetchOne(next++);
      }
    }

    try {
      await Future.wait([
        for (var i = 0; i < min(parallelDownloads, songs.length); i++) worker(),
      ]);
      final stored = results.nonNulls.toList();

      if (!_cancelled.contains(id)) {
        try {
          await save(stored);
          saved = true;
        } on Object catch (error) {
          // The songs are on the phone: keep them as songs of their own
          // rather than throwing away a whole download over the last step.
          debugPrint('[Downloads] saving collection $id failed: $error');
          await _database.settleSongs(inserted);
          saved = true;
          _onProblem(
            'Downloaded songs kept, but saving the list failed: $error',
          );
        }
        if (failed > 0) {
          _onProblem(
            '$failed of ${songs.length} songs could not be downloaded'
            '${firstFailure == null ? '' : ': $firstFailure'}',
          );
        }
      }
    } finally {
      if (!saved) await _database.pruneSongs(inserted);
      _revision.bump();
      _active.remove(id);
      _cancelled.remove(id);
      _currentSongs.remove(id);
      _activity.setCollectionProgress(id, null);
    }
  }

  Future<void> _cancelCollection(String id) async {
    if (!_active.contains(id)) return;
    _cancelled.add(id);
    for (final songId in [...?_currentSongs[id]]) {
      try {
        await _service.cancelDownload(songId);
      } on Object catch (error) {
        debugPrint('[Downloads] cancelling $songId failed: $error');
      }
    }
  }

  Future<File?> _existingDownload(LibraryItem song) async {
    final path = await _database.getDownloadedSongPath(song.id);
    if (path == null) return null;
    final file = File(path);
    return file.existsSync() ? file : null;
  }

  Future<({File file, LibraryItem song, Lyrics? lyrics})?> _downloadSongFile(
    LibraryItem song,
    MediaServerClient client, {
    void Function(double progress)? onProgress,
    bool Function()? isCancelled,
  }) async {
    final DownloadTask task;
    if (song.octoExternal) {
      final url = await _externalUrl(song);
      if (url == null) {
        _failures[song.id] = 'Octo endpoint unavailable';
        return null;
      }
      task = await _service.downloadExternal(song, url);
    } else {
      task = await _service.downloadSong(
        song,
        client,
        deviceId: deviceId,
        preference: _preference(),
      );
    }
    _activity
      ..pruneSettled()
      ..trackSong(task);
    if ((isCancelled?.call() ?? false) &&
        task.status.value != DownloadStatus.canceled) {
      await _service.cancelDownload(task.id);
    }
    void report() =>
        onProgress?.call((task.progress.value ?? 0).clamp(0.0, 1.0));
    task.progress.addListener(report);
    _fetching.add(task.id);
    try {
      await _waitForDownloadCompletion(task);
    } finally {
      _fetching.remove(task.id);
      task.progress.removeListener(report);
    }
    if (task.status.value != DownloadStatus.completed) {
      if (task.status.value != DownloadStatus.canceled) {
        _failures[song.id] = task.failure ?? 'download failed';
      }
      _activity.untrackSong(task.id);
      return null;
    }
    final file = File(task.destination);
    if (!file.existsSync()) {
      _failures[song.id] =
          'finished, but the file is missing at ${task.destination}';
      _activity.untrackSong(task.id);
      return null;
    }
    final delivered = task.delivered;
    return (
      file: file,
      song: delivered == null ? song : song.copyWith(audioSources: [delivered]),
      // Lyrics services are asked about library tracks only.
      lyrics: song.octoExternal ? null : await _lookupLyrics(song),
    );
  }

  Future<Lyrics?> _lookupLyrics(LibraryItem song) async {
    try {
      final sources = _lyricsSources();
      if (sources.isEmpty) return null;
      final lyrics = await resolveLyrics(sources, LyricsRequest.forSong(song));
      return lyrics == null || lyrics.isEmpty ? null : lyrics;
    } on Object catch (error) {
      debugPrint('[Download] lyrics for "${song.name}" failed: $error');
      return null;
    }
  }

  Future<void> _waitForDownloadCompletion(DownloadTask task) {
    const settled = {
      DownloadStatus.completed,
      DownloadStatus.failed,
      DownloadStatus.canceled,
    };
    final completer = Completer<void>();

    void listener() {
      if (settled.contains(task.status.value)) {
        task.status.removeListener(listener);
        completer.complete();
      }
    }

    task.status.addListener(listener);
    listener();
    return completer.future;
  }
}

/// The albums and playlists that were saved since the start, by id.
final savingNamesProvider = StateProvider<Map<String, LibraryItem>>(
  (ref) => const {},
);

/// The last album somebody deleted from the phone, counted so the same one
/// twice is news too.
final deletedAlbumProvider = StateProvider<({String id, int count})?>(
  (ref) => null,
);

/// The latest download failure, for the app to show; cleared once shown.
final downloadProblemProvider = StateProvider<String?>((ref) => null);

final downloadManagerProvider = Provider<DownloadManager>((ref) {
  final manager = DownloadManager(
    service: ref.watch(downloadServiceProvider),
    database: ref.watch(downloadDatabaseProvider),
    externalUrl: (song) async {
      final octo = ref.read(octoProvider.notifier);
      await octo.ready;
      return octo.session?.client.downloadUri(song.id);
    },
    activity: ref.watch(downloadActivityProvider.notifier),
    revision: ref.watch(downloadsRevisionProvider.notifier),
    client: () => ref.read(mediaServerClientProvider),
    blocked: () => ref.read(manualOfflineProvider),
    preference: () => StreamPreference(
      maxBitRate: ref.read(downloadQualityProvider).maxBitRate,
    ),
    lyricsSources: () => ref.read(lyricsSourcesProvider),
    onStart: (item) => ref
        .read(savingNamesProvider.notifier)
        .update((names) => {...names, item.id: item}),
    onAlbumDeleted: (id) {
      final last = ref.read(deletedAlbumProvider);
      ref.read(deletedAlbumProvider.notifier).state = (
        id: id,
        count: (last?.count ?? 0) + 1,
      );
    },
    full: () async {
      final limit = ref.read(saveLimitProvider);
      if (!limit.isSet) return false;
      final saved = await ref.read(downloadDatabaseProvider).savedBytes();
      final recent = await ref.read(queueCacheDatabaseProvider).totalBytes();
      return saved + recent >= limit.bytes;
    },
    onProblem: (message) =>
        ref.read(downloadProblemProvider.notifier).state = message,
  );
  ref.listen<bool>(manualOfflineProvider, (previous, next) {
    if (next && previous != next) unawaited(manager.cancelAll());
  });
  return manager;
});
