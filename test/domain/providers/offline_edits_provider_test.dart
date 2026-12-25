import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/offline/pending_changes.dart';
import 'package:jplayer/src/data/backend/subsonic/offline_edits_client.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/pending_changes_provider.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/offline_edits_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';

class _MockDownloads extends Mock implements DownloadDatabase {}

class _MockClient extends Mock implements OfflineEditsClient {}

class _MockSync extends Mock implements DownloadSync {}

final _online = StateProvider<bool>((ref) => false);

DownloadedSong _downloaded(String id) => DownloadedSong(
  item: LibraryItem(id: id, name: 'song $id', kind: ItemKind.song),
  filePath: '/downloads/$id.flac',
  sizeInBytes: 1,
  downloadDate: DateTime(2026),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockDownloads downloads;
  late PendingChanges changes;

  setUp(() {
    downloads = _MockDownloads();
    changes = PendingChanges(null);
    when(() => downloads.getSongsByIds(any())).thenAnswer(
      (invocation) async => [
        for (final id in invocation.positionalArguments.first as List<String>)
          // Only songs named d… are on the phone.
          if (id.startsWith('d')) _downloaded(id),
      ],
    );
  });

  void holds(String playlistId, List<String> downloaded, [List<String>? all]) {
    when(
      () => downloads.getDownloadedPlaylistSongs(playlistId),
    ).thenAnswer((_) async => downloaded.map(_downloaded).toList());
    when(
      () => downloads.getPlaylistSongIds(playlistId),
    ).thenAnswer((_) async => all ?? downloaded);
  }

  ProviderContainer container([List<Override> more = const []]) =>
      createProviderContainer(
        overrides: [
          downloadDatabaseProvider.overrideWithValue(downloads),
          pendingChangesProvider.overrideWith((ref) => changes),
          ...more,
        ],
      );

  Future<List<LibraryItem>> songsOf(String playlistId) => container()
      .read(playlistSongsSourceProvider)
      .downloadedSnapshot(
        playlistId,
      );

  group('downloaded songs with waiting changes', () {
    test('- liked songs gain new likes on the phone, lose unlikes', () async {
      final liked = EphemeralPlaylistId.likedSongs('joe');
      holds(liked, ['d1', 'd2']);
      await changes.add(const PendingChange.like('d1', liked: false));
      await changes.add(const PendingChange.like('d3', liked: true));
      await changes.add(const PendingChange.like('streamed', liked: true));

      expect([for (final song in await songsOf(liked)) song.id], ['d3', 'd2']);
    });

    test('- a playlist shows additions and removals', () async {
      holds('pl', ['d1', 'd2', 'd1'], ['d1', 'x', 'd2', 'd1']);
      await changes.add(const PendingChange.addToPlaylist('pl', ['d5', 'y']));
      await changes.add(const PendingChange.addToPlaylist('other', ['d6']));
      await changes.add(
        PendingChange.removeFromPlaylist('pl', songId: 'd1', position: 3),
      );

      expect(
        [for (final song in await songsOf('pl')) song.playlistItemId],
        ['0:d1', '2:d2', '4:d5'],
      );
    });
  });

  test('changes are sent once the server is back', () async {
    final client = _MockClient();
    final sync = _MockSync();
    final sent = [
      const PendingChange.like('a', liked: true),
      const PendingChange.addToPlaylist('pl', ['b']),
    ];
    when(() => client.changes).thenReturn(changes);
    when(client.flush).thenAnswer((_) async => (sent: sent, serverAway: false));
    for (final change in sent) {
      await changes.add(change);
    }
    final ref = container([
      isOfflineProvider.overrideWith((ref) => !ref.watch(_online)),
      mediaServerClientProvider.overrideWithValue(client),
      downloadSyncProvider.overrideWithValue(sync),
    ])..listen(offlineEditsSenderProvider, (_, _) {});
    await pumpEventQueue();
    verifyNever(client.flush);

    ref.read(_online.notifier).state = true;
    await pumpEventQueue();

    verify(client.flush).called(1);
    verify(() => sync.syncPlaylist('pl')).called(1);
    expect(ref.read(offlineEditsSentProvider), 1);
    expect(ref.read(favouritesChangedProvider), 1);
  });
}
