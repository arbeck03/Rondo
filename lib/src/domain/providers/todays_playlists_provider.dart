import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/core/recommendations/mix_maker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_picks.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/sync_hydrator_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

final generatedPlaylistsChangedProvider = StateProvider<int>((ref) => 0);

/// A day's playlist, with its songs when they were chosen up front.
typedef _Made = ({GeneratedPlaylist playlist, List<LibraryItem>? songs});

/// Up to four songs from different albums for a playlist's cover mosaic.
List<LibraryItem> coverSongsOf(List<LibraryItem> songs) {
  final albums = <String>{};
  return [
    for (final song in songs)
      if (song.images.hasCover && albums.add(song.albumId ?? song.id)) song,
  ].take(4).toList();
}

Future<List<LibraryItem>> loadGeneratedPlaylistSongs(
  Ref ref, {
  required String playlistId,
  required bool isOffline,
}) async {
  final userId = ref.read(currentUserProvider)?.userId;
  if (userId == null) return const [];

  final libraryId = (await ref.read(currentLibraryProvider.future))?.id;
  final dayKey = ref.read(currentDayProvider);
  final database = ref.read(generatedPlaylistDatabaseProvider);

  Future<List<LibraryItem>> read() => database.getSongs(
    playlistId: playlistId,
    userId: userId,
    libraryId: libraryId,
    dayKey: dayKey,
  );
  final stored = await read();
  if (stored.isNotEmpty) {
    if (isOffline || stored.every((song) => song.name.isNotEmpty)) {
      return stored;
    }
    await ref.read(syncHydratorProvider).hydrateGeneratedPlaylists();
    return read();
  }
  if (EphemeralPlaylistId.parse(playlistId)?.kind ==
      EphemeralPlaylistKind.dailyMix) {
    // Made on the phone with its songs; nothing to ask the server for.
    return const [];
  }
  if (isOffline) throw const OfflineException();

  final songs = await ref
      .read(mediaServerClientProvider)
      .getGeneratedPlaylistSongs(
        playlistId: playlistId,
        libraryId: libraryId,
      );

  await database.saveSongs(
    songs,
    playlistId: playlistId,
    userId: userId,
    libraryId: libraryId,
    dayKey: dayKey,
  );
  ref.read(generatedPlaylistsChangedProvider.notifier).state++;
  return songs;
}

class TodaysPlaylistsNotifier
    extends AutoDisposeAsyncNotifier<List<GeneratedPlaylist>> {
  @override
  FutureOr<List<GeneratedPlaylist>> build() async {
    if (ref.watch(settingProvider(AppSetting.generatedPlaylistsDisabled))) {
      return const [];
    }

    final userId = ref.watch(currentUserProvider)?.userId;
    if (userId == null) return const [];

    final libraryId = (await ref.watch(currentLibraryProvider.future))?.id;
    final dayKey = ref.watch(currentDayProvider);
    final isOffline = ref.watch(isOfflineProvider);

    final database = ref.watch(generatedPlaylistDatabaseProvider);
    final stored = await database.getPlaylists(
      userId: userId,
      libraryId: libraryId,
      dayKey: dayKey,
    );
    if (stored.isNotEmpty) return stored;
    if (isOffline) throw const OfflineException();

    final generating = _attempt(libraryId: libraryId);
    await ref.read(cloudTrackProvider)(const {
      'k': 'generated_playlists',
      'now': true,
    });
    final shared = await database.getPlaylists(
      userId: userId,
      libraryId: libraryId,
      dayKey: dayKey,
    );
    if (shared.isNotEmpty) return shared;

    final (:playlists, :error, :stackTrace) = await generating;
    if (playlists == null) {
      Error.throwWithStackTrace(error ?? const OfflineException(), stackTrace!);
    }
    return _store(
      playlists,
      userId: userId,
      libraryId: libraryId,
      dayKey: dayKey,
    );
  }

  Future<void> forgetToday() async {
    final userId = ref.read(currentUserProvider)?.userId;
    if (userId == null) return;

    final libraryId = (await ref.read(currentLibraryProvider.future))?.id;
    await ref
        .read(generatedPlaylistDatabaseProvider)
        .deletePlaylists(
          userId: userId,
          libraryId: libraryId,
          dayKey: ref.read(currentDayProvider),
        );
    await ref.read(cloudTrackProvider)(const {
      'k': 'generated_playlists',
      'reset': true,
    });
  }

  Future<void> regenerate() async {
    final userId = ref.read(currentUserProvider)?.userId;
    if (userId == null) return;

    final libraryId = (await ref.read(currentLibraryProvider.future))?.id;
    final dayKey = ref.read(currentDayProvider);

    state = const AsyncLoading<List<GeneratedPlaylist>>();
    state = await AsyncValue.guard(
      () => _generate(userId: userId, libraryId: libraryId, dayKey: dayKey),
    );
  }

  Future<List<GeneratedPlaylist>> _generate({
    required String userId,
    required String? libraryId,
    required String dayKey,
  }) async {
    if (ref.read(isOfflineProvider)) throw const OfflineException();
    final playlists = await _fetch(libraryId: libraryId);
    return _store(
      playlists,
      userId: userId,
      libraryId: libraryId,
      dayKey: dayKey,
    );
  }

  /// The day's playlists with their songs when made on the phone from the
  /// taste profile, else the server-side genre mixes (songs fetched when
  /// opened).
  Future<List<_Made>> _fetch({required String? libraryId}) async {
    if (ref.read(recommendationsEnabledProvider)) {
      final made = await _fromTaste();
      if (made != null && made.isNotEmpty) return made;
    }
    final genre = await ref
        .read(mediaServerClientProvider)
        .generateTodaysPlaylists(libraryId: libraryId, includeDiscovery: true);
    return [for (final playlist in genre) (playlist: playlist, songs: null)];
  }

  Future<List<_Made>?> _fromTaste() async {
    try {
      final recommender = await ref
          .read(recommenderProvider.future)
          .timeout(const Duration(minutes: 3));
      if (recommender == null || !recommender.hasEnoughHistory) return null;
      final own = MixMaker(recommender).mixes();
      final plans = [
        ...own,
        for (final plan in recommender.dailyMixes())
          // The mix of music never played stands in for it.
          if (plan.slug != 'discover' ||
              !own.any((mix) => mix.slug == MixMaker.waiting))
            plan,
        ?await listenBrainzPicks(ref, recommender),
      ];
      final at = DateTime.now();
      return [
        for (final plan in plans)
          (
            playlist: GeneratedPlaylist(
              item: LibraryItem(
                id: EphemeralPlaylistId.dailyMix(plan.slug, at),
                name: plan.name,
                kind: ItemKind.playlist,
                overview: plan.description,
              ),
              coverSongs: coverSongsOf(plan.songs),
            ),
            songs: plan.songs,
          ),
      ];
    } on Object catch (error) {
      debugPrint('[Recommendations] daily playlists failed: $error');
      return null;
    }
  }

  Future<
    ({
      List<_Made>? playlists,
      Object? error,
      StackTrace? stackTrace,
    })
  >
  _attempt({required String? libraryId}) async {
    try {
      return (
        playlists: await _fetch(libraryId: libraryId),
        error: null,
        stackTrace: null,
      );
    } on Object catch (error, stackTrace) {
      return (playlists: null, error: error, stackTrace: stackTrace);
    }
  }

  Future<List<GeneratedPlaylist>> _store(
    List<_Made> made, {
    required String userId,
    required String? libraryId,
    required String dayKey,
  }) async {
    final database = ref.read(generatedPlaylistDatabaseProvider);
    await database.savePlaylists(
      [for (final entry in made) entry.playlist],
      userId: userId,
      libraryId: libraryId,
      dayKey: dayKey,
    );
    for (final (:playlist, :songs) in made) {
      if (songs == null) continue;
      await database.saveSongs(
        songs,
        playlistId: playlist.item.id,
        userId: userId,
        libraryId: libraryId,
        dayKey: dayKey,
      );
    }
    ref.read(generatedPlaylistsChangedProvider.notifier).state++;

    return database.getPlaylists(
      userId: userId,
      libraryId: libraryId,
      dayKey: dayKey,
    );
  }
}

final AutoDisposeAsyncNotifierProvider<
  TodaysPlaylistsNotifier,
  List<GeneratedPlaylist>
>
todaysPlaylistsProvider = AsyncNotifierProvider.autoDispose(
  TodaysPlaylistsNotifier.new,
);

final AutoDisposeProvider<AsyncValue<List<LibraryItem>>>
todaysPlaylistItemsProvider = Provider.autoDispose((ref) {
  return ref
      .watch(todaysPlaylistsProvider)
      .whenData(
        (playlists) => [for (final playlist in playlists) playlist.item],
      );
});

/// The mix's name inside the app: `part-evening`, `waiting`, `daily-1`.
String? mixSlugOf(String playlistId) {
  final id = EphemeralPlaylistId.parse(playlistId);
  return id?.kind == EphemeralPlaylistKind.dailyMix ? id?.key : null;
}

/// What the mixes are made with, once the listening history is read.
final mixMakerProvider = Provider<MixMaker?>((ref) {
  final recommender = ref.watch(recommenderProvider).valueOrNull;
  return recommender == null
      ? null
      : MixMaker(recommender, clock: ref.watch(clockProvider));
});

/// Where the sliders of a mix stand.
final StateProviderFamily<MixTuning, String> mixTuningProvider =
    StateProvider.family((ref, playlistId) => const MixTuning());

/// Today's mixes as Home shows them: only the one for this time of day.
final AutoDisposeProvider<AsyncValue<List<GeneratedPlaylist>>>
homeMixesProvider = Provider.autoDispose((ref) {
  final now = DayPart.of(ref.watch(clockProvider)());
  return ref
      .watch(todaysPlaylistsProvider)
      .whenData(
        (playlists) => [
          for (final playlist in playlists)
            if (MixMaker.partOf(mixSlugOf(playlist.item.id)) case final part
                when part == null || part == now)
              playlist,
        ],
      );
});

class TodaysPlaylistSongsNotifier
    extends AutoDisposeFamilyAsyncNotifier<List<LibraryItem>, String> {
  @override
  FutureOr<List<LibraryItem>> build(String playlistId) {
    return loadGeneratedPlaylistSongs(
      ref,
      playlistId: playlistId,
      isOffline: ref.watch(isOfflineProvider),
    );
  }

  /// Plays [songs] under this mix from now on, until tomorrow.
  Future<void> replace(List<LibraryItem> songs) async {
    state = AsyncData(songs);
    final userId = ref.read(currentUserProvider)?.userId;
    if (userId == null) return;
    await ref
        .read(generatedPlaylistDatabaseProvider)
        .saveSongs(
          songs,
          playlistId: arg,
          userId: userId,
          libraryId: ref.read(currentLibraryProvider).valueOrNull?.id,
          dayKey: ref.read(currentDayProvider),
        );
  }

  /// "Not in this mix": counts as a skip, so the song comes up less often.
  Future<void> remove(LibraryItem song) async {
    final current = state.valueOrNull;
    if (current == null) return;
    await replace([
      for (final item in current)
        if (item.id != song.id) item,
    ]);
    await ref
        .read(songSkipsDatabaseProvider)
        .add(songId: song.id, at: ref.read(clockProvider)());
  }

  void updateItem(LibraryItem updated) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData([
      for (final item in current)
        if (item.id == updated.id) updated else item,
    ]);

    final userId = ref.read(currentUserProvider)?.userId;
    if (userId == null) return;
    unawaited(
      ref
          .read(generatedPlaylistDatabaseProvider)
          .updateSong(
            updated,
            userId: userId,
            libraryId: ref.read(currentLibraryProvider).valueOrNull?.id,
            dayKey: ref.read(currentDayProvider),
          ),
    );
  }
}

final todaysPlaylistSongsProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      TodaysPlaylistSongsNotifier,
      List<LibraryItem>,
      String
    >(TodaysPlaylistSongsNotifier.new);
