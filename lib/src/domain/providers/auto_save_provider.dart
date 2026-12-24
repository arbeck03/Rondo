import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/core/platform/phone_storage.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

/// Why Rondo saved an album by itself.
enum KeptFor { trip, middle }

/// An album Rondo saves by itself. [songIds] are the songs it brought: only
/// those may go again.
@immutable
class KeptAlbum {
  const KeptAlbum({
    required this.album,
    required this.reasons,
    this.songIds = const [],
    this.bytes = 0,
    this.songs = 0,
    this.done = false,
  });

  factory KeptAlbum.fromJson(Map<String, dynamic> json) => KeptAlbum(
    album: LibraryItem.fromJson((json['album'] as Map).cast()),
    reasons: {
      for (final name in json['reasons'] as List)
        ?KeptFor.values.asNameMap()[name],
    },
    songIds: (json['songIds'] as List).cast(),
    bytes: json['bytes'] as int? ?? 0,
    songs: json['songs'] as int? ?? 0,
    done: json['done'] as bool? ?? false,
  );

  final LibraryItem album;
  final Set<KeptFor> reasons;
  final List<String> songIds;

  /// About how much it takes, before it is there.
  final int bytes;
  final int songs;
  final bool done;

  KeptAlbum copyWith({
    Set<KeptFor>? reasons,
    List<String>? songIds,
    int? songs,
    bool? done,
  }) => KeptAlbum(
    album: album,
    reasons: reasons ?? this.reasons,
    songIds: songIds ?? this.songIds,
    bytes: bytes,
    songs: songs ?? this.songs,
    done: done ?? this.done,
  );

  Map<String, dynamic> toJson() => {
    'album': album.toJson(),
    'reasons': [for (final reason in reasons) reason.name],
    'songIds': songIds,
    'bytes': bytes,
    'songs': songs,
    'done': done,
  };
}

/// The trip that was packed for.
@immutable
class Trip {
  const Trip({
    required this.kind,
    required this.removeWhenHome,
    this.awaySince,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    kind: TripKind.values.asNameMap()[json['kind']] ?? TripKind.longer,
    removeWhenHome: json['removeWhenHome'] as bool? ?? false,
    awaySince: DateTime.tryParse(json['awaySince'] as String? ?? ''),
  );

  final TripKind kind;
  final bool removeWhenHome;

  /// Since when the phone is away from its Wi-Fi and server.
  final DateTime? awaySince;

  Trip away(DateTime? since) =>
      Trip(kind: kind, removeWhenHome: removeWhenHome, awaySince: since);

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'removeWhenHome': removeWhenHome,
    'awaySince': ?awaySince?.toIso8601String(),
  };
}

/// Why nothing is being saved at the moment.
enum SaveHalt { paused, noWifi, offline, noRoom }

@immutable
class AutoSaves {
  const AutoSaves({
    this.albums = const {},
    this.trip,
    this.paused = false,
    this.refused = const {},
    this.favourites,
    this.halt,
  });

  /// By album id, in the order they are saved.
  final Map<String, KeptAlbum> albums;
  final Trip? trip;
  final bool paused;

  /// Half heard albums somebody deleted: they don't come back by themselves.
  final Set<String> refused;

  /// The favourites that were there already: only newer ones are saved. Null
  /// until they were read.
  final Set<String>? favourites;

  /// Not stored: what holds the saving up now.
  final SaveHalt? halt;

  Iterable<KeptAlbum> get packed =>
      albums.values.where((entry) => entry.reasons.contains(KeptFor.trip));

  bool get working => albums.values.any((entry) => !entry.done);

  AutoSaves copyWith({
    Map<String, KeptAlbum>? albums,
    Trip? Function()? trip,
    bool? paused,
    Set<String>? refused,
    Set<String>? Function()? favourites,
    SaveHalt? Function()? halt,
  }) => AutoSaves(
    albums: albums ?? this.albums,
    trip: trip == null ? this.trip : trip(),
    paused: paused ?? this.paused,
    refused: refused ?? this.refused,
    favourites: favourites == null ? this.favourites : favourites(),
    halt: halt == null ? this.halt : halt(),
  );
}

/// Saves music without being asked: the pack for a trip, albums in the
/// middle of being heard, and new favourites. It remembers in the settings
/// file of the phone what it brought, goes on after a restart, and deletes
/// nothing else.
class AutoSaver extends StateNotifier<AutoSaves> {
  AutoSaver(this._ref, {required this.serverId, required this.userId})
    : super(const AutoSaves()) {
    ready = _restore();
    _ref
      ..listen(isOfflineProvider, (_, _) => _onNetwork())
      ..listen(networkTypeProvider, (_, _) => _onNetwork())
      ..listen(settingProvider(AppSetting.downloadSyncOnCellular), (_, _) {
        unawaited(run());
      })
      ..listen(saveLimitProvider, (_, _) => unawaited(run()))
      ..listen(settingProvider(AppSetting.saveMiddle), (_, _) {
        unawaited(run());
      })
      ..listen(settingProvider(AppSetting.saveFavourites), (_, on) {
        // Switched on later, it starts from what is a favourite then.
        if (!on) unawaited(_update(state.copyWith(favourites: () => null)));
        unawaited(run());
      })
      ..listen(resumePointsProvider, (_, _) => unawaited(run()))
      ..listen(favouritesChangedProvider, (_, _) => unawaited(run()))
      ..listen(deletedAlbumProvider, (_, deleted) {
        if (deleted != null) unawaited(_onDeleted(deleted.id));
      });
  }

  /// How many half heard albums are kept at once.
  static const middleLimit = 10;

  /// Left free on the phone, whatever happens.
  static const spare = 500 * 1024 * 1024;

  static String keyOf(String serverId, String userId) =>
      'auto_saves.$serverId.$userId';

  final Ref _ref;
  final String? serverId;
  final String? userId;
  late final Future<void> ready;
  bool _running = false;
  bool _again = false;

  @visibleForTesting
  bool get isRunning => _running;

  /// Failed since the start: tried again with the next connection.
  final _failed = <String>{};

  DateTime get _now => _ref.read(clockProvider)();

  Future<void> _restore() async {
    if (serverId == null || userId == null) return;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    final stored = prefs.getString(keyOf(serverId!, userId!));
    if (!mounted) return;
    if (stored != null) {
      try {
        final json = jsonDecode(stored) as Map<String, dynamic>;
        state = AutoSaves(
          albums: {
            for (final entry in json['albums'] as List)
              if (KeptAlbum.fromJson((entry as Map).cast()) case final kept)
                kept.album.id: kept,
          },
          trip: json['trip'] == null
              ? null
              : Trip.fromJson((json['trip'] as Map).cast()),
          paused: json['paused'] as bool? ?? false,
          refused: (json['refused'] as List? ?? const [])
              .cast<String>()
              .toSet(),
          favourites: (json['favourites'] as List?)?.cast<String>().toSet(),
        );
      } on Object catch (error) {
        debugPrint('[AutoSave] the list is unreadable: $error');
      }
    }
    unawaited(Future<void>(_onNetwork));
  }

  Future<void> _update(AutoSaves next) async {
    if (!mounted) return;
    state = next;
    if (serverId == null || userId == null) return;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    // What is there now, not what was when this waited its turn.
    if (!mounted) return;
    await prefs.setString(
      keyOf(serverId!, userId!),
      jsonEncode({
        'albums': [for (final kept in state.albums.values) kept.toJson()],
        'trip': state.trip?.toJson(),
        'paused': state.paused,
        'refused': [...state.refused],
        'favourites': state.favourites?.toList(),
      }),
    );
  }

  Future<void> _put(KeptAlbum kept) =>
      _update(state.copyWith(albums: {...state.albums, kept.album.id: kept}));

  Future<void> _drop(String id) =>
      _update(state.copyWith(albums: {...state.albums}..remove(id)));

  // ---- Asked for --------------------------------------------------------

  /// Saves [plan] for a trip.
  Future<void> pack(
    PackPlan plan, {
    required TripKind kind,
    required bool removeWhenHome,
  }) async {
    await ready;
    _failed.clear();
    await _update(
      state.copyWith(
        paused: false,
        trip: () => Trip(kind: kind, removeWhenHome: removeWhenHome),
        albums: {
          ...state.albums,
          for (final album in plan.albums)
            album.album.id: switch (state.albums[album.album.id]) {
              final kept? => kept.copyWith(
                reasons: {...kept.reasons, KeptFor.trip},
              ),
              null => KeptAlbum(
                album: album.album,
                reasons: const {KeptFor.trip},
                bytes: album.bytes,
                songs: album.songs,
              ),
            },
        },
      ),
    );
    await run();
  }

  /// Empties the bag: only what the pack brought.
  Future<void> unpack() async {
    await ready;
    await _update(state.copyWith(trip: () => null));
    for (final kept in [...state.packed]) {
      await _release(kept.album.id, KeptFor.trip);
    }
  }

  /// The trip is over, but its music stays, as if saved by hand.
  Future<void> keepPack() async {
    await ready;
    final packed = {
      for (final kept in state.packed)
        if (kept.done) kept.album.id,
    };
    await _update(
      state.copyWith(
        trip: () => null,
        albums: {
          for (final MapEntry(key: id, value: kept) in state.albums.entries)
            if (!packed.contains(id)) id: kept,
        },
      ),
    );
    for (final kept in [...state.packed]) {
      await _release(kept.album.id, KeptFor.trip);
    }
  }

  /// From now on [albumId] is the reader's own.
  Future<void> keep(String albumId) => _drop(albumId);

  Future<void> pause() async {
    await _update(state.copyWith(paused: true));
    final manager = _ref.read(downloadManagerProvider);
    for (final kept in state.albums.values) {
      if (!kept.done) await manager.cancelCollection(kept.album.id);
    }
  }

  Future<void> goOn() async {
    _failed.clear();
    await _update(state.copyWith(paused: false));
    await run();
  }

  // ---- By itself --------------------------------------------------------

  void _onNetwork() {
    _failed.clear();
    unawaited(run());
  }

  Future<void> _onDeleted(String id) async {
    final kept = state.albums[id];
    if (kept == null) return;
    await _update(
      state.copyWith(
        albums: {...state.albums}..remove(id),
        refused: kept.reasons.contains(KeptFor.middle)
            ? {...state.refused, id}
            : null,
      ),
    );
  }

  Future<void> _release(String id, KeptFor reason) async {
    final kept = state.albums[id];
    if (kept == null) return;
    final left = {...kept.reasons}..remove(reason);
    if (left.isNotEmpty) return _put(kept.copyWith(reasons: left));
    await _drop(id);
    await _ref.read(downloadManagerProvider).releaseAlbum(id, kept.songIds);
  }

  Future<SaveHalt?> _halt() async {
    if (state.paused) return SaveHalt.paused;
    if (_ref.read(isOfflineProvider) || _ref.read(manualOfflineProvider)) {
      return SaveHalt.offline;
    }
    if (_ref.read(settingProvider(AppSetting.downloadSyncOnCellular))) {
      return null;
    }
    await _ref.read(networkTypeProvider.notifier).ready;
    return !mounted || _ref.read(networkTypeProvider) == NetworkType.wifi
        ? null
        : SaveHalt.noWifi;
  }

  /// Does what the rules ask for and saves what waits.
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
        if (!mounted || userId == null) return;
        await _checkTrip();
        await _applyMiddle();
        final halt = await _halt();
        if (!mounted) return;
        if (halt == null) await _saveFavourites();
        await _saveWaiting();
      } while (_again && mounted);
    } on Object catch (error) {
      debugPrint('[AutoSave] $error');
    } finally {
      _running = false;
    }
  }

  /// Notices the trip, and that it is over: back on Wi-Fi with the server
  /// after being gone as long as such a trip takes.
  Future<void> _checkTrip() async {
    final trip = state.trip;
    if (trip == null) {
      // The app was closed in the middle of emptying the bag.
      for (final kept in [...state.packed]) {
        await _release(kept.album.id, KeptFor.trip);
      }
      return;
    }
    await _ref.read(networkTypeProvider.notifier).ready;
    if (!mounted) return;
    final home =
        // With an away address too, only the one at home is home.
        _ref.read(serverConnectionProvider) == ServerConnection.direct &&
        _ref.read(networkTypeProvider) == NetworkType.wifi;
    final since = trip.awaySince;
    if (!home) {
      // Until all is packed, no connection only means no connection.
      if (since == null && state.packed.every((kept) => kept.done)) {
        await _update(state.copyWith(trip: () => trip.away(_now)));
      }
      return;
    }
    if (since == null) return;
    if (_now.difference(since) < trip.kind.away) {
      // Only out for a while.
      await _update(state.copyWith(trip: () => trip.away(null)));
      return;
    }
    if (!trip.removeWhenHome) return;
    final playing = _playingAlbumId();
    if (state.packed.any((kept) => kept.album.id == playing)) return;
    final count = state.packed.length;
    await unpack();
    if (mounted) _ref.read(homeAgainProvider.notifier).state = count;
  }

  String? _playingAlbumId() {
    final playback = _ref.read(playbackProvider);
    final index = playback.currentMediaIndex;
    return index == null
        ? null
        : playback.songs.elementAtOrNull(index)?.albumId;
  }

  Future<void> _applyMiddle() async {
    final on = _ref.read(settingProvider(AppSetting.saveMiddle));
    final kept = [
      for (final entry in state.albums.values)
        if (entry.reasons.contains(KeptFor.middle)) entry.album.id,
    ];
    if (!on && kept.isEmpty) return;
    // From all libraries: picking another one doesn't finish an album.
    final points = await _ref.read(resumePointDatabaseProvider).recent();
    if (!mounted) return;
    final middle = [
      for (final point in points)
        if (point.item.kind == ItemKind.album && !point.item.octoExternal)
          point.item,
    ];
    final ids = {for (final album in middle) album.id};
    final playing = _playingAlbumId();
    for (final id in kept) {
      if (!ids.contains(id) && id != playing) {
        await _release(id, KeptFor.middle);
      }
    }
    // An album that is finished may be started anew.
    if (state.refused.any((id) => !ids.contains(id))) {
      await _update(
        state.copyWith(refused: state.refused.intersection(ids)),
      );
    }
    if (!on || !mounted) return;
    final own = await _ref.read(downloadDatabaseProvider).albumIds();
    for (final album in middle.take(middleLimit)) {
      if (!mounted) return;
      if (state.refused.contains(album.id)) continue;
      final entry = state.albums[album.id];
      if (entry != null) {
        if (entry.reasons.contains(KeptFor.middle)) continue;
        await _put(
          entry.copyWith(reasons: {...entry.reasons, KeptFor.middle}),
        );
      } else if (!own.contains(album.id)) {
        await _put(
          KeptAlbum(album: album, reasons: const {KeptFor.middle}),
        );
      }
    }
  }

  /// New favourites are saved like by hand: they never go by themselves.
  Future<void> _saveFavourites() async {
    if (!_ref.read(settingProvider(AppSetting.saveFavourites))) return;
    final client = _ref.read(mediaServerClientProvider);
    final songs = await fetchAllFavouriteSongs(client);
    final albums = (await client.getAlbums(
      const LibraryQuery(filters: {ItemFilterFlag.favorite}, limit: 500),
    )).items;
    if (!mounted) return;
    final now = {for (final item in songs + albums) item.id};
    final known = state.favourites;
    if (known == null) {
      return _update(state.copyWith(favourites: () => now));
    }
    final database = _ref.read(downloadDatabaseProvider);
    final manager = _ref.read(downloadManagerProvider);
    // No longer a favourite: it is news when it becomes one again.
    var seen = known.intersection(now);
    for (final item in albums + songs) {
      if (seen.contains(item.id)) continue;
      if (await _halt() != null || !mounted) break;
      if (item.kind == ItemKind.album) {
        // What Rondo keeps for a while is now kept for good.
        if (state.albums.containsKey(item.id)) await _drop(item.id);
        final list = await client.getSongs(item.id);
        await manager.downloadAlbum(item, list.items);
        if (!await database.isAlbumDownloaded(item.id)) continue;
      } else {
        await _adopt(item);
        if (!await database.isSongDownloaded(item.id)) {
          await manager.downloadSong(item);
        }
        if (!await database.isSongDownloaded(item.id)) continue;
      }
      if (!mounted) return;
      seen = {...seen, item.id};
      await _update(state.copyWith(favourites: () => seen));
    }
    if (!setEquals(seen, state.favourites) && mounted) {
      await _update(state.copyWith(favourites: () => seen));
    }
  }

  /// A favourite song stays when the album Rondo saved it with goes.
  Future<void> _adopt(LibraryItem song) async {
    final kept = state.albums[song.albumId];
    if (kept == null || !kept.songIds.contains(song.id)) return;
    await _put(
      kept.copyWith(
        songIds: [
          for (final id in kept.songIds)
            if (id != song.id) id,
        ],
      ),
    );
  }

  Future<void> _saveWaiting() async {
    while (mounted) {
      final next = state.albums.values
          .where(
            (kept) => !kept.done && !_failed.contains(kept.album.id),
          )
          .firstOrNull;
      final halt = await _halt();
      if (!mounted) return;
      final full = state.halt == SaveHalt.noRoom && state.working;
      if (next != null || !full) {
        if (halt != state.halt) state = state.copyWith(halt: () => halt);
      }
      if (next == null || halt != null) return;
      await _saveOne(next);
    }
  }

  Future<void> _saveOne(KeptAlbum kept) async {
    final id = kept.album.id;
    final client = _ref.read(mediaServerClientProvider);
    final database = _ref.read(downloadDatabaseProvider);
    try {
      final (album, page) = await (
        client.getItem(id, kind: ItemKind.album),
        client.getSongs(id),
      ).wait;
      final songs = page.items;
      final there = await database.downloadedIds([for (final s in songs) s.id]);
      if (!mounted || !state.albums.containsKey(id)) return;
      if (await database.isAlbumDownloaded(id) && kept.songIds.isEmpty) {
        // Saved by hand in the meantime: not Rondo's to delete.
        await _drop(id);
        return;
      }
      // Remembered before the first song arrives, so a crash in between
      // leaves nothing nobody knows about.
      final brought = {
        ...kept.songIds,
        for (final song in songs)
          if (!there.contains(song.id)) song.id,
      };
      final waiting = kept.copyWith(
        songIds: brought.toList(),
        songs: songs.length,
      );
      await _put(waiting);
      final room = await _ref.read(phoneRoomReaderProvider)();
      if (!mounted) return;
      if (room != null && room.free < kept.bytes + spare) {
        state = state.copyWith(halt: () => SaveHalt.noRoom);
        _failed.addAll(state.albums.keys);
        return;
      }
      await _ref.read(downloadManagerProvider).downloadAlbum(album, songs);
      if (!mounted || !state.albums.containsKey(id)) return;
      if (await database.isAlbumDownloaded(id)) {
        final now = state.albums[id];
        if (now != null) await _put(now.copyWith(done: true));
      } else if (!state.paused) {
        _failed.add(id);
      }
    } on Object catch (error) {
      debugPrint('[AutoSave] $id not saved yet: $error');
      _failed.add(id);
    }
  }
}

final autoSaverProvider = StateNotifierProvider<AutoSaver, AutoSaves>(
  (ref) => AutoSaver(
    ref,
    serverId: ref.watch(currentServerIdProvider),
    userId: ref.watch(currentUserProvider.select((user) => user?.userId)),
  ),
);

/// How many albums went because the trip is over, for the app to say.
final homeAgainProvider = StateProvider<int?>((ref) => null);

/// Asks the phone for its room; replaced in tests.
final phoneRoomReaderProvider = Provider<Future<PhoneRoom?> Function()>(
  (ref) => PhoneStorage.room,
);
