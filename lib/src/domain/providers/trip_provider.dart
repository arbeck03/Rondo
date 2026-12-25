import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/platform/disk_space.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/clock_provider.dart';
import 'package:jplayer/src/domain/providers/comes_back_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// What goes in the bag (board `Pack`).
typedef PackWish = ({int hours, bool middle, bool due, bool unplayed});

/// Albums nothing was ever played of. The artists who are played most come
/// first, two albums of each at a time, and among equals another order every
/// day.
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
  final albums =
      [
          for (final album in history.albums.values)
            if (album.length > 1 &&
                !played.contains(album.id) &&
                album.songs.every((song) => song.userData.playCount == 0))
              album,
        ]
        ..shuffle(Random(ref.watch(currentDayProvider).hashCode))
        ..sort((a, b) => plays(b).compareTo(plays(a)));
  // Without this one artist's whole work would fill the bag.
  final turns = <int, List<HistoryAlbum>>{};
  final seen = <String, int>{};
  for (final album in albums) {
    final before = seen.update(
      nameKey(album.artist),
      (n) => n + 1,
      ifAbsent: () => 0,
    );
    (turns[before ~/ 2] ??= []).add(album);
  }
  return [
    for (final turn in turns.keys.toList()..sort()) ...turns[turn]!,
  ];
});

/// Albums saved as a whole, not for a playlist or as single songs.
final _wholeAlbumIdsProvider = FutureProvider.autoDispose<Set<String>>((ref) {
  ref.watch(downloadsRevisionProvider);
  return ref.watch(downloadDatabaseProvider).albumIds();
});

/// The bag for a trip, before anything is saved.
final AutoDisposeProviderFamily<AsyncValue<PackPlan>, PackWish>
packPlanProvider = Provider.autoDispose.family((ref, wish) {
  final history = ref.watch(listeningHistoryProvider);
  final saved = ref.watch(_wholeAlbumIdsProvider);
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

/// Asks the system for the free space; replaced in tests.
final diskSpaceReaderProvider = Provider<Future<int?> Function()>(
  (ref) => () async {
    final root = DownloadPaths.root;
    return root == null ? null : freeDiskSpace(root);
  },
);

/// Free bytes where the music is saved, asked again after every change.
final AutoDisposeFutureProvider<int?> diskFreeProvider =
    FutureProvider.autoDispose<int?>((ref) {
      ref.watch(downloadsRevisionProvider);
      return ref.watch(diskSpaceReaderProvider)();
    });

/// An album packed for the trip. [songIds] are the songs it brought: only
/// those may go again.
@immutable
class PackedForTrip {
  const PackedForTrip({
    required this.album,
    required this.bytes,
    required this.songs,
    this.songIds = const [],
    this.done = false,
  });

  factory PackedForTrip.fromJson(Map<String, dynamic> json) => PackedForTrip(
    album: LibraryItem.fromJson((json['album'] as Map).cast()),
    bytes: json['bytes'] as int? ?? 0,
    songs: json['songs'] as int? ?? 0,
    songIds: (json['songIds'] as List).cast(),
    done: json['done'] as bool? ?? false,
  );

  final LibraryItem album;

  /// About how much it takes.
  final int bytes;
  final int songs;
  final List<String> songIds;
  final bool done;

  PackedForTrip copyWith({List<String>? songIds, bool? done}) => PackedForTrip(
    album: album,
    bytes: bytes,
    songs: songs,
    songIds: songIds ?? this.songIds,
    done: done ?? this.done,
  );

  Map<String, dynamic> toJson() => {
    'album': album.toJson(),
    'bytes': bytes,
    'songs': songs,
    'songIds': songIds,
    'done': done,
  };
}

/// The trip that was packed for.
@immutable
class Trip {
  const Trip({
    required this.kind,
    required this.removeWhenHome,
    this.albums = const {},
    this.awaySince,
    this.over = false,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    kind: TripKind.values.asNameMap()[json['kind']] ?? TripKind.longer,
    removeWhenHome: json['removeWhenHome'] as bool? ?? false,
    albums: {
      for (final entry in json['albums'] as List)
        if (PackedForTrip.fromJson((entry as Map).cast()) case final packed)
          packed.album.id: packed,
    },
    awaySince: DateTime.tryParse(json['awaySince'] as String? ?? ''),
    over: json['over'] as bool? ?? false,
  );

  final TripKind kind;
  final bool removeWhenHome;

  /// By album id, in the order they are saved.
  final Map<String, PackedForTrip> albums;

  /// Since when this computer is away from the server's home address.
  final DateTime? awaySince;

  /// Its music is on the way out: nothing may be saved for it any more.
  final bool over;

  int get bytes => albums.values.fold(0, (sum, album) => sum + album.bytes);
  Iterable<PackedForTrip> get waiting =>
      albums.values.where((album) => !album.done);

  Trip copyWith({
    Map<String, PackedForTrip>? albums,
    DateTime? Function()? awaySince,
    bool? over,
  }) => Trip(
    kind: kind,
    removeWhenHome: removeWhenHome,
    albums: albums ?? this.albums,
    awaySince: awaySince == null ? this.awaySince : awaySince(),
    over: over ?? this.over,
  );

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'removeWhenHome': removeWhenHome,
    'albums': [for (final album in albums.values) album.toJson()],
    'awaySince': ?awaySince?.toIso8601String(),
    'over': over,
  };
}

/// Saves what was packed for a trip with the download service, one album
/// after the other, goes on after a restart, and lets the music go when the
/// trip is over. It deletes only the songs it brought.
class TripPacker extends StateNotifier<Trip?> {
  TripPacker(this._ref, {required this.serverId, required this.userId})
    : super(null) {
    ready = _restore();
    _ref
      ..listen(serverConnectionProvider, (_, _) {
        _failed.clear();
        unawaited(run());
      })
      ..listen(downloadsRevisionProvider, (_, _) => unawaited(run()));
  }

  /// Left free on the disk, whatever happens.
  static const spare = 500 * 1024 * 1024;

  final Ref _ref;
  final String? serverId;
  final String? userId;
  late final Future<void> ready;
  bool _running = false;

  @visibleForTesting
  bool get isRunning => _running;
  bool _again = false;

  /// Not saved since the start: tried again with the next connection.
  final _failed = <String>{};

  String get _key => 'trip.$serverId.$userId';
  DateTime get _now => _ref.read(clockProvider)();

  Future<void> _restore() async {
    if (serverId == null || userId == null) return;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    if (!mounted) return;
    if (prefs.getString(_key) case final stored?) {
      try {
        state = Trip.fromJson(jsonDecode(stored) as Map<String, dynamic>);
      } on Object catch (error) {
        debugPrint('[Trip] unreadable: $error');
      }
    }
    if (state != null) unawaited(Future<void>(run));
  }

  Future<void> _set(Trip? next) async {
    if (!mounted) return;
    state = next;
    if (serverId == null || userId == null) return;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    // What is there now, not what was when this waited its turn.
    if (!mounted) return;
    if (state case final trip?) {
      await prefs.setString(_key, jsonEncode(trip.toJson()));
    } else {
      await prefs.remove(_key);
    }
  }

  Future<void> _put(PackedForTrip packed) async {
    final trip = state;
    if (trip == null || !trip.albums.containsKey(packed.album.id)) return;
    await _set(
      trip.copyWith(albums: {...trip.albums, packed.album.id: packed}),
    );
  }

  Future<void> _drop(String id) async {
    final trip = state;
    if (trip == null || !trip.albums.containsKey(id)) return;
    final albums = {...trip.albums}..remove(id);
    await _set(albums.isEmpty ? null : trip.copyWith(albums: albums));
  }

  /// Saves [plan] for a trip; what an earlier trip left here stays with it.
  Future<void> pack(
    PackPlan plan, {
    required TripKind kind,
    required bool removeWhenHome,
  }) async {
    await ready;
    _failed.clear();
    await _set(
      Trip(
        kind: kind,
        removeWhenHome: removeWhenHome,
        albums: {
          ...?state?.albums,
          for (final album in plan.albums)
            album.album.id:
                state?.albums[album.album.id] ??
                PackedForTrip(
                  album: album.album,
                  bytes: album.bytes,
                  songs: album.songs,
                ),
        },
      ),
    );
    await run();
  }

  /// Saves nothing more; what is here stays packed.
  Future<void> stop() async {
    final trip = state;
    if (trip == null) return;
    final done = {
      for (final MapEntry(:key, :value) in trip.albums.entries)
        if (value.done) key: value,
    };
    await _set(done.isEmpty ? null : trip.copyWith(albums: done));
  }

  /// The trip is over: its music goes.
  Future<int> unpack() async {
    await ready;
    final trip = state;
    if (trip == null) return 0;
    // Stored first, so closing the app in between leaves nothing behind.
    await _set(trip.copyWith(over: true));
    for (final packed in trip.albums.values) {
      await _ref
          .read(downloadManagerProvider)
          .releaseAlbum(packed.album.id, packed.songIds);
      await _drop(packed.album.id);
    }
    return trip.albums.length;
  }

  /// The trip is over, but its music stays, as if saved by hand.
  Future<void> keep() async {
    await ready;
    await _set(null);
  }

  /// Does what is due: saves what waits, or notices the way home.
  Future<void> run() async {
    await ready;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        if (!mounted || state == null) return;
        if (state!.over) {
          await unpack();
          return;
        }
        await _forgetDeleted();
        await _checkHome();
        await _saveWaiting();
      } while (_again && mounted);
    } on Object catch (error) {
      debugPrint('[Trip] $error');
    } finally {
      _running = false;
    }
  }

  /// An album somebody deleted is no longer packed.
  Future<void> _forgetDeleted() async {
    final here = await _ref.read(downloadDatabaseProvider).albumIds();
    for (final packed in [...?state?.albums.values]) {
      if (packed.done && !here.contains(packed.album.id)) {
        await _drop(packed.album.id);
      }
    }
  }

  /// The trip is over when the server is near again after being gone as long
  /// as such a trip takes.
  Future<void> _checkHome() async {
    final trip = state;
    if (trip == null || !mounted) return;
    final home =
        // With an away address too, only the one at home is home.
        _ref.read(serverConnectionProvider) == ServerConnection.direct &&
        !_ref.read(manualOfflineProvider);
    final since = trip.awaySince;
    if (!home) {
      // Until all is packed, no connection only means no connection.
      if (since == null && trip.waiting.isEmpty) {
        await _set(trip.copyWith(awaySince: () => _now));
      }
      return;
    }
    if (since == null) return;
    if (_now.difference(since) < trip.kind.away) {
      // Only out for a while.
      await _set(trip.copyWith(awaySince: () => null));
      return;
    }
    if (!trip.removeWhenHome) return;
    final playback = _ref.read(playbackProvider);
    final index = playback.currentMediaIndex;
    final playing = index == null
        ? null
        : playback.songs.elementAtOrNull(index)?.albumId;
    if (trip.albums.containsKey(playing)) return;
    final count = await unpack();
    if (mounted) _ref.read(homeAgainProvider.notifier).state = count;
  }

  Future<void> _saveWaiting() async {
    while (mounted) {
      if (_ref.read(isOfflineProvider)) return;
      final next = state?.waiting
          .where((packed) => !_failed.contains(packed.album.id))
          .firstOrNull;
      if (next == null || state!.over) return;
      await _saveOne(next);
    }
  }

  Future<void> _saveOne(PackedForTrip packed) async {
    final id = packed.album.id;
    final client = _ref.read(mediaServerClientProvider);
    final database = _ref.read(downloadDatabaseProvider);
    try {
      final songs = (await client.getSongs(id)).items;
      final there = await database.downloadedIds([for (final s in songs) s.id]);
      if (!mounted || !(state?.albums.containsKey(id) ?? false)) return;
      if (await database.isAlbumDownloaded(id) && packed.songIds.isEmpty) {
        // Saved by hand in the meantime: not the trip's to delete.
        await _drop(id);
        return;
      }
      final free = await _ref.read(diskSpaceReaderProvider)();
      if (!mounted) return;
      if (free != null && free < packed.bytes + spare) {
        _failed.add(id);
        return;
      }
      // Remembered before the first song arrives, so a crash in between
      // leaves nothing nobody knows about.
      final brought = packed.copyWith(
        songIds: {
          ...packed.songIds,
          for (final song in songs)
            if (!there.contains(song.id)) song.id,
        }.toList(),
      );
      await _put(brought);
      await _ref
          .read(downloadManagerProvider)
          .downloadAlbum(packed.album, songs);
      if (!mounted) return;
      if (await database.isAlbumDownloaded(id)) {
        await _put(brought.copyWith(done: true));
      } else {
        _failed.add(id);
      }
    } on Object catch (error) {
      debugPrint('[Trip] $id not saved yet: $error');
      _failed.add(id);
    }
  }
}

final tripProvider = StateNotifierProvider<TripPacker, Trip?>(
  (ref) => TripPacker(
    ref,
    serverId: ref.watch(currentServerIdProvider),
    userId: ref.watch(currentUserProvider.select((user) => user?.userId)),
  ),
);

/// How many albums went because the trip is over, for the app to say.
final homeAgainProvider = StateProvider<int?>((ref) => null);
