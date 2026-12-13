import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// An album or playlist being downloaded: what it is, its songs and how far
/// each one has got (0 to 1).
class CollectionDownload {
  const CollectionDownload({
    required this.item,
    required this.songs,
    required this.progress,
  });

  final LibraryItem item;
  final List<LibraryItem> songs;
  final List<double> progress;

  /// Songs finished, for "Downloading 7 of 11".
  int get done => progress.where((value) => value >= 1).length;
}

class DownloadActivity {
  const DownloadActivity({
    this.collections = const {},
    this.songs = const {},
    this.jobs = const {},
    this.paused = false,
  });

  final Map<String, double> collections;
  final Map<String, DownloadTask> songs;

  /// The same downloads as [collections], with their songs.
  final Map<String, CollectionDownload> jobs;

  /// Whether new songs wait until downloads resume.
  final bool paused;

  DownloadActivity copyWith({
    Map<String, double>? collections,
    Map<String, DownloadTask>? songs,
    Map<String, CollectionDownload>? jobs,
    bool? paused,
  }) => DownloadActivity(
    collections: collections ?? this.collections,
    songs: songs ?? this.songs,
    jobs: jobs ?? this.jobs,
    paused: paused ?? this.paused,
  );
}

class DownloadActivityNotifier extends Notifier<DownloadActivity> {
  static const _settled = {
    DownloadStatus.completed,
    DownloadStatus.failed,
    DownloadStatus.canceled,
  };

  @override
  DownloadActivity build() => const DownloadActivity();

  void setCollectionProgress(String id, double? progress) {
    state = state.copyWith(
      collections: progress == null
          ? ({...state.collections}..remove(id))
          : {...state.collections, id: progress},
      jobs: progress == null ? ({...state.jobs}..remove(id)) : null,
    );
  }

  /// Progress of a collection with its songs: [progress] has one value per
  /// song.
  void reportCollection(CollectionDownload job) {
    final progress = job.progress;
    state = state.copyWith(
      collections: {
        ...state.collections,
        job.item.id: progress.isEmpty ? 0 : progress.sum / progress.length,
      },
      jobs: {...state.jobs, job.item.id: job},
    );
  }

  void setPaused({required bool paused}) =>
      state = state.copyWith(paused: paused);

  void trackSong(DownloadTask task) {
    state = state.copyWith(songs: {...state.songs, task.id: task});
  }

  void untrackSong(String id) {
    if (!state.songs.containsKey(id)) return;
    state = state.copyWith(songs: {...state.songs}..remove(id));
  }

  void pruneSettled() {
    final live = {
      for (final MapEntry(:key, :value) in state.songs.entries)
        if (!_settled.contains(value.status.value)) key: value,
    };
    if (live.length != state.songs.length) state = state.copyWith(songs: live);
  }
}

final downloadActivityProvider =
    NotifierProvider<DownloadActivityNotifier, DownloadActivity>(
      DownloadActivityNotifier.new,
    );

final ProviderFamily<double?, String> downloadProgressProvider =
    Provider.family<double?, String>(
      (ref, id) => ref.watch(
        downloadActivityProvider.select((activity) => activity.collections[id]),
      ),
    );

final ProviderFamily<DownloadTask?, String> songDownloadTaskProvider =
    Provider.family<DownloadTask?, String>(
      (ref, id) => ref.watch(
        downloadActivityProvider.select((activity) => activity.songs[id]),
      ),
    );
