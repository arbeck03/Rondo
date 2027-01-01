import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/sound_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// What the queue calls Drift.
const driftSet = LibraryItem(
  id: EphemeralPlaylistId.drift,
  name: 'Drift',
  kind: ItemKind.playlist,
);

enum DriftResult {
  started,

  /// No song fits: nothing is forgotten, nothing is downloaded…
  nothing,

  /// The library or the history isn't there yet.
  unavailable,
}

@immutable
class DriftState {
  const DriftState({
    this.start = DriftStart.everything,
    this.from,
    this.tune = const DriftTune(),
    this.why = const {},
    this.busy = false,
  });

  final DriftStart start;

  /// The song or artist it started from.
  final LibraryItem? from;
  final DriftTune tune;

  /// The songs Drift chose, by id, each with its reasons.
  final Map<String, List<DriftReason>> why;

  /// Choosing the first songs.
  final bool busy;

  bool chose(String songId) => why.containsKey(songId);

  DriftState copyWith({
    DriftStart? start,
    ValueGetter<LibraryItem?>? from,
    DriftTune? tune,
    Map<String, List<DriftReason>>? why,
    bool? busy,
  }) => DriftState(
    start: start ?? this.start,
    from: from == null ? this.from : from(),
    tune: tune ?? this.tune,
    why: why ?? this.why,
    busy: busy ?? this.busy,
  );
}

/// Drift, the mix that never ends: chooses the first songs, stays five ahead
/// of what plays, and chooses again after a skip, a heart or a change in
/// Tune. Songs queued by hand play first and are never removed.
class DriftNotifier extends StateNotifier<DriftState> {
  DriftNotifier(this._ref, {Random? random})
    : _random = random,
      super(const DriftState()) {
    _loaded = _load();
    _ref.listen<PlaybackState>(playbackProvider, _onPlayback);
  }

  static const ahead = 3;

  /// How many go along when another device plays, where Drift can't add any.
  static const _aheadElsewhere = 25;
  static const _calm = 0.15;
  static const _loud = 0.85;
  static const _remembered = 200;

  final Ref _ref;
  final Random? _random;
  late final Future<void> _loaded;

  DriftEngine? _engine;

  /// The songs before those still in the queue, newest first.
  List<LibraryItem> _lead = const [];
  final List<LibraryItem> _moreLike = [];
  Set<String> _lessArtists = {};
  Set<String> _never = {};
  String? _day;

  int? _lastIndex;
  var _lastCount = 0;
  String? _lastSource;
  String? _lastSong;
  var _lastLoved = false;
  var _lastPlaying = false;

  Future<void>? _filling;
  var _fillAgain = false;
  var _chooseAgain = false;
  var _starting = false;

  // -------------------------------------------------------------------------
  // What is remembered.

  String get _key =>
      'drift.${_ref.read(currentServerIdProvider)}.'
      '${_ref.read(currentUserProvider)?.userId}';

  /// The day it is for Tune: a new one starts at five in the morning.
  String get _today {
    final at = _ref.read(clockProvider)().subtract(const Duration(hours: 5));
    return '${at.year}-${at.month}-${at.day}';
  }

  Future<void> _load() async {
    if (_ref.read(currentUserProvider) == null) return;
    try {
      final prefs = await _ref.read(sharedPreferencesProvider.future);
      if (!mounted) return;
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final start = DriftStart.values.asNameMap()[json['start']];
      final from = json['from'];
      _never = {...(json['never'] as List? ?? const []).cast<String>()};
      _lessArtists = {...(json['less'] as List? ?? const []).cast<String>()};
      _day = json['day'] as String?;
      state = state.copyWith(
        start: start,
        from: () => from is Map
            ? LibraryItem.fromJson(from.cast<String, dynamic>())
            : null,
        tune: DriftTune.fromJson(
          (json['tune'] as Map? ?? const {}).cast<String, dynamic>(),
        ),
        why: {
          for (final MapEntry(:key, :value)
              in (json['why'] as Map? ?? const {}).entries)
            key as String: [
              for (final reason in value as List) ?DriftReason.fromJson(reason),
            ],
        },
      );
      _expire();
    } on Object catch (error) {
      debugPrint('[Drift] state unreadable: ${error.runtimeType}');
    }
  }

  Future<void> _save() async {
    if (_ref.read(currentUserProvider) == null) return;
    final key = _key;
    final json = jsonEncode({
      'start': state.start.name,
      'from': ?state.from?.toJson(),
      'tune': state.tune.toJson(),
      'day': _day,
      'less': [..._lessArtists],
      'never': [..._never],
      'why': {
        for (final MapEntry(:key, :value) in state.why.entries)
          key: [for (final reason in value) reason.toJson()],
      },
    });
    try {
      await (await _ref.read(
        sharedPreferencesProvider.future,
      )).setString(key, json);
    } on Object catch (error) {
      debugPrint('[Drift] state not saved: ${error.runtimeType}');
    }
  }

  /// Tune goes back to usual, and artists to normal, the next morning.
  void _expire() {
    final day = _day;
    if (day == null || day == _today) return;
    _day = null;
    _lessArtists = {};
    state = state.copyWith(
      tune: const DriftTune(),
      start: state.start.needsSound ? DriftStart.everything : null,
    );
  }

  /// Looks whether a new day began; called before Tune is shown.
  void refresh() => _expire();

  // -------------------------------------------------------------------------
  // The parts it works with.

  Future<DriftEngine?> _engineNow() async {
    final Recommender? recommender;
    final sound = _ref.read(soundProvider.notifier);
    try {
      await sound.ready;
      recommender = await _ref
          .read(recommenderProvider.future)
          .timeout(const Duration(seconds: 45));
    } on Object catch (error) {
      debugPrint('[Drift] recommender unavailable: ${error.runtimeType}');
      return null;
    }
    if (recommender == null || !mounted) return null;
    unawaited(sound.checkIfDue());
    final data = _ref.read(soundProvider);
    final known = _engine;
    if (known != null &&
        identical(known.recommender, recommender) &&
        identical(known.sound, data)) {
      return known;
    }
    return _engine = DriftEngine(
      recommender: recommender,
      sound: data,
      random: _random,
      clock: _ref.read(clockProvider),
    );
  }

  /// What may play now: offline, or when asked, only what is on this phone.
  Future<List<LibraryItem>> _pool(DriftEngine engine) async {
    final library = engine.recommender.library;
    final Iterable<LibraryItem> songs;
    if (state.tune.savedOnly ||
        _ref.read(isOfflineProvider) ||
        _ref.read(manualOfflineProvider)) {
      final saved = await _ref
          .read(downloadDatabaseProvider)
          .getCompletedSongs();
      songs = [
        for (final song in saved) library.byId[song.item.id] ?? song.item,
      ];
    } else {
      songs = library.songs;
    }
    final start = state.start;
    return [
      for (final song in songs)
        if (engine.belongs(song, start)) song,
    ];
  }

  DriftWishes get _wishes => DriftWishes(
    moreLike: _moreLike,
    lessArtists: _lessArtists,
    never: _never,
  );

  bool _isDrift(PlaybackState playback) =>
      EphemeralPlaylistId.isDrift(playback.sourceId);

  /// The songs up to the one at [index] that weren't skipped, newest first,
  /// then those before them.
  List<LibraryItem> _heard(List<LibraryItem> songs, int index) {
    final skipped = _ref.read(sessionFeedbackProvider).skippedIds;
    final seen = <String>{};
    return [
      for (final song in [
        ...songs.take(index + 1).toList().reversed,
        ..._lead,
      ])
        if (song.kind == ItemKind.song &&
            !song.isRadioStream &&
            !skipped.contains(song.id) &&
            seen.add(song.id))
          song,
    ].take(8).toList();
  }

  // -------------------------------------------------------------------------
  // Starting.

  /// The ring: starts Drift, or pauses and resumes it.
  Future<DriftResult> press() async {
    final playback = _ref.read(playbackProvider);
    if (_isDrift(playback) &&
        playback.songs.isNotEmpty &&
        !_ref.read(playingElsewhereProvider)) {
      await _ref.read(playbackProvider.notifier).playPause();
      return DriftResult.started;
    }
    await _loaded;
    _expire();
    return start(state.start, from: state.from);
  }

  Future<DriftResult> start(DriftStart start, {LibraryItem? from}) async {
    if (_starting) return DriftResult.started;
    _starting = true;
    state = state.copyWith(busy: true);
    var before = state;
    try {
      await _loaded;
      _expire();
      // What is being added for the start before this one comes first.
      await _filling;
      if (!mounted) return DriftResult.unavailable;
      before = state;
      final result = await _start(start, from);
      if (mounted && result != DriftResult.started) {
        state = state.copyWith(
          start: before.start,
          from: () => before.from,
          tune: before.tune,
        );
      }
      return result;
    } finally {
      _starting = false;
      if (mounted) state = state.copyWith(busy: false);
      if (_chooseAgain && mounted) unawaited(_fill());
    }
  }

  Future<DriftResult> _start(DriftStart start, LibraryItem? from) async {
    // The ring takes the new name at once.
    final loud = switch (start) {
      DriftStart.calm => _calm,
      DriftStart.loud => _loud,
      _ => state.start.needsSound ? 0.5 : null,
    };
    state = state.copyWith(
      start: start,
      from: () => from,
      tune: state.tune.copyWith(loud: loud),
    );
    if (loud != null) _day = _today;
    final engine = await _engineNow();
    if (engine == null || !mounted) return DriftResult.unavailable;
    _moreLike.clear();
    if (start == DriftStart.song && from != null) {
      // Asked for by name: it may play in Drift again.
      _never.remove(engine.recommender.keyOf(from));
    }

    final notifier = _ref.read(playbackProvider.notifier);
    await notifier.queueFilled;
    final pool = await _pool(engine);
    if (!mounted) return DriftResult.unavailable;
    final playback = _ref.read(playbackProvider);
    final elsewhere = _ref.read(playingElsewhereProvider);
    final index = playback.currentMediaIndex ?? -1;
    final current = elsewhere ? null : _songAt(playback.songs, index);
    final playing =
        current != null && !current.isRadioStream && playback.status.isPlaying;
    final waiting = elsewhere ? <LibraryItem>[] : _byHand(playback);

    final List<LibraryItem> seeds;
    final LibraryItem first;
    var goOn = false;
    switch (start) {
      case DriftStart.song when from != null:
        first = from;
        seeds = [from];
        goOn = playing && current.id == from.id;
      case DriftStart.artist when from != null:
        final key = _artistKeyOf(engine, from);
        final songs = key == null
            ? const <LibraryItem>[]
            : engine.songsByArtist(key, pool: pool);
        seeds = engine.bestOf(songs, tune: state.tune, wishes: _wishes);
        if (seeds.isEmpty) return DriftResult.nothing;
        first = seeds.first;
      case DriftStart.forgotten || DriftStart.neverPlayed:
        seeds = engine.bestOf(pool, tune: state.tune, wishes: _wishes);
        if (seeds.isEmpty) return DriftResult.nothing;
        first = seeds.first;
      case _ when playing:
        first = current;
        final heard = _heard(playback.songs, index);
        seeds = heard.isEmpty ? [current] : heard;
        goOn = true;
      case _:
        seeds = engine.usualStart(pool, tune: state.tune, wishes: _wishes);
        if (seeds.isEmpty) return DriftResult.nothing;
        first = seeds.first;
    }

    final byHand = {for (final song in waiting) song.id};
    final picks = await engine.next(
      seeds: seeds,
      before: goOn ? seeds : [first],
      pool: pool,
      count: elsewhere ? _aheadElsewhere : ahead,
      exclude: {
        first.id,
        ...byHand,
        ..._ref.read(sessionFeedbackProvider).skippedIds,
      },
      excludeKeys: {
        ?engine.recommender.keyOf(first),
        if (goOn)
          for (final song in playback.songs.take(index + 1))
            ?engine.recommender.keyOf(song),
        for (final song in waiting) ?engine.recommender.keyOf(song),
      },
      steer: engine.recommender.steerFrom(_ref.read(sessionFeedbackProvider)),
      tune: state.tune,
      wishes: _wishes,
    );
    if (!mounted) return DriftResult.unavailable;

    final songs = [
      for (final song in waiting)
        if (song.id != first.id) song,
      for (final pick in picks) pick.song,
    ];
    final why = {for (final pick in picks) pick.song.id: pick.why};
    if (goOn && _current()?.id == first.id) {
      _lead = _heard(playback.songs, index).skip(1).toList();
      state = state.copyWith(why: why);
      await notifier.replaceUpcoming(songs, driftSet, sourceId: driftSet.id);
    } else {
      _lead = const [];
      state = state.copyWith(
        why: {
          first.id: start == DriftStart.song
              ? const [DriftReason(DriftReasonKind.startSong)]
              : engine.reasonsFor(first, seeds: const [], tune: state.tune),
          ...why,
        },
      );
      if (_ref.read(playbackProvider).shuffleEnabled) {
        notifier.adoptShuffle(enabled: false);
      }
      await notifier.play(
        first,
        [first, ...songs],
        driftSet,
        sourceId: driftSet.id,
      );
    }
    await _save();
    return DriftResult.started;
  }

  LibraryItem? _current() {
    final playback = _ref.read(playbackProvider);
    return _songAt(playback.songs, playback.currentMediaIndex);
  }

  String? _artistKeyOf(DriftEngine engine, LibraryItem artist) =>
      engine.recommender.mainArtistOf(
        LibraryItem(
          id: 'artist:${artist.id}',
          name: '',
          kind: ItemKind.song,
          artists: [ArtistRef(id: artist.id, name: artist.name)],
        ),
      );

  /// The songs still to come that the user queued.
  List<LibraryItem> _byHand(PlaybackState playback) {
    final index = playback.currentMediaIndex;
    if (index == null) return [];
    final notifier = _ref.read(playbackProvider.notifier);
    final drift = _isDrift(playback);
    final added = _ref.read(infinitePlayProvider);
    return [
      for (final song in playback.songs.skip(index + 1))
        if (drift
            ? !state.chose(song.id)
            : !notifier.isOfSet(song.id) && !added.contains(song.id))
          song,
    ];
  }

  // -------------------------------------------------------------------------
  // What the user asks for on the way.

  Future<void> setTune(DriftTune tune) async {
    await _loaded;
    if (!mounted || tune == state.tune) return;
    _day = _today;
    state = state.copyWith(
      tune: tune,
      // The ring keeps its name only while Tune agrees with it.
      start:
          (state.start == DriftStart.calm && tune.loud >= 0.38) ||
              (state.start == DriftStart.loud && tune.loud <= 0.62)
          ? DriftStart.everything
          : null,
    );
    unawaited(_save());
    await _fill(chooseAgain: true);
  }

  /// Stays close to [song] for the rest of this session.
  Future<void> moreLike(LibraryItem song) async {
    _moreLike
      ..removeWhere((other) => other.id == song.id)
      ..add(song);
    await _fill(chooseAgain: true);
  }

  Future<void> lessOfArtist(LibraryItem song) async {
    final key = (await _engineNow())?.recommender.mainArtistOf(song);
    if (key == null || !mounted) return;
    _day = _today;
    _lessArtists.add(key);
    unawaited(_save());
    await _fill(chooseAgain: true);
  }

  /// Keeps [song] out of Drift, or lets it back in.
  Future<void> setNever(LibraryItem song, {required bool never}) async {
    final key = (await _engineNow())?.recommender.keyOf(song);
    if (key == null || !mounted) return;
    never ? _never.add(key) : _never.remove(key);
    unawaited(_save());
    if (never &&
        _isDrift(_ref.read(playbackProvider)) &&
        _current()?.id == song.id) {
      await _ref.read(playbackProvider.notifier).next();
    }
    await _fill(chooseAgain: true);
  }

  /// The skip recorder saw a song being skipped.
  Future<void> onSkipped() => _fill(chooseAgain: true);

  // -------------------------------------------------------------------------
  // Staying ahead.

  void _onPlayback(PlaybackState? _, PlaybackState next) {
    final song = _songAt(next.songs, next.currentMediaIndex);
    final loved = song?.userData.isFavorite ?? false;
    final gotHeart = song?.id == _lastSong && loved && !_lastLoved;
    final grew = next.sourceId == _lastSource && next.songs.length > _lastCount;
    final changed =
        next.currentMediaIndex != _lastIndex ||
        next.songs.length != _lastCount ||
        next.sourceId != _lastSource ||
        next.status.isPlaying != _lastPlaying;
    _lastIndex = next.currentMediaIndex;
    _lastCount = next.songs.length;
    _lastSource = next.sourceId;
    _lastSong = song?.id;
    _lastLoved = loved;
    _lastPlaying = next.status.isPlaying;
    if (!_isDrift(next) || _starting) return;
    if (gotHeart && song != null) {
      unawaited(moreLike(song));
    } else if (changed && (next.status.isPlaying || grew)) {
      unawaited(_fill());
    }
  }

  /// Adds songs until five are ahead; with [chooseAgain] the ones not played
  /// yet are chosen anew. One at a time: what is asked meanwhile is done
  /// after.
  Future<void> _fill({bool chooseAgain = false}) {
    _chooseAgain |= chooseAgain;
    if (_starting) return Future.value();
    if (_filling case final running?) {
      _fillAgain = true;
      return running;
    }
    return _filling = () async {
      try {
        do {
          _fillAgain = false;
          final again = _chooseAgain;
          _chooseAgain = false;
          await _fillOnce(chooseAgain: again);
        } while (mounted && !_starting && _fillAgain);
      } on Object catch (error, stack) {
        debugPrint('[Drift] $error\n$stack');
      } finally {
        _filling = null;
      }
    }();
  }

  Future<void> _fillOnce({required bool chooseAgain}) async {
    await _loaded;
    final notifier = _ref.read(playbackProvider.notifier);
    await notifier.queueFilled;
    if (!mounted || _ref.read(playingElsewhereProvider)) return;
    if (!_isDrift(_ref.read(playbackProvider))) return;
    await _handFirst();

    var playback = _ref.read(playbackProvider);
    var index = playback.currentMediaIndex;
    if (index == null || playback.songs.isEmpty) return;
    var coming = playback.songs.skip(index + 1).toList();
    var own = [
      for (final song in coming)
        if (state.chose(song.id)) song,
    ];
    if (!chooseAgain && own.length >= ahead) return;

    _expire();
    final engine = await _engineNow();
    if (engine == null) return;
    final pool = await _pool(engine);
    if (!mounted) return;
    playback = _ref.read(playbackProvider);
    index = playback.currentMediaIndex;
    final playing = _songAt(playback.songs, index);
    if (index == null || playing == null || !_isDrift(playback)) return;
    coming = playback.songs.skip(index + 1).toList();
    own = [
      for (final song in coming)
        if (state.chose(song.id)) song,
    ];
    final wanted = chooseAgain ? ahead : ahead - own.length;
    if (wanted <= 0) return;

    final heard = _heard(playback.songs, index);
    final replaced = chooseAgain ? {for (final s in own) s.id} : <String>{};
    final seeds = [
      if (!chooseAgain) ...coming.reversed,
      ...heard,
    ];
    Future<List<DriftPick>> choose({required bool repeats}) {
      // With few songs to choose from, those heard longest ago come again.
      final out = repeats
          ? [playing, ...coming, ...heard.take(min(5, pool.length ~/ 3))]
          : [...playback.songs, ..._lead];
      return engine.next(
        seeds: seeds.isEmpty ? [playing] : seeds,
        pool: pool,
        count: wanted,
        exclude: {
          for (final song in out) song.id,
          if (!repeats) ...[
            ...state.why.keys,
            ..._ref.read(sessionFeedbackProvider).skippedIds,
          ],
        }..removeAll(replaced),
        excludeKeys: {
          for (final song in out)
            if (!replaced.contains(song.id)) ?engine.recommender.keyOf(song),
        },
        steer: engine.recommender.steerFrom(
          _ref.read(sessionFeedbackProvider),
        ),
        tune: state.tune,
        wishes: _wishes,
      );
    }

    var picks = await choose(repeats: false);
    if (picks.isEmpty && own.length < 2 && mounted) {
      picks = await choose(repeats: true);
    }
    if (!mounted || _starting) return;
    var now = _ref.read(playbackProvider);
    if (!_isDrift(now)) return;
    if (_current()?.id != playing.id) {
      // It moved on while choosing: choose for where it is now, unless the
      // listener went back to an earlier song (where the queue stays put).
      final movedBack =
          now.currentMediaIndex != null && now.currentMediaIndex! < index;
      if (!movedBack) _chooseAgain |= chooseAgain;
      _fillAgain = true;
      return;
    }
    if (picks.isEmpty) return;

    final chosen = {for (final pick in picks) pick.song.id};
    // A song that comes again leaves its old place first.
    for (final id in chosen) {
      final latest = _ref.read(playbackProvider);
      final at = latest.songs.indexWhere((song) => song.id == id);
      if (at >= 0 && at < (latest.currentMediaIndex ?? 0)) {
        await notifier.removeFromQueue(at);
      }
    }
    if (!mounted) return;
    now = _ref.read(playbackProvider);
    final queued = {for (final song in now.songs) song.id};
    final kept = {for (final song in now.songs) song.id, ...chosen};
    final why = {
      ...state.why,
      for (final pick in picks) pick.song.id: pick.why,
    };
    // The oldest ones out of the queue are forgotten.
    final surplus = why.length - _remembered;
    if (surplus > 0) {
      why.keys
          .where((id) => !kept.contains(id))
          .take(surplus)
          .toList()
          .forEach(why.remove);
    }
    state = state.copyWith(why: why);
    // Added before the others go, so there is always a next song.
    await notifier.addAllToQueue([
      for (final pick in picks)
        if (!queued.contains(pick.song.id)) pick.song,
    ]);
    for (final id in replaced.difference(chosen)) {
      if (!mounted) return;
      final latest = _ref.read(playbackProvider);
      final at = latest.songs.indexWhere((song) => song.id == id);
      // Only what is still to come.
      if (at > (latest.currentMediaIndex ?? at)) {
        await notifier.removeFromQueue(at);
      }
    }
    if (mounted && replaced.isNotEmpty) {
      final left = {
        for (final song in _ref.read(playbackProvider).songs) song.id,
      };
      state = state.copyWith(
        why: {
          for (final MapEntry(:key, :value) in state.why.entries)
            if (left.contains(key) || !replaced.contains(key)) key: value,
        },
      );
    }
    await _save();
  }

  /// Puts songs queued by hand before Drift's own.
  Future<void> _handFirst() async {
    final notifier = _ref.read(playbackProvider.notifier);
    for (var moves = 0; moves < 200 && mounted; moves++) {
      final playback = _ref.read(playbackProvider);
      final from = (playback.currentMediaIndex ?? -1) + 1;
      final firstOwn = playback.songs.indexWhere(
        (song) => state.chose(song.id),
        from,
      );
      if (firstOwn < 0) return;
      final late = playback.songs.indexWhere(
        (song) => !state.chose(song.id),
        firstOwn,
      );
      if (late < 0) return;
      await notifier.moveInQueue(late, firstOwn);
    }
  }
}

final driftProvider = StateNotifierProvider<DriftNotifier, DriftState>((ref) {
  ref
    ..watch(currentServerIdProvider)
    ..watch(currentUserProvider.select((user) => user?.userId));
  return DriftNotifier(ref);
});

LibraryItem? _songAt(List<LibraryItem> songs, int? index) =>
    index == null || index < 0 ? null : songs.elementAtOrNull(index);

/// Whether the queue of this phone is Drift's.
final driftOnProvider = Provider<bool>(
  (ref) =>
      !ref.watch(playingElsewhereProvider) &&
      ref.watch(
        playbackProvider.select(
          (state) =>
              EphemeralPlaylistId.isDrift(state.sourceId) &&
              state.songs.isNotEmpty,
        ),
      ),
);

/// Whether the ring is on Home. It chooses with the taste profile, so not
/// while that is switched off.
final driftShownProvider = Provider<bool>(
  (ref) =>
      ref.watch(recommendationsEnabledProvider) &&
      !ref.watch(settingProvider(AppSetting.driftHidden)),
);

/// A song for the cover of each place to start from; a mix that has no songs
/// is left out.
final driftFacesProvider = FutureProvider<Map<DriftStart, LibraryItem>>((
  ref,
) async {
  final recommender = await ref.watch(recommenderProvider.future);
  if (recommender == null) return const {};
  final now = ref.watch(clockProvider)();
  return DriftEngine(
    recommender: recommender,
    sound: ref.watch(soundProvider),
    // The same covers all day.
    random: Random(now.year * 400 + now.month * 31 + now.day),
    clock: ref.watch(clockProvider),
  ).faces();
});
