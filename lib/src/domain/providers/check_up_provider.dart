import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/http/user_agent.dart';
import 'package:jplayer/src/core/library/check_up.dart';
import 'package:jplayer/src/core/musicbrainz/cover_art_finder.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/album_cover_store.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/data/services/server_cover_image.dart';
import 'package:jplayer/src/domain/providers/chosen_covers_provider.dart';
import 'package:jplayer/src/domain/providers/clock_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/musicbrainz_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// What the server answered about the covers so far.
@immutable
class CoverScan {
  const CoverScan({
    this.looked = const {},
    this.skipped = const {},
    this.running = false,
  });

  /// Whether the album has a cover, by album id.
  final Map<String, bool> looked;

  /// Albums whose picking was skipped: they aren't offered again.
  final Set<String> skipped;
  final bool running;

  CoverScan copyWith({
    Map<String, bool>? looked,
    Set<String>? skipped,
    bool? running,
  }) => CoverScan(
    looked: looked ?? this.looked,
    skipped: skipped ?? this.skipped,
    running: running ?? this.running,
  );
}

/// Asks the server for one small cover after the other, with a pause in
/// between, and keeps the answers in a file: the next check-up only asks
/// about new albums.
class CoverScanner extends StateNotifier<CoverScan> {
  CoverScanner(
    this._ref, {
    required this.serverId,
    this.fetch = AlbumCoverStore.fetch,
    this.pause = const Duration(milliseconds: 120),
  }) : super(const CoverScan()) {
    ready = _restore();
  }

  static const _size = 64;
  static const _saveEvery = 25;

  /// Covers are asked for again after this long: one may have been added.
  static const _missingAge = Duration(days: 1);

  final Ref _ref;
  final String? serverId;
  final Future<List<int>?> Function(Uri uri) fetch;
  final Duration pause;
  late final Future<void> ready;

  Future<File> _file() async {
    final directory = await _ref.read(recommendationsDirectoryProvider);
    final name = base64Url.encode(utf8.encode(serverId ?? ''));
    return File('${directory.path}/covers-$name.json');
  }

  Future<void> _restore() async {
    if (serverId == null) return;
    try {
      final file = await _file();
      if (!file.existsSync()) return;
      final json = jsonDecode(await file.readAsString()) as Map;
      final at = DateTime.tryParse(json['at'] as String? ?? '');
      final fresh =
          at != null &&
          _ref.read(clockProvider)().difference(at).abs() < _missingAge;
      if (!mounted) return;
      state = CoverScan(
        looked: {
          for (final id in json['with'] as List) id as String: true,
          if (fresh)
            for (final id in json['without'] as List) id as String: false,
        },
        skipped: (json['skipped'] as List).cast<String>().toSet(),
      );
    } on Object catch (error) {
      debugPrint('[CheckUp] cover list unreadable: $error');
    }
  }

  Future<void> _save() async {
    if (serverId == null || !mounted) return;
    final now = state;
    try {
      final file = await _file();
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(
        jsonEncode({
          'at': _ref.read(clockProvider)().toIso8601String(),
          'with': [
            for (final entry in now.looked.entries)
              if (entry.value) entry.key,
          ],
          'without': [
            for (final entry in now.looked.entries)
              if (!entry.value) entry.key,
          ],
          'skipped': [...now.skipped],
        }),
        flush: true,
      );
      await temp.rename(file.path);
    } on Object catch (error) {
      debugPrint('[CheckUp] cover list not saved: $error');
    }
  }

  Future<void> run() async {
    await ready;
    if (!mounted || state.running) return;
    state = state.copyWith(running: true);
    try {
      final albums = await _ref.read(libraryAlbumsProvider.future);
      final pictures = <String, int>{};
      for (final album in albums.values) {
        final picture = ImageService.coverPictureOf(album.item.images.primary);
        if (picture != null) pictures[picture] = (pictures[picture] ?? 0) + 1;
      }
      var asked = 0;
      for (final album in albums.values) {
        if (!mounted || _ref.read(isOfflineProvider)) return;
        if (state.looked.containsKey(album.id)) continue;
        final picture = ImageService.coverPictureOf(album.item.images.primary);
        final bool? has;
        if (picture != null && pictures[picture]! > 1) {
          // Navidrome's stand-in: one picture for several albums.
          has = false;
        } else {
          has = await _hasCover(album);
          if (!mounted) return;
          await Future<void>.delayed(pause);
        }
        if (!mounted) return;
        // Not answered: asked again next time.
        if (has == null) continue;
        state = state.copyWith(looked: {...state.looked, album.id: has});
        if (++asked % _saveEvery == 0) await _save();
      }
      if (asked > 0) await _save();
    } on Object catch (error) {
      debugPrint('[CheckUp] looking at covers failed: $error');
    } finally {
      if (mounted) state = state.copyWith(running: false);
    }
  }

  Future<bool?> _hasCover(HistoryAlbum album) async {
    final uri = _ref
        .read(mediaServerClientProvider)
        .imageUri(album.item, size: _size);
    if (uri == null) return false;
    try {
      final bytes = await fetch(uri);
      return bytes != null &&
          AlbumCoverStore.isPicture(bytes) &&
          !isServerPlaceholderCover(Uint8List.fromList(bytes));
    } on Object catch (error) {
      debugPrint('[CheckUp] cover of "${album.item.name}": $error');
      return null;
    }
  }

  Future<void> skip(String albumId) async {
    state = state.copyWith(skipped: {...state.skipped, albumId});
    await _save();
  }
}

final coverScanProvider = StateNotifierProvider<CoverScanner, CoverScan>(
  (ref) => CoverScanner(ref, serverId: ref.watch(currentServerIdProvider)),
);

typedef CheckUp = ({
  int albums,
  int good,
  Map<CheckUpKind, List<CheckUpFinding>> findings,
});

final _songFindingsProvider =
    FutureProvider<Map<CheckUpKind, List<CheckUpFinding>>>((ref) async {
      final albums = await ref.watch(libraryAlbumsProvider.future);
      return checkUp(albums.values);
    });

/// Everything the check-up knows so far.
final checkUpProvider = Provider<AsyncValue<CheckUp>>((ref) {
  final library = ref.watch(libraryAlbumsProvider);
  final songs = ref.watch(_songFindingsProvider);
  if (!library.hasValue || !songs.hasValue) {
    final error = library.error ?? songs.error;
    return error == null
        ? const AsyncLoading()
        : AsyncError(error, StackTrace.empty);
  }
  final albums = library.requireValue;
  final chosen = ref.watch(chosenCoversProvider);
  final scan = ref.watch(coverScanProvider);
  final findings = {
    ...songs.requireValue,
    CheckUpKind.cover: [
      for (final album in albums.values)
        if (scan.looked[album.id] == false &&
            !chosen.containsKey(album.id) &&
            !scan.skipped.contains(album.id))
          CheckUpFinding(album),
    ],
  };
  final wrong = {
    for (final list in findings.values)
      for (final finding in list) finding.album.id,
  };
  return AsyncData((
    albums: albums.length,
    good: albums.length - wrong.length,
    findings: findings,
  ));
});

final coverArtFinderProvider = Provider<CoverArtFinder>(
  (ref) => CoverArtFinder(
    musicBrainz: ref.watch(musicBrainzClientProvider),
    userAgent: rondoUserAgent(),
  ),
);

/// Covers MusicBrainz knows for an album.
final AutoDisposeFutureProviderFamily<
  List<String>,
  ({String artist, String album})
>
coverChoicesProvider = FutureProvider.autoDispose.family(
  (ref, key) => ref
      .watch(coverArtFinderProvider)
      .covers(artist: key.artist, album: key.album),
);

/// Fetches a picked cover; replaced in tests.
final coverFetcherProvider = Provider<Future<List<int>?> Function(Uri uri)>(
  (ref) => AlbumCoverStore.fetch,
);
