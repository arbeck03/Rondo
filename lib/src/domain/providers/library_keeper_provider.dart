import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/offline/library_keeper.dart';
import 'package:jplayer/src/core/offline/pending_changes.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/pending_changes_provider.dart';
import 'package:jplayer/src/data/storages/kept_library_file.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

/// Likes just moved to replaced files, for a short message.
final likesMovedProvider = StateProvider<int>((ref) => 0);

/// Playlists with songs whose files were replaced, by playlist ID.
final playlistRepairsProvider = StateProvider<Map<String, PlaylistRepair>>(
  (ref) => const {},
);

/// Runs a [LibraryKeeper] for the signed-in account: shortly after the start,
/// every hour, and after likes change.
class LibraryKeeperService {
  LibraryKeeperService(
    this._ref,
    this._keeper, {
    Duration startDelay = const Duration(seconds: 20),
    this.afterLike = const Duration(seconds: 30),
  }) {
    if (_keeper == null) return;
    _ref
      ..listen<bool>(isOfflineProvider, (_, offline) {
        if (!offline) _schedule(startDelay);
      })
      ..listen<int>(favouritesChangedProvider, (_, _) {
        // Recorded soon: the file may be replaced before the next round.
        _likesChanged = true;
        _schedule(afterLike);
      })
      ..listen<bool>(settingProvider(AppSetting.keepLikes), (_, on) {
        if (on) _schedule(startDelay);
      });
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_due) _schedule(startDelay);
      },
    );
    _hourly = Timer.periodic(interval, (_) => unawaited(run()));
    _schedule(startDelay);
  }

  static const interval = Duration(hours: 1);
  static const playlistInterval = Duration(hours: 24);

  final Ref _ref;
  final LibraryKeeper? _keeper;
  final Duration afterLike;
  AppLifecycleListener? _lifecycle;
  Timer? _hourly;
  Timer? _soon;
  DateTime? _lastRun;
  var _likesChanged = false;
  var _disposed = false;

  /// One thing at a time: both the page and the hourly round write the file.
  Future<void> _turn = Future<void>.value();

  bool get _due {
    final last = _lastRun;
    return last == null || DateTime.now().difference(last) >= interval;
  }

  bool get _enabled =>
      !_disposed &&
      _keeper != null &&
      !_ref.read(isOfflineProvider) &&
      !_ref.read(manualOfflineProvider) &&
      _ref.read(settingProvider(AppSetting.keepLikes));

  List<PendingChange> get _waiting => _ref.read(pendingChangesProvider);

  void _schedule(Duration delay) {
    if (_disposed) return;
    _soon?.cancel();
    _soon = Timer(delay, () {
      if (_likesChanged || _due) unawaited(run());
    });
  }

  Future<T?> _inTurn<T>(Future<T?> Function(LibraryKeeper keeper) work) {
    final result = _turn.then((_) async {
      if (!_enabled) return null;
      try {
        return await work(_keeper!);
      } on Object catch (error) {
        debugPrint('[Keeper] stopped: $error');
        return null;
      }
    });
    _turn = result.then((_) {});
    return result;
  }

  Future<void> run() async {
    if (!_enabled) return;
    // What waits here is not on the server yet; the next round sees it.
    if (_waiting.any((change) => change.kind == PendingKind.like)) return;
    final due = _due;
    _likesChanged = false;
    final moved = await _inTurn((keeper) => keeper.checkLikes());
    if (moved == null || _disposed) return;
    if (moved.isNotEmpty) {
      _ref.invalidate(favouriteSongsProvider);
      _ref.read(downloadSyncProvider).syncLikedSongs();
      _ref.read(likesMovedProvider.notifier).state = moved.length;
    }
    if (!due) return;
    _lastRun = DateTime.now();
    await _checkPlaylists();
  }

  /// Records every playlist of the user's own once a day, on Wi-Fi.
  Future<void> _checkPlaylists() async {
    await _ref.read(networkTypeProvider.notifier).ready;
    if (_disposed || _ref.read(networkTypeProvider) != NetworkType.wifi) {
      return;
    }
    final client = _ref.read(mediaServerClientProvider);
    final own = await _inTurn(
      (_) async => [
        for (final playlist in (await client.getPlaylists(
          const LibraryQuery(limit: 500),
        )).items)
          if (!playlist.readOnly) playlist.id,
      ],
    );
    for (final id in own ?? const <String>[]) {
      final checked = await _inTurn((keeper) => keeper.playlistCheckedAt(id));
      if (_disposed) return;
      if (checked != null &&
          DateTime.now().difference(checked) < playlistInterval) {
        continue;
      }
      await _inTurn((keeper) async {
        final songs = (await client.getPlaylistSongs(id)).items;
        await _check(keeper, id, songs);
        return null;
      });
    }
  }

  Future<void> _check(
    LibraryKeeper keeper,
    String playlistId,
    List<LibraryItem> songs,
  ) async {
    if (_ref
        .read(pendingChangesProvider.notifier)
        .hasPlaylistEdits(
          playlistId,
        )) {
      return;
    }
    final repair = await keeper.checkPlaylist(playlistId, songs);
    if (!_disposed) _show(playlistId, repair);
  }

  void _show(String playlistId, PlaylistRepair? repair) {
    final repairs = _ref.read(playlistRepairsProvider.notifier);
    if (repair == null && !repairs.state.containsKey(playlistId)) return;
    repairs.state = {
      for (final entry in repairs.state.entries)
        if (entry.key != playlistId) entry.key: entry.value,
      playlistId: ?repair,
    };
  }

  /// Records the songs a playlist page got from the server.
  Future<void> notePlaylist(String playlistId, List<LibraryItem> songs) =>
      _inTurn((keeper) async {
        await _check(keeper, playlistId, songs);
        return null;
      });

  /// False when the server could not do it; the playlist is then unchanged.
  Future<bool> repair(PlaylistRepair repair) async {
    final done = await _inTurn((keeper) async {
      await keeper.repairPlaylist(repair);
      return true;
    });
    if (done == null || _disposed) return false;
    _show(repair.playlistId, null);
    _ref.read(downloadSyncProvider).syncPlaylist(repair.playlistId);
    return true;
  }

  Future<void> dismiss(PlaylistRepair repair) async {
    _show(repair.playlistId, null);
    await _inTurn((keeper) async {
      await keeper.dismiss(repair);
      return null;
    });
  }

  void dispose() {
    _disposed = true;
    _lifecycle?.dispose();
    _hourly?.cancel();
    _soon?.cancel();
  }
}

final libraryKeeperProvider = Provider<LibraryKeeperService>((ref) {
  final serverId = ref.watch(currentServerIdProvider);
  final userId = ref.watch(currentUserProvider.select((user) => user?.userId));
  final service = LibraryKeeperService(
    ref,
    serverId == null || serverId.isEmpty || userId == null
        ? null
        : LibraryKeeper(
            client: ref.watch(mediaServerClientProvider),
            store: KeptLibraryFile(serverId: serverId, userId: userId),
          ),
  );
  ref.onDispose(service.dispose);
  return service;
});
