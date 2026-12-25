import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/offline/pending_changes.dart';
import 'package:jplayer/src/data/backend/subsonic/offline_edits_client.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'subsonic_test_support.dart';

void main() {
  late SubsonicFakeServer server;
  late PendingChanges changes;
  late OfflineEditsClient client;
  late List<PendingChange> noted;
  late bool offline;

  /// HTTP status of every answer; null lets the fake server answer.
  int? proxyStatus;

  setUpAll(registerSubsonicFallbacks);

  OfflineEditsClient clientWith(PendingChanges changes) => OfflineEditsClient(
    dio: server.dio,
    baseUrl: 'http://music.local:4533',
    userId: 'joe',
    token: 'tok:salt',
    deviceId: 'device-1',
    changes: changes,
    isOffline: () => offline,
    onChanged: (change) async => noted.add(change),
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = SubsonicFakeServer();
    server.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final status = proxyStatus;
          if (status == null) return handler.next(options);
          handler.reject(
            DioException.badResponse(
              statusCode: status,
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: status),
            ),
          );
        },
      ),
    );
    proxyStatus = null;
    offline = false;
    noted = [];
    for (final method in ['star', 'unstar', 'setRating', 'updatePlaylist']) {
      server.ok(method, const {});
    }
    changes = PendingChanges('pending');
    client = clientWith(changes);
  });

  void playlist(List<String> songs) => server.ok('getPlaylist', {
    'playlist': {
      'id': 'pl',
      'name': 'Mix',
      'entry': [for (final id in songs) childJson(id)],
    },
  });

  List<String> sentSongs(String key) => [
    for (final uri in server.calls('updatePlaylist'))
      ...?uri.queryParametersAll[key],
  ];

  group('while the server answers', () {
    test('- a like goes straight to it', () async {
      await client.setFavorite('a', favorite: true);

      expect(server.calls('star').single.queryParameters['id'], 'a');
      expect(changes.pending, isEmpty);
      expect(noted.single.liked, isTrue);
    });

    test('- a refusal is an error and is not kept', () async {
      server.on('star', (_) => subsonicFailed(70, 'not found'));

      await expectLater(
        client.setFavorite('a', favorite: true),
        throwsA(isA<DioException>()),
      );
      expect(changes.pending, isEmpty);
      expect(noted, isEmpty);
    });

    test("- a page that isn't the server's keeps the like", () async {
      server.on('star', (_) => '<html>Sign in to Wi-Fi</html>');

      await client.setFavorite('a', favorite: true);

      expect(changes.pending.single.id, 'a');
    });
  });

  group('while it is away', () {
    test('- nothing is sent, and the last like of a song counts', () async {
      offline = true;
      await client.setFavorite('a', favorite: true);
      await client.setFavorite('b', favorite: true);
      await client.setFavorite('a', favorite: false);
      await client.setRating('a', 4);
      expect(server.requests, isEmpty);
      expect(changes.likeOf('a'), isFalse);
      expect(changes.ratingOf('a'), 4);

      offline = false;
      final result = await client.flush();

      expect(result.sent, hasLength(3));
      expect(server.calls('star').single.queryParameters['id'], 'b');
      expect(server.calls('unstar').single.queryParameters['id'], 'a');
      expect(server.calls('setRating').single.queryParameters['rating'], '4');
      expect(changes.pending, isEmpty);
    });

    test('- a proxy answering 502 counts as away', () async {
      proxyStatus = 502;
      await client.setFavorite('a', favorite: true);
      expect(changes.pending, hasLength(1));

      expect((await client.flush()).serverAway, isTrue);
      expect(changes.pending, hasLength(1));

      proxyStatus = null;
      await client.flush();
      expect(server.calls('star'), hasLength(1));
      expect(changes.pending, isEmpty);
    });

    test('- waiting changes survive a restart', () async {
      offline = true;
      await client.setFavorite('a', favorite: true);
      await client.addPlaylistItems(playlistId: 'pl', itemIds: ['b', 'c']);

      final restarted = PendingChanges('pending');
      await restarted.loaded;

      expect(restarted.likeOf('a'), isTrue);
      expect(restarted.pending.last.songIds, ['b', 'c']);
    });

    test('- lists show a like that was not sent yet', () async {
      offline = true;
      await client.setFavorite('a', favorite: true);
      server.ok('getSong', {'song': childJson('a')});

      final item = await client.getItem('a', kind: ItemKind.song);

      expect(item.userData.isFavorite, isTrue);
    });
  });

  group('playlists', () {
    test('- a song added and removed again leaves nothing to send', () async {
      offline = true;
      await client.addPlaylistItems(playlistId: 'pl', itemIds: ['x', 'y']);
      await client.removePlaylistItem(playlistId: 'pl', entryId: '7:x');
      expect(changes.pending.single.songIds, ['y']);

      await client.removePlaylistItem(playlistId: 'pl', entryId: '7:y');
      expect(changes.pending, isEmpty);
    });

    test('- of two copies, the one nearest to its old place goes', () async {
      offline = true;
      await client.removePlaylistItem(playlistId: 'pl', entryId: '4:x');
      playlist(['x', 'a', 'b', 'x', 'c']);

      await client.flush();

      expect(sentSongs('songIndexToRemove'), ['3']);
    });

    test('- a song that is already gone needs no removal', () async {
      offline = true;
      await client.removePlaylistItem(playlistId: 'pl', entryId: '1:x');
      playlist(['a', 'b']);

      await client.flush();

      expect(server.calls('updatePlaylist'), isEmpty);
      expect(changes.pending, isEmpty);
    });

    test('- an addition whose answer got lost is not made twice', () async {
      proxyStatus = 504;
      await client.addPlaylistItems(playlistId: 'pl', itemIds: ['x', 'y']);
      expect(changes.pending.single.maybeSent, isTrue);

      proxyStatus = null;
      playlist(['a', 'x', 'y']);
      await client.flush();
      expect(server.calls('updatePlaylist'), isEmpty);
      expect(changes.pending, isEmpty);
    });

    test('- an addition that never arrived is made', () async {
      proxyStatus = 504;
      await client.addPlaylistItems(playlistId: 'pl', itemIds: ['x', 'y']);

      proxyStatus = null;
      playlist(['x', 'y', 'a']);
      await client.flush();
      expect(sentSongs('songIdToAdd'), ['x', 'y']);
    });
  });

  test('a change the server keeps refusing does not hold up others', () async {
    offline = true;
    await client.addPlaylistItems(playlistId: 'theirs', itemIds: ['x']);
    await client.setFavorite('a', favorite: true);
    server.on('updatePlaylist', (_) => subsonicFailed(50, 'not yours'));

    offline = false;
    for (var i = 0; i < OfflineEditsClient.maxFailures; i++) {
      await client.flush();
    }

    expect(server.calls('star'), hasLength(1));
    expect(
      server.calls('updatePlaylist'),
      hasLength(OfflineEditsClient.maxFailures),
    );
    expect(changes.pending, isEmpty);
  });

  test('a like taken back while it is being sent is sent again', () async {
    offline = true;
    await client.setFavorite('a', favorite: true);
    offline = false;
    server.on('star', (_) {
      changes.add(const PendingChange.like('a', liked: false));
      return subsonicOk();
    });

    await client.flush();

    expect(server.calls('unstar'), hasLength(1));
    expect(changes.pending, isEmpty);
  });
}
