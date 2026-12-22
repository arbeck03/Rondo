import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';

class _FakePlayback extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  _FakePlayback(super.state);
}

class _MockDownloads extends Mock implements DownloadDatabase {}

class _MockMediaServerClient extends Mock implements MediaServerClient {}

const _playlist = LibraryItem(
  id: 'pl',
  name: 'Road trip',
  kind: ItemKind.playlist,
);

LibraryItem _song(String id) =>
    LibraryItem(id: id, name: 'Song $id', kind: ItemKind.song);

void main() {
  late _FakePlayback playback;

  setUpAll(() {
    registerFallbackValue(_playlist);
    registerFallbackValue(<LibraryItem>[]);
  });

  ProviderContainer containerWith({
    bool shuffleEnabled = false,
    List<Override> extra = const [],
  }) {
    playback = _FakePlayback(
      PlaybackState(
        album: null,
        songs: const [],
        status: PlaybackStatus.stopped,
        position: Duration.zero,
        cacheProgress: Duration.zero,
        shuffleEnabled: shuffleEnabled,
      ),
    );
    when(
      () => playback.play(
        any(),
        any(),
        any(),
        sourceId: any(named: 'sourceId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => playback.play(
        any(),
        any(),
        any(),
        sourceId: any(named: 'sourceId'),
        initialPosition: any(named: 'initialPosition'),
        resuming: any(named: 'resuming'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => playback.setShuffle(enabled: any(named: 'enabled')),
    ).thenAnswer((_) async {});
    return createProviderContainer(
      overrides: [
        playbackProvider.overrideWith((_) => playback),
        setPlaybackProvider.overrideWith(
          (ref) => SetPlaybackNotifier(ref, random: Random(7)),
        ),
        ...extra,
      ],
    );
  }

  final songs = [for (var i = 0; i < 8; i++) _song('$i')];

  group('shufflePlay', () {
    test('- plays every song once in a new order from its start', () async {
      final container = containerWith();

      final result = await container
          .read(setPlaybackProvider.notifier)
          .shufflePlay(_playlist, () async => songs);

      expect(result, SetPlaybackResult.started);
      final call = verify(
        () => playback.play(
          captureAny(),
          captureAny(),
          _playlist,
          sourceId: _playlist.id,
        ),
      )..called(1);
      final first = call.captured[0] as LibraryItem;
      final queue = call.captured[1] as List<LibraryItem>;
      expect(queue.map((s) => s.id).toSet(), songs.map((s) => s.id).toSet());
      expect(queue, hasLength(songs.length));
      expect(queue.map((s) => s.id), isNot(songs.map((s) => s.id)));
      expect(first, queue.first);
      verifyNever(() => playback.setShuffle(enabled: any(named: 'enabled')));
    });

    test('- turns shuffle mode off before playing the shuffled list', () async {
      final container = containerWith(shuffleEnabled: true);

      await container
          .read(setPlaybackProvider.notifier)
          .shufflePlay(_playlist, () async => songs);

      verifyInOrder([
        () => playback.adoptShuffle(enabled: false),
        () => playback.play(
          any(),
          any(),
          any(),
          sourceId: any(named: 'sourceId'),
        ),
      ]);
      verifyNever(() => playback.setShuffle(enabled: any(named: 'enabled')));
    });

    test('- leaves playback alone when the playlist is empty', () async {
      final container = containerWith(shuffleEnabled: true);

      final result = await container
          .read(setPlaybackProvider.notifier)
          .shufflePlay(_playlist, () async => const []);

      expect(result, SetPlaybackResult.empty);
      verifyNever(() => playback.setShuffle(enabled: any(named: 'enabled')));
      verifyNever(
        () => playback.play(
          any(),
          any(),
          any(),
          sourceId: any(named: 'sourceId'),
        ),
      );
    });
  });

  group('resume', () {
    late _MockMediaServerClient client;

    ResumePoint pointAt(String songId) => (
      item: _playlist,
      songId: songId,
      songName: 'Song $songId',
      songIndex: 4,
      songCount: songs.length,
      position: const Duration(seconds: 75),
      updatedAt: DateTime.utc(2026, 11, 9),
    );

    ProviderContainer resumeContainer(List<LibraryItem> stored) {
      client = _MockMediaServerClient();
      when(
        () => client.getPlaylistSongs(_playlist.id),
      ).thenAnswer((_) async => LibraryPage(items: stored));
      return containerWith(
        extra: [
          mediaServerClientProvider.overrideWith((_) => client),
          isOfflineProvider.overrideWithValue(false),
        ],
      );
    }

    test('- starts the saved song at the saved position', () async {
      final container = resumeContainer(songs);

      final result = await container
          .read(setPlaybackProvider.notifier)
          .resume(pointAt('4'));

      expect(result, SetPlaybackResult.started);
      verify(
        () => playback.play(
          songs[4],
          songs,
          _playlist,
          sourceId: _playlist.id,
          initialPosition: const Duration(seconds: 75),
          resuming: true,
        ),
      ).called(1);
    });

    test('- starts from the top when the saved song is gone', () async {
      final container = resumeContainer(songs);

      final result = await container
          .read(setPlaybackProvider.notifier)
          .resume(pointAt('gone'));

      expect(result, SetPlaybackResult.started);
      verify(
        () => playback.play(
          songs.first,
          songs,
          _playlist,
          sourceId: _playlist.id,
        ),
      ).called(1);
    });

    test('- reports an empty set', () async {
      final container = resumeContainer(const []);

      final result = await container
          .read(setPlaybackProvider.notifier)
          .resume(pointAt('4'));

      expect(result, SetPlaybackResult.empty);
    });
  });

  group('with a server that never answers', () {
    const album = LibraryItem(id: 'al', name: 'Album', kind: ItemKind.album);
    final offline = StateProvider<bool>((_) => false);
    late _MockMediaServerClient client;
    late _MockDownloads downloads;
    late Completer<LibraryPage> answer;

    ProviderContainer hangingContainer({
      required List<LibraryItem> saved,
      bool whole = true,
    }) {
      client = _MockMediaServerClient();
      downloads = _MockDownloads();
      answer = Completer<LibraryPage>();
      final rows = [
        for (final song in saved)
          DownloadedSong(
            item: song,
            filePath: '/${song.id}',
            sizeInBytes: 1,
            downloadDate: DateTime.utc(2026),
          ),
      ];
      when(() => client.getSongs('al')).thenAnswer((_) => answer.future);
      when(
        () => client.getPlaylistSongs('pl'),
      ).thenAnswer((_) => answer.future);
      when(
        () => downloads.getDownloadedSongs('al'),
      ).thenAnswer((_) async => rows);
      when(
        () => downloads.isAlbumDownloaded('al'),
      ).thenAnswer((_) async => whole);
      when(
        () => downloads.getDownloadedPlaylistSongs('pl'),
      ).thenAnswer((_) async => rows);
      when(() => downloads.getPlaylistSongIds('pl')).thenAnswer(
        (_) async => [for (final song in saved) song.id, if (!whole) 'more'],
      );
      return containerWith(
        extra: [
          mediaServerClientProvider.overrideWith((_) => client),
          downloadDatabaseProvider.overrideWithValue(downloads),
          manualOfflineProvider.overrideWithValue(false),
          isOfflineProvider.overrideWith((ref) => ref.watch(offline)),
        ],
      );
    }

    List<LibraryItem>? after(
      FakeAsync async,
      Future<List<LibraryItem>> songs,
      Duration wait,
    ) {
      List<LibraryItem>? result;
      unawaited(songs.then((value) => result = value));
      async.elapse(wait);
      return result;
    }

    test('- a downloaded album and playlist start within seconds', () {
      fakeAsync((async) {
        final container = hangingContainer(saved: songs);
        final playback = container.read(setPlaybackProvider.notifier);

        const wait = Duration(seconds: 3);
        expect(after(async, playback.albumSongs(album.id), wait), songs);
        // Each playlist song also carries its place in the playlist.
        final playlist = after(async, playback.playlistSongs('pl'), wait);
        expect(
          [for (final song in playlist!) song.id],
          [for (final song in songs) song.id],
        );
      });
    });

    test('- a quick answer still wins over the download', () {
      fakeAsync((async) {
        final container = hangingContainer(saved: songs.take(2).toList());
        final playback = container.read(setPlaybackProvider.notifier);

        final pending = playback.albumSongs(album.id);
        async.elapse(const Duration(seconds: 1));
        answer.complete(LibraryPage(items: songs));
        expect(after(async, pending, Duration.zero), songs);
      });
    });

    test('- a partly downloaded album gives the server longer', () {
      fakeAsync((async) {
        final part = songs.take(2).toList();
        final container = hangingContainer(saved: part, whole: false);
        final playback = container.read(setPlaybackProvider.notifier);

        final pending = playback.albumSongs(album.id);
        expect(after(async, pending, const Duration(seconds: 4)), isNull);
        expect(after(async, pending, const Duration(seconds: 5)), part);
      });
    });

    test('- going offline ends the wait, with or without downloads', () {
      fakeAsync((async) {
        for (final saved in [songs.take(2).toList(), <LibraryItem>[]]) {
          final container = hangingContainer(saved: saved, whole: false);
          final playback = container.read(setPlaybackProvider.notifier);

          final pending = playback.albumSongs(album.id);
          async.elapse(const Duration(seconds: 1));
          container.read(offline.notifier).state = true;
          expect(after(async, pending, Duration.zero), saved);
        }
      });
    });

    test('- without downloads the server gets its time', () {
      fakeAsync((async) {
        final container = hangingContainer(saved: const []);
        final playback = container.read(setPlaybackProvider.notifier);

        final pending = playback.albumSongs(album.id);
        expect(after(async, pending, const Duration(seconds: 20)), isNull);
        answer.complete(LibraryPage(items: songs));
        expect(after(async, pending, Duration.zero), songs);
      });
    });
  });
}
