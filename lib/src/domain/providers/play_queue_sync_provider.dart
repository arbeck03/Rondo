import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/platform/device_name.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/cloud/cloud_host_adapter.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Music played last on another device, to go on with here.
@immutable
class ContinueOffer {
  const ContinueOffer({
    required this.device,
    required this.songs,
    required this.index,
    required this.position,
    required this.changed,
  });

  final String device;
  final List<LibraryItem> songs;
  final int index;
  final Duration position;
  final DateTime changed;

  LibraryItem get song => songs[index];
}

final continueOfferProvider = StateProvider<ContinueOffer?>((ref) => null);

/// Saves what plays here on the server, and offers here what was played last
/// on another device.
class PlayQueueSync {
  PlayQueueSync(
    this._ref,
    this._client, {
    required String? account,
    Future<String?> Function() deviceName = DeviceName.read,
    this.songSettle = const Duration(seconds: 5),
  }) : _keyPrefix = '$keyPrefix.$account',
       _systemName = deviceName {
    if (_client == null || account == null) return;
    _ref
      ..listen<PlaybackState>(playbackProvider, _onPlayback)
      ..listen<bool>(isOfflineProvider, (_, offline) {
        if (!offline) unawaited(check());
      })
      ..listen<bool>(settingProvider(AppSetting.queueSync), (_, on) {
        if (on) {
          unawaited(check());
        } else {
          _offer(null);
        }
      });
    _lifecycle = AppLifecycleListener(
      onPause: () {
        if (_ref.read(playbackProvider).status.isPlaying) unawaited(save());
      },
      onResume: () => unawaited(check()),
    );
    _regular = Timer.periodic(whilePlaying, (_) {
      if (_ref.read(playbackProvider).status.isPlaying) unawaited(save());
    });
    // Providers may not change others while they are being built.
    _start = Timer(Duration.zero, () => unawaited(check()));
  }

  static const keyPrefix = 'play_queue';
  static const whilePlaying = Duration(minutes: 1);

  /// An older queue is no longer worth offering.
  static const maxAge = Duration(days: 14);
  static const _requestPatience = Duration(seconds: 15);
  static const _tapPatience = Duration(seconds: 3);

  final Ref _ref;
  final SubsonicClient? _client;
  final Duration songSettle;
  final String _keyPrefix;
  final Future<String?> Function() _systemName;
  late final Future<String> _name = _readName();

  AppLifecycleListener? _lifecycle;
  Timer? _regular;
  Timer? _settle;
  Timer? _start;
  var _disposed = false;

  /// Something was played since the start: a queue only restored from the
  /// last time must not hide what another device played after it.
  var _played = false;

  String get _ownKey => '$_keyPrefix.own';

  String get _dismissedKey => '$_keyPrefix.dismissed';

  bool get _enabled =>
      !_disposed &&
      _client != null &&
      !_ref.read(isOfflineProvider) &&
      !_ref.read(manualOfflineProvider) &&
      _ref.read(settingProvider(AppSetting.queueSync));

  Future<String> _readName() async {
    final chosen = _ref.read(deviceNameProvider);
    final name = chosen == continuityDeviceName()
        ? await _systemName() ?? chosen
        : chosen;
    return name.length > 40 ? name.substring(0, 40) : name;
  }

  static final _rondoName = RegExp(r'^Rondo \((.+)\)$');

  /// "Rondo (Pixel 8)" is "Pixel 8"; another app is called by its name.
  static String _deviceIn(String changedBy) =>
      _rondoName.firstMatch(changedBy)?.group(1) ??
      (changedBy.isEmpty ? 'another device' : changedBy);

  static LibraryItem? _songOf(PlaybackState state) =>
      state.songs.elementAtOrNull(state.currentMediaIndex ?? 0);

  void _onPlayback(PlaybackState? before, PlaybackState now) {
    if (now.status.isPlaying) {
      _played = true;
      _offer(null);
    }
    if (!_played) return;
    if (before != null && before.status.isPlaying && now.status.isPaused) {
      _settle?.cancel();
      unawaited(save());
    } else if (now.status.isPlaying &&
        (before == null ||
            !before.status.isPlaying ||
            _songOf(before)?.id != _songOf(now)?.id)) {
      // Skipping through songs saves only the one stayed with.
      _settle?.cancel();
      _settle = Timer(songSettle, () => unawaited(save()));
    }
  }

  Future<void> save() async {
    if (!_enabled || !_played) return;
    final state = _ref.read(playbackProvider);
    final current = _songOf(state);
    // Songs from a radio or not on the server mean nothing to it.
    if (current == null || !_onServer(current)) return;
    final songs = state.songs.where(_onServer).toList();
    final index = songs.indexWhere((song) => identical(song, current));
    if (index < 0) return;
    final position = state.position;
    try {
      final device = 'Rondo (${await _name})';
      if (_disposed) return;
      // Before the request: it may arrive although its answer doesn't.
      await _rememberOwn(_mark(device, current.id, position));
      await _client!
          .savePlayQueue(
            songIds: [for (final song in songs) song.id],
            index: index,
            position: position,
            device: device,
          )
          .timeout(_requestPatience);
    } on Object catch (error) {
      debugPrint('[Queue] saving failed: ${error.runtimeType}');
    }
  }

  static bool _onServer(LibraryItem song) =>
      !song.octoExternal && !song.isRadioStream;

  static String _mark(String by, String? songId, Duration position) =>
      '$by|$songId|${position.inMilliseconds}';

  /// Two devices can have one name, so our own queue is known by what it
  /// held. The last few are kept: a save may get lost on the way.
  Future<void> _rememberOwn(String mark) async {
    final prefs = await SharedPreferences.getInstance();
    final own = prefs.getStringList(_ownKey) ?? const <String>[];
    await prefs.setStringList(_ownKey, [
      mark,
      ...own.where((other) => other != mark).take(4),
    ]);
  }

  /// Looks for music played last on another device.
  Future<void> check() async {
    if (!_enabled || _ref.read(playbackProvider).status.isPlaying) return;
    try {
      final offer = await _fetch(_requestPatience);
      if (!_enabled || _ref.read(playbackProvider).status.isPlaying) return;
      _offer(offer);
    } on Object catch (error) {
      debugPrint('[Queue] reading failed: ${error.runtimeType}');
    }
  }

  Future<ContinueOffer?> _fetch(Duration patience) async {
    final queue = await _client!.getPlayQueue().timeout(patience);
    if (queue == null || _disposed) return null;
    final prefs = await SharedPreferences.getInstance();
    final own = prefs.getStringList(_ownKey) ?? const <String>[];
    if (own.contains(_mark(queue.changedBy, queue.currentId, queue.position))) {
      return null;
    }
    if (DateTime.now().difference(queue.changed) > maxAge) return null;
    final dismissed = prefs.getInt(_dismissedKey);
    if (dismissed != null &&
        queue.changed.millisecondsSinceEpoch <= dismissed) {
      return null;
    }
    final index = queue.songs.indexWhere((song) => song.id == queue.currentId);
    if (index < 0) return null;
    final song = queue.songs[index];
    final left = song.duration - queue.position;
    final ended =
        song.duration > Duration.zero && left < const Duration(seconds: 5);
    if (ended && index == queue.songs.length - 1) return null;
    return ContinueOffer(
      device: _deviceIn(queue.changedBy),
      songs: queue.songs,
      index: ended ? index + 1 : index,
      position: ended ? Duration.zero : queue.position,
      changed: queue.changed,
    );
  }

  void _offer(ContinueOffer? offer) {
    if (_disposed) return;
    final shown = _ref.read(continueOfferProvider.notifier);
    if (shown.state != offer) shown.state = offer;
  }

  Future<void> dismiss(ContinueOffer offer) async {
    _offer(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dismissedKey, offer.changed.millisecondsSinceEpoch);
  }

  /// Plays [offer] from where the other device is by now.
  Future<void> accept(ContinueOffer offer) async {
    var latest = offer;
    try {
      latest = await _fetch(_tapPatience) ?? offer;
    } on Object catch (error) {
      debugPrint('[Queue] playing what was offered: ${error.runtimeType}');
    }
    if (_disposed) return;
    final albumIds = {for (final song in latest.songs) song.albumId};
    final album = albumIds.length == 1 ? albumIds.single : null;
    final set = album != null
        ? LibraryItem(
            id: album,
            name: latest.song.albumName ?? '',
            kind: ItemKind.album,
            albumArtist: latest.song.albumArtist,
            albumArtists: latest.song.albumArtists,
            images: latest.song.images,
          )
        : LibraryItem(
            id: EphemeralPlaylistId.instantMix('continue', latest.changed),
            name: 'From ${latest.device}',
            kind: ItemKind.playlist,
            readOnly: true,
          );
    await _ref
        .read(playbackProvider.notifier)
        .play(
          latest.song,
          latest.songs,
          set,
          sourceId: set.id,
          initialPosition: latest.position,
          reshuffle: false,
        );
  }

  void dispose() {
    _disposed = true;
    _lifecycle?.dispose();
    _regular?.cancel();
    _settle?.cancel();
    _start?.cancel();
  }
}

final playQueueSyncProvider = Provider<PlayQueueSync>((ref) {
  final serverId = ref.watch(currentServerIdProvider);
  final userId = ref.watch(currentUserProvider.select((user) => user?.userId));
  final client = ref.watch(mediaServerClientProvider);
  final sync = PlayQueueSync(
    ref,
    client is SubsonicClient ? client : null,
    account: serverId == null || serverId.isEmpty || userId == null
        ? null
        : '$serverId.$userId',
  );
  ref.onDispose(sync.dispose);
  return sync;
});
