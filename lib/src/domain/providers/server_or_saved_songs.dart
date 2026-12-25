import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/offline_edits_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// What the phone holds of a set, and whether that is all of it.
typedef SavedSongs = ({List<LibraryItem> songs, bool whole});

const _nothingSaved = (songs: <LibraryItem>[], whole: false);

/// How long the server may take over a set that is wholly on the phone.
const wholeSetPatience = Duration(seconds: 2);

/// The same for a set the phone holds only a part of, where giving up early
/// would play just that part.
const partOfSetPatience = Duration(seconds: 8);

/// The songs of a set as the server lists them, or the downloaded ones when it
/// fails, stays silent, or turns out to be unreachable.
///
/// A server that is down may refuse at once, but it may also leave a request
/// hanging for a minute, and the app takes some seconds after its start to
/// notice that it is offline.
Future<List<LibraryItem>> serverOrSavedSongs(
  Ref ref, {
  required Future<List<LibraryItem>> Function() server,
  required Future<SavedSongs> Function() saved,
}) async {
  if (ref.read(isOfflineProvider)) return (await saved()).songs;

  final result = Completer<List<LibraryItem>>();
  // Asked first, so reading the downloads costs the server's answer no time.
  unawaited(
    server().then<void>(
      (songs) {
        if (!result.isCompleted) result.complete(songs);
      },
      onError: (Object error) async {
        final kept = await _read(saved);
        if (!result.isCompleted) result.complete(kept.songs);
      },
    ),
  );

  final kept = await _read(saved);
  if (kept.songs.isNotEmpty && ref.read(manualOfflineProvider)) {
    return kept.songs;
  }
  void useSaved(String reason) {
    if (result.isCompleted) return;
    debugPrint(
      '[Playback] $reason; using ${kept.songs.length} downloaded songs',
    );
    result.complete(kept.songs);
  }

  final offline = ref.listen<bool>(isOfflineProvider, (_, isOffline) {
    if (isOffline) useSaved('the server is unreachable');
  }, fireImmediately: true);
  final patience = kept.songs.isEmpty
      ? null
      : Timer(kept.whole ? wholeSetPatience : partOfSetPatience, () {
          useSaved('no answer from the server');
          unawaited(ref.read(connectivityProvider.notifier).refresh());
        });
  try {
    return await result.future;
  } finally {
    patience?.cancel();
    offline.close();
  }
}

Future<SavedSongs> _read(Future<SavedSongs> Function() saved) async {
  try {
    return await saved();
  } on Object catch (error) {
    debugPrint('[Playback] reading downloads failed: $error');
    return _nothingSaved;
  }
}

Future<SavedSongs> savedAlbumSongs(Ref ref, String albumId) async {
  final database = ref.read(downloadDatabaseProvider);
  final songs = await database.getDownloadedSongs(albumId);
  return (
    songs: [for (final song in songs) song.item],
    whole: songs.isNotEmpty && await database.isAlbumDownloaded(albumId),
  );
}

Future<SavedSongs> savedPlaylistSongs(Ref ref, String playlistId) async {
  final database = ref.read(downloadDatabaseProvider);
  final songs = await database.getDownloadedPlaylistSongs(playlistId);
  final ids = await database.getPlaylistSongIds(playlistId);
  final edited = await downloadedPlaylistWithEdits(ref, playlistId);
  if (edited.isEmpty) return _nothingSaved;
  return (songs: edited, whole: songs.length >= ids.length);
}
