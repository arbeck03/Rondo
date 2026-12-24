import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

const infinitePlayLookahead = 2;
const infinitePlayTopUp = 20;
const infinitePlayTailSeeds = 3;
const infinitePlayQueueSeeds = 2;
const infinitePlaySeedLimit = 30;

class InfinitePlayNotifier extends StateNotifier<Set<String>> {
  InfinitePlayNotifier(this._ref, {Random? random})
    : _random = random ?? Random(),
      super(const {}) {
    _ref.listen<PlaybackState>(playbackProvider, _onPlayback);
  }

  final Ref _ref;
  final Random _random;

  int? _lastIndex;
  var _lastLength = 0;
  var _lastPlaying = false;
  String? _queueKey;
  int? _exhaustedAt;
  var _extending = false;

  void _onPlayback(PlaybackState? previous, PlaybackState next) {
    final index = next.currentMediaIndex;
    final length = next.songs.length;
    final playing = next.status.isPlaying;
    if (index == _lastIndex &&
        length == _lastLength &&
        playing == _lastPlaying) {
      return;
    }
    _lastIndex = index;
    _lastLength = length;
    _lastPlaying = playing;

    final key = '${next.album?.id}/${next.sourceId}';
    // While songs are being added they are known here before they are queued.
    final fedGone =
        !_extending &&
        state.isNotEmpty &&
        !next.songs.any((song) => state.contains(song.id));
    if (key != _queueKey || fedGone || length == 0) {
      _queueKey = key;
      _exhaustedAt = null;
      if (state.isNotEmpty) state = const {};
    }

    if (!playing || index == null || length == 0) return;
    if (length - 1 - index > infinitePlayLookahead) return;
    unawaited(_extend(next));
  }

  Future<void> _extend(PlaybackState playback) async {
    if (_extending || _exhaustedAt == playback.songs.length) return;
    // Drift sees to its own queue.
    if (EphemeralPlaylistId.isDrift(playback.sourceId)) return;
    if (!_ref.read(settingProvider(AppSetting.infinitePlayback))) return;
    final offline =
        _ref.read(isOfflineProvider) || _ref.read(manualOfflineProvider);
    if (_ref.read(playingElsewhereProvider)) return;
    final notifier = _ref.read(playbackProvider.notifier);
    final repeat = _ref
        .read(appSettingsProvider.notifier)
        .valueOf(AppSetting.repeatMode);
    if (repeat != 'off') return;
    final current = playback.songs.elementAtOrNull(
      playback.currentMediaIndex ?? -1,
    );
    if (current == null || current.isRadioStream) return;

    _extending = true;
    try {
      await notifier.queueFilled;
      if (!mounted) return;
      playback = _ref.read(playbackProvider);
      final index = playback.currentMediaIndex;
      if (index == null ||
          playback.songs.isEmpty ||
          playback.songs.length - 1 - index > infinitePlayLookahead) {
        return;
      }
      final anchor = playback.songs.last.id;
      final length = playback.songs.length;
      var fresh = await _recommended(playback, offline: offline);
      var source = 'your taste';
      if (fresh == null || fresh.isEmpty) {
        if (offline) {
          _exhaustedAt = length;
          return;
        }
        source = 'server mixes';
        fresh = await _serverMixes(playback);
      }
      if (fresh == null || !mounted) return;
      final now = _ref.read(playbackProvider);
      if (now.songs.isEmpty || now.songs.last.id != anchor) return;
      final queued = {for (final song in now.songs) song.id};
      fresh = [
        for (final song in fresh)
          if (!queued.contains(song.id)) song,
      ];
      if (fresh.isEmpty) {
        _exhaustedAt = length;
        debugPrint('[InfinitePlay] nothing new to add');
        return;
      }
      state = {...state, for (final song in fresh) song.id};
      debugPrint(
        '[InfinitePlay] adding ${fresh.length} songs from $source',
      );
      await notifier.addAllToQueue(fresh);
    } finally {
      _extending = false;
    }
  }

  /// Songs chosen by the taste profile to follow the queue's last songs;
  /// null when recommendations are off or not ready. Offline, only
  /// downloaded songs are candidates.
  Future<List<LibraryItem>?> _recommended(
    PlaybackState playback, {
    required bool offline,
  }) async {
    if (!_ref.read(recommendationsEnabledProvider)) return null;
    final Recommender? recommender;
    try {
      recommender = await _ref
          .read(recommenderProvider.future)
          .timeout(const Duration(seconds: 45));
    } on Object catch (error) {
      debugPrint('[InfinitePlay] recommender unavailable: $error');
      return null;
    }
    if (recommender == null || !mounted) return null;
    final feedback = _ref.read(sessionFeedbackProvider);
    final seeds = infinitePlaySeeds(
      playback.songs,
      skipped: feedback.skippedIds,
    );
    if (seeds.isEmpty) return null;

    var pool = recommender.library.songs.toList();
    var serverSimilar = const <String>{};
    if (offline) {
      final downloaded = await _ref
          .read(downloadDatabaseProvider)
          .getCompletedSongs();
      pool = [for (final song in downloaded) song.item];
    } else {
      // The server knows its own songs only, not Octo's.
      final client = _ref.read(mediaServerClientProvider);
      final similar = await Future.wait([
        for (final seed in seeds.where((s) => !s.octoExternal).take(2))
          _mixFor(client, seed),
      ]);
      serverSimilar = {
        for (final mix in similar)
          for (final song in mix) song.id,
      };
    }
    return recommender.continueFrom(
      seeds: seeds,
      pool: pool,
      exclude: {for (final song in playback.songs) song.id, ...state},
      excludeKeys: {
        for (final song in playback.songs) ?recommender.keyOf(song),
      },
      serverSimilar: serverSimilar,
      steer: recommender.steerFrom(feedback),
    );
  }

  /// The previous behaviour: the server's similar songs for a few seeds.
  Future<List<LibraryItem>?> _serverMixes(PlaybackState playback) async {
    // Mixes are seeded with the server's IDs, which Octo songs do not have.
    final seeds = pickInfinitePlaySeeds(
      [
        for (final song in playback.songs)
          if (!song.octoExternal) song,
      ],
      set: playback.album?.octoExternal ?? false ? null : playback.album,
      random: _random,
    );
    if (seeds.isEmpty) return null;
    final client = _ref.read(mediaServerClientProvider);
    final mixes = await Future.wait([
      for (final seed in seeds) _mixFor(client, seed),
    ]);
    if (!mounted) return null;
    final now = _ref.read(playbackProvider);
    return mergeInfinitePlayMixes(
      [
        for (final mix in mixes) [...mix]..shuffle(_random),
      ],
      exclude: {for (final song in now.songs) song.id, ...state},
      limit: infinitePlayTopUp,
    );
  }

  Future<List<LibraryItem>> _mixFor(
    MediaServerClient client,
    LibraryItem seed,
  ) async {
    try {
      return await client.getInstantMix(seed.id, limit: infinitePlaySeedLimit);
    } on Object catch (error) {
      debugPrint('[InfinitePlay] mix for ${seed.name} failed: $error');
      return const [];
    }
  }
}

final infinitePlayProvider =
    StateNotifierProvider<InfinitePlayNotifier, Set<String>>(
      InfinitePlayNotifier.new,
    );

/// The songs Infinite Play continues from: the last [count] songs of the
/// queue, newest first, leaving out those skipped in this session (a skip
/// should not steer towards the song skipped).
List<LibraryItem> infinitePlaySeeds(
  List<LibraryItem> songs, {
  Set<String> skipped = const {},
  int count = 5,
}) => [
  for (final song in songs.reversed)
    if (song.kind == ItemKind.song &&
        !song.isRadioStream &&
        !skipped.contains(song.id))
      song,
].take(count).toList();

List<LibraryItem> pickInfinitePlaySeeds(
  List<LibraryItem> songs, {
  LibraryItem? set,
  Random? random,
  int tail = infinitePlayTailSeeds,
  int spread = infinitePlayQueueSeeds,
}) {
  final seeds = <LibraryItem>[];
  final seen = <String>{};
  if (set != null && _seedableSet(set)) {
    seeds.add(set);
    seen.add(set.id);
  }
  final candidates = [
    for (final song in songs)
      if (song.kind == ItemKind.song && !song.isRadioStream) song,
  ];
  var picked = 0;
  for (final song in candidates.reversed) {
    if (picked == tail) break;
    if (!seen.add(song.id)) continue;
    seeds.add(song);
    picked++;
  }
  final rest = [
    for (final song in candidates)
      if (!seen.contains(song.id)) song,
  ]..shuffle(random);
  for (final song in rest.take(spread)) {
    if (seen.add(song.id)) seeds.add(song);
  }
  return seeds;
}

bool _seedableSet(LibraryItem set) =>
    const {
      ItemKind.album,
      ItemKind.artist,
      ItemKind.playlist,
    }.contains(set.kind) &&
    !EphemeralPlaylistId.isEphemeral(set.id);

int? infinitePlayStart(List<LibraryItem> songs, Set<String> added) {
  if (added.isEmpty) return null;
  var start = -1;
  var end = -1;
  for (var i = 0; i < songs.length; i++) {
    final own = added.contains(songs[i].id);
    if (start < 0) {
      if (own) start = i;
    } else if (end < 0) {
      if (!own) end = i;
    } else if (own) {
      return null;
    }
  }
  return start < 0 ? null : start;
}

List<LibraryItem> mergeInfinitePlayMixes(
  List<List<LibraryItem>> mixes, {
  required Set<String> exclude,
  required int limit,
}) {
  final result = <LibraryItem>[];
  final seen = {...exclude};
  var longest = 0;
  for (final mix in mixes) {
    if (mix.length > longest) longest = mix.length;
  }
  for (var i = 0; i < longest; i++) {
    for (final mix in mixes) {
      if (i >= mix.length) continue;
      final song = mix[i];
      if (song.kind != ItemKind.song || song.isRadioStream) continue;
      if (!seen.add(song.id)) continue;
      result.add(song);
      if (result.length == limit) return result;
    }
  }
  return result;
}
