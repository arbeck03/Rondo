import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_payload.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/search_items_providers.dart';
import 'package:optional_features/lidarr.dart';

/// Songs whose files were deleted from the server in this session. Pages
/// drop them at once; the media server forgets them at its next scan.
final deletedServerSongsProvider = StateProvider<Set<String>>((ref) => {});

/// Whether the server-side buttons ("Delete file from server", "Download to
/// server") show: only for users who connected their own Lidarr.
final serverFilesVisibleProvider = Provider<bool>(
  (ref) =>
      ref.watch(lidarrAvailableProvider) &&
      ref.watch(lidarrAccountProvider.select((a) => a.isConnected)),
);

class ServerDeleteResult {
  const ServerDeleteResult({
    this.deleted = const [],
    this.notFound = const [],
    this.failed = const [],
  });

  /// Songs whose file is gone.
  final List<LibraryItem> deleted;

  /// Songs with no file Lidarr (or Octo) knows of.
  final List<LibraryItem> notFound;

  /// Songs whose file was found but could not be deleted.
  final List<LibraryItem> failed;
}

class ServerDownloadResult {
  const ServerDownloadResult({this.started = 0, this.failed = 0});

  /// Songs the server began copying.
  final int started;
  final int failed;
}

/// Deletes the files of library songs through Lidarr, and copies songs the
/// library lacks onto the server through Octo for Lidarr to pick up.
///
/// A delete removes only files: Lidarr's albums, artists and what they
/// monitor stay as they were, so a deleted song shows as missing there.
class ServerFiles {
  ServerFiles(
    this._ref, {
    this.pickupDelays = const [
      Duration(minutes: 1),
      Duration(minutes: 3),
      Duration(minutes: 8),
    ],
  });

  final Ref _ref;

  /// When, after a download, Lidarr is asked to look for the new files. The
  /// server copies in the background, which takes from seconds to minutes.
  final List<Duration> pickupDelays;
  final _pickups = <Timer>[];

  LidarrClient get _lidarr {
    final client = _ref.read(lidarrClientProvider);
    if (client == null) throw const LidarrException('Lidarr is not connected');
    return client;
  }

  Future<OctoSession?> _octo() async {
    final octo = _ref.read(octoProvider.notifier);
    await octo.ready;
    return octo.session;
  }

  // ---- delete ---------------------------------------------------------------

  /// Deletes the files of [songs] (library songs) from the server.
  Future<ServerDeleteResult> deleteSongs(List<LibraryItem> songs) async {
    final client = _lidarr;
    final wanted = [
      for (final song in songs)
        if (song.kind == ItemKind.song && !song.octoExternal) song,
    ];
    final found = await _lidarrFiles(client, wanted);

    final before = {
      for (final file in found.values) file.album.id: file.album.monitored,
    };
    final deleted = <LibraryItem>[];
    final failed = <LibraryItem>[];
    for (final song in wanted) {
      final file = found[song.id];
      if (file == null) continue;
      try {
        await client.deleteTrackFile(file.track.trackFileId);
        deleted.add(song);
      } on LidarrException catch (error) {
        // Gone already: nothing is left to delete.
        if (error.statusCode == 404) {
          deleted.add(song);
        } else {
          debugPrint('[Server files] delete failed: ${error.message}');
          failed.add(song);
        }
      }
    }
    if (before.isNotEmpty) await _keepMonitoring(client, before);

    // Files Lidarr has no track for. Octo deletes the ones it downloaded
    // (and forgets it did, so they can be downloaded again); the rest may be
    // files Lidarr holds without an album.
    var rest = [
      for (final song in wanted)
        if (!found.containsKey(song.id)) song,
    ];
    if (rest.isNotEmpty) {
      final session = await _octo();
      final octo = session?.client;
      if (octo != null && await octo.canDeleteLocalSongs()) {
        final left = <LibraryItem>[];
        for (final song in rest) {
          try {
            await octo.deleteLocalSong(song.id);
            deleted.add(song);
          } on OctoException catch (error) {
            // 70: not a song it knows; 50: not a file it downloaded.
            if (error.code == 70 || error.code == 50) {
              left.add(song);
            } else {
              debugPrint('[Server files] Octo delete failed: $error');
              failed.add(song);
            }
          }
        }
        rest = left;
      }
    }
    final notFound = <LibraryItem>[];
    var unmapped = 0;
    if (rest.isNotEmpty) {
      final files = await _unmappedFiles(client);
      final taken = <int>{};
      for (final song in rest) {
        final file = lidarrUnmappedFileFor(song, [
          for (final file in files)
            if (!taken.contains(file.id)) file,
        ]);
        if (file == null) {
          notFound.add(song);
          continue;
        }
        taken.add(file.id);
        try {
          await client.deleteTrackFile(file.id);
          deleted.add(song);
          unmapped++;
        } on LidarrException catch (error) {
          if (error.statusCode == 404) {
            deleted.add(song);
          } else {
            debugPrint('[Server files] delete failed: ${error.message}');
            failed.add(song);
          }
        }
      }
    }

    if (deleted.isNotEmpty) {
      _ref
          .read(deletedServerSongsProvider.notifier)
          .update(
            (ids) => {...ids, for (final song in deleted) song.id},
          );
      if (found.isNotEmpty || unmapped > 0) await _scanLibrary();
      _refreshLibrary();
    }
    return ServerDeleteResult(
      deleted: deleted,
      notFound: notFound,
      failed: failed,
    );
  }

  /// Puts back the monitored flag of albums whose files were deleted, should
  /// Lidarr have changed it.
  Future<void> _keepMonitoring(
    LidarrClient client,
    Map<int, bool> before,
  ) async {
    final changed = <bool, List<int>>{};
    for (final MapEntry(key: id, value: monitored) in before.entries) {
      try {
        final now = await client.album(id);
        if (now != null && now.monitored != monitored) {
          changed.putIfAbsent(monitored, () => []).add(id);
        }
      } on LidarrException catch (error) {
        debugPrint('[Server files] reading album $id failed: $error');
      }
    }
    for (final MapEntry(key: monitored, value: ids) in changed.entries) {
      try {
        await client.setAlbumsMonitored(ids, monitored: monitored);
      } on LidarrException catch (error) {
        debugPrint('[Server files] restoring monitoring failed: $error');
      }
    }
  }

  /// The Lidarr file of each of [songs] that has one, by song id.
  Future<Map<String, LidarrSongFile>> _lidarrFiles(
    LidarrClient client,
    List<LibraryItem> songs,
  ) async {
    if (songs.isEmpty) return const {};
    final artists = await client.artists();
    final albumsOf = <int, Future<List<LidarrAlbum>>>{};
    final tracksOf = <int, Future<List<LidarrTrack>>>{};
    final found = <String, LidarrSongFile>{};
    final byAlbum = groupBy<LibraryItem, (String?, String?)>(
      songs,
      (song) => (song.albumId ?? song.albumName, song.albumArtist),
    );
    for (final group in byAlbum.values) {
      final first = group.first;
      final albums = <LidarrAlbum>[];
      for (final artist in lidarrArtistsFor(first, artists)) {
        final all = await (albumsOf[artist.id] ??= client.albums(
          artistId: artist.id,
        ));
        albums.addAll(lidarrAlbumsTitled(first.albumName ?? '', all));
      }
      final tracks = <(LidarrAlbum, LidarrTrack)>[
        for (final album in albums)
          for (final track in await (tracksOf[album.id] ??= client.tracks(
            albumId: album.id,
          )))
            if (track.hasTrackFile) (album, track),
      ];
      final taken = <int>{};
      for (final song in group) {
        final match = lidarrTrackFor(song, [
          for (final (_, track) in tracks)
            if (!taken.contains(track.trackFileId)) track,
        ]);
        if (match == null) continue;
        taken.add(match.trackFileId);
        final album = tracks.firstWhere((t) => t.$2 == match).$1;
        found[song.id] = LidarrSongFile(album: album, track: match);
      }
    }
    return found;
  }

  Future<List<LidarrTrackFile>> _unmappedFiles(LidarrClient client) async {
    try {
      return await client.unmappedTrackFiles();
    } on LidarrException catch (error) {
      debugPrint('[Server files] reading unmapped files failed: $error');
      return const [];
    }
  }

  Future<void> _scanLibrary() async {
    try {
      final server = _ref.read(mediaServerClientProvider);
      if (server is SubsonicClient && await server.isAdmin()) {
        await server.startScan();
      }
    } on Object catch (error) {
      debugPrint('[Server files] could not start a library scan: $error');
    }
  }

  void _refreshLibrary() => _ref
    ..invalidate(searchItemsProvider)
    ..invalidate(libraryAlbumTitlesProvider)
    ..invalidate(missingAlbumsProvider)
    ..invalidate(lidarrAlbumStatusProvider);

  // ---- download -------------------------------------------------------------

  /// Has the server copy those of [songs] it doesn't have from Octo, then
  /// asks Lidarr to pick the new files up.
  Future<ServerDownloadResult> downloadSongs(List<LibraryItem> songs) async {
    final missing = [
      for (final song in songs)
        if (song.octoExternal) song,
    ];
    if (missing.isEmpty) return const ServerDownloadResult();
    final session = await _octo();
    if (session == null) {
      return ServerDownloadResult(failed: missing.length);
    }
    var started = 0;
    var failed = 0;
    for (final song in missing) {
      try {
        await session.client.star(song.id, starred: true);
        started++;
      } on OctoException catch (error) {
        if (error.error == OctoError.auth) {
          _ref.read(octoProvider.notifier).rejected();
          failed += missing.length - started - failed;
          break;
        }
        failed++;
      }
    }
    if (started > 0) _schedulePickup();
    return ServerDownloadResult(started: started, failed: failed);
  }

  /// Asks Lidarr a few times to look for new files, as the server's copies
  /// land. A later download starts the schedule over.
  void _schedulePickup() {
    if (_ref.read(lidarrClientProvider) == null) return;
    _cancelPickups();
    for (final delay in pickupDelays) {
      _pickups.add(Timer(delay, () => unawaited(rescan())));
    }
  }

  @visibleForTesting
  Future<void> rescan() async {
    final client = _ref.read(lidarrClientProvider);
    if (client == null) return;
    try {
      final roots = await client.rootFolders();
      if (roots.isEmpty) return;
      await client.rescanFolders([for (final root in roots) root.path]);
      _refreshLibrary();
    } on LidarrException catch (error) {
      debugPrint('[Server files] Lidarr rescan failed: ${error.message}');
    }
  }

  void _cancelPickups() {
    for (final timer in _pickups) {
      timer.cancel();
    }
    _pickups.clear();
  }

  void dispose() => _cancelPickups();
}

final serverFilesProvider = Provider<ServerFiles>((ref) {
  final files = ServerFiles(ref);
  ref.onDispose(files.dispose);
  return files;
});

/// A library song's file, as Lidarr knows it.
class LidarrSongFile {
  const LidarrSongFile({required this.album, required this.track});

  final LidarrAlbum album;
  final LidarrTrack track;
}

/// The Lidarr artists [song]'s album can be filed under: its album artist,
/// else one of its credited artists, by MusicBrainz id or by name.
List<LidarrArtist> lidarrArtistsFor(
  LibraryItem song,
  List<LidarrArtist> artists,
) {
  final mbids = {
    for (final key in [
      ExternalIdProvider.musicBrainzAlbumArtist,
      ExternalIdProvider.musicBrainzArtist,
    ])
      ...musicBrainzIds(song.externalIds[key]),
  };
  final names = _artistNamesOf(song);
  return [
    for (final artist in artists)
      if (mbids.contains(artist.foreignArtistId) ||
          names.contains(normalizeCatalogName(artist.name)))
        artist,
  ];
}

/// [song]'s album artist and credited artists, each as compared by name.
Set<String> _artistNamesOf(LibraryItem song) => {
  for (final name in [
    ?song.albumArtist,
    for (final artist in song.albumArtists) artist.name,
    for (final artist in song.artists) artist.name,
  ]) ...[
    normalizeCatalogName(name),
    // "A, B" and "A & B" credits: each artist on their own.
    for (final part in name.split(
      RegExp(r'\s*(?:,|;| & | feat\.? | ft\. )\s*'),
    ))
      normalizeCatalogName(part),
  ],
}..remove('');

/// The file among [files] (Lidarr's files without an album) that is [song],
/// told by its path: `<artist>/<album>[ (year)]/<… NN - title>.<ext>`. The
/// artist folder, album folder, track number and title must all agree, and
/// only one file may: a wrong guess would delete someone else's song.
LidarrTrackFile? lidarrUnmappedFileFor(
  LibraryItem song,
  List<LidarrTrackFile> files,
) {
  final title = normalizeCatalogName(song.name);
  final album = normalizeCatalogName(_withoutEdition(song.albumName ?? ''));
  if (title.isEmpty || album.isEmpty) return null;
  final artists = _artistNamesOf(song);
  final number = song.indexNumber;
  // The track number right before the title: "… 07 - Title" reads
  // "…07title" once normalised.
  final numbered = RegExp('(^|\\D)0*$number${RegExp.escape(title)}\$');
  final matches = <LidarrTrackFile>[];
  for (final file in files) {
    final parts = file.path.replaceAll(r'\', '/').split('/');
    if (parts.length < 3) continue;
    final [artistDir, albumDir, name] = parts.sublist(parts.length - 3);
    final stem = _stem(name);
    if (artists.contains(normalizeCatalogName(artistDir)) &&
        normalizeCatalogName(_withoutEdition(albumDir)) == album &&
        (number > 0
            ? numbered.hasMatch(normalizeCatalogName(stem))
            : normalizeCatalogName(stem).endsWith(title))) {
      matches.add(file);
    }
  }
  return matches.singleOrNull;
}

String _stem(String name) {
  final dot = name.lastIndexOf('.');
  return dot > 0 ? name.substring(0, dot) : name;
}

/// The albums among [albums] titled [title]: the same title, or the same
/// once an edition note such as "(Deluxe)" is dropped. Albums with files
/// come first.
List<LidarrAlbum> lidarrAlbumsTitled(String title, List<LidarrAlbum> albums) {
  final exact = normalizeCatalogName(title);
  final bare = normalizeCatalogName(_withoutEdition(title));
  final matches = [
    for (final album in albums)
      if (normalizeCatalogName(album.title) == exact) album,
  ];
  if (matches.isEmpty && bare.isNotEmpty) {
    matches.addAll([
      for (final album in albums)
        if (normalizeCatalogName(_withoutEdition(album.title)) == bare) album,
    ]);
  }
  return matches..sort((a, b) => b.trackFileCount.compareTo(a.trackFileCount));
}

String _withoutEdition(String title) =>
    title.replaceAll(RegExp(r'\s*[\(\[][^\)\]]*[\)\]]\s*'), ' ').trim();

/// The track among [tracks] (all with files) that is [song]: by MusicBrainz
/// recording, else by title, told apart by disc and track number. Null when
/// it is not certain.
LidarrTrack? lidarrTrackFor(LibraryItem song, List<LidarrTrack> tracks) {
  final recordings = musicBrainzIds(
    song.externalIds[ExternalIdProvider.musicBrainzRecording],
  );
  if (recordings.isNotEmpty) {
    final byRecording = tracks
        .where((t) => recordings.contains(t.foreignRecordingId))
        .toList();
    if (byRecording.length == 1) return byRecording.single;
  }
  final disc = song.discNumber ?? 1;
  final number = song.indexNumber;
  bool samePlace(LidarrTrack track) =>
      number > 0 &&
      track.mediumNumber == disc &&
      (track.trackNumber == number || track.absoluteTrackNumber == number);

  final title = normalizeCatalogName(song.name);
  final bare = normalizeCatalogName(_withoutEdition(song.name));
  final sameTitle = [
    for (final track in tracks)
      if (normalizeCatalogName(track.title) == title) track,
  ];
  if (sameTitle.length == 1) return sameTitle.single;
  if (sameTitle.length > 1) return sameTitle.where(samePlace).singleOrNull;

  // "Song (Remastered)" against "Song": only where the numbers agree too.
  final close = [
    for (final track in tracks)
      if (bare.isNotEmpty &&
          normalizeCatalogName(_withoutEdition(track.title)) == bare &&
          samePlace(track))
        track,
  ];
  return close.singleOrNull;
}

/// What to say once the server began copying [count] songs.
String serverDownloadMessage(int count, {int failed = 0}) {
  final what = count == 1 ? 'the song' : '$count songs';
  final rest = failed > 0 ? ' ($failed could not be found)' : '';
  return 'Downloading $what to the server$rest. Lidarr picks '
      '${count == 1 ? 'it' : 'them'} up in a few minutes.';
}

/// What to say after a delete of [name] (a song or an album).
String serverDeleteMessage(ServerDeleteResult result, String name) {
  final deleted = result.deleted.length;
  final missing = result.notFound.length;
  final failed = result.failed.length;
  final total = deleted + missing + failed;
  if (total == 1) {
    if (deleted == 1) return 'Deleted the file of "$name" from the server';
    if (missing == 1) return 'Lidarr has no file for "$name"';
    return 'Could not delete the file of "$name"';
  }
  if (deleted == total) return 'Deleted $deleted files from the server';
  return [
    'Deleted $deleted of $total files',
    if (missing > 0) '$missing not found in Lidarr',
    if (failed > 0) '$failed failed',
  ].join('; ');
}
