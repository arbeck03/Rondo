import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/offline/kept_song.dart';
import 'package:jplayer/src/core/offline/library_keeper.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/media_server_exception.dart';
import 'package:jplayer/src/data/storages/kept_library_file.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:mocktail/mocktail.dart';

LibraryItem _song(
  String id, {
  String title = 'Glory Box',
  String artist = 'Portishead',
  String album = 'Dummy',
  int track = 11,
  int seconds = 300,
  String? recording,
}) => LibraryItem(
  id: id,
  name: title,
  kind: ItemKind.song,
  indexNumber: track,
  albumId: 'al-$album',
  albumName: album,
  artists: [ArtistRef(id: 'ar-$artist', name: artist)],
  duration: Duration(seconds: seconds),
  externalIds: {
    if (recording != null) ExternalIdProvider.musicBrainzRecording: recording,
  },
);

/// A server that hides a replaced song as Navidrome does: gone from every
/// list, but still answering by its ID, with its like.
class _Server extends Mock implements MediaServerClient {
  final songs = <String, LibraryItem>{};
  final hidden = <String>{};
  final liked = <String>[];
  final playlists = <String, List<String>>{};
  var lookups = 0;

  LibraryItem _seen(String id) => songs[id]!.copyWith(
    userData: PlaybackUserData(isFavorite: liked.contains(id)),
  );

  List<LibraryItem> get _visible => [
    for (final id in songs.keys)
      if (!hidden.contains(id)) _seen(id),
  ];

  void add(LibraryItem song) => songs[song.id] = song;

  void replace(String id, LibraryItem copy) {
    hidden.add(id);
    add(copy);
  }

  @override
  Future<LibraryPage> getAllSongs(LibraryQuery query) async => LibraryPage(
    items: [
      for (final id in liked)
        if (!hidden.contains(id)) _seen(id),
    ],
  );

  @override
  Future<LibraryItem> getItem(String itemId, {required ItemKind kind}) async {
    lookups++;
    if (!songs.containsKey(itemId)) {
      throw const MediaServerException(MediaServerErrorKind.notFound);
    }
    return _seen(itemId);
  }

  @override
  Future<LibraryPage> getSongs(String albumId) async => LibraryPage(
    items: [
      for (final song in _visible)
        if (song.albumId == albumId) song,
    ],
  );

  @override
  Future<LibraryPage> searchSongs(SearchQuery query) async => LibraryPage(
    items: [
      for (final song in _visible)
        if (song.name.contains(query.term) ||
            song.artistLabel.contains(query.term))
          song,
    ],
  );

  @override
  Future<LibraryPage> getPlaylistSongs(String playlistId) async => LibraryPage(
    items: [
      for (final id in playlists[playlistId]!)
        if (!hidden.contains(id)) _seen(id),
    ],
  );

  @override
  Future<void> replacePlaylistItems({
    required String playlistId,
    required List<String> itemIds,
  }) async => playlists[playlistId] = itemIds;

  @override
  Future<void> setFavorite(String itemId, {required bool favorite}) async {
    liked.remove(itemId);
    if (favorite) liked.add(itemId);
  }

  @override
  Future<void> setRating(String itemId, int rating) async {}
}

void main() {
  group('the new copy of a song', () {
    LibraryItem? found(LibraryItem old, List<LibraryItem> among) =>
        KeptSong.of(old).replacementIn(among);

    test('- is the same song on the same or another edition', () {
      final copy = _song('new', album: 'Dummy (Deluxe)', seconds: 302);
      expect(found(_song('old'), [copy])?.id, 'new');
    });

    test('- prefers the same album', () {
      expect(
        found(_song('old'), [
          _song('best-of', album: 'Best of'),
          _song('new'),
        ])?.id,
        'new',
      );
    });

    test('- is not a live version, a remix or a cover', () {
      expect(
        found(_song('old'), [
          _song('live', title: 'Glory Box (Live)', album: 'Roseland'),
          _song('long', seconds: 330),
          _song('cover', artist: 'Someone Else'),
        ]),
        isNull,
      );
    });

    test('- may be retagged in its place on the album', () {
      final copy = _song('new', title: 'Glory Box (Remastered 2014)');
      expect(found(_song('old'), [copy])?.id, 'new');
    });

    test('- is known by its recording, whatever its tags say', () {
      final copy = _song('new', title: 'GB', album: 'X', recording: 'mb-1');
      expect(found(_song('old', recording: 'mb-1'), [copy])?.id, 'new');
    });

    test('- is found with "е" written for "ё"', () {
      final old = _song('old', title: 'Всё идёт по плану', artist: 'ГО');
      final copy = _song('new', title: 'Все идет по плану', artist: 'ГО');
      expect(found(old, [copy])?.id, 'new');
    });
  });

  late Directory root;
  late _Server server;
  late DateTime now;

  LibraryKeeper keeper() => LibraryKeeper(
    client: server,
    store: KeptLibraryFile(
      serverId: 's',
      userId: 'joe',
      root: () async => root,
    ),
    now: () => now,
  );

  setUp(() {
    root = Directory.systemTemp.createTempSync('keeper');
    addTearDown(() => root.deleteSync(recursive: true));
    server = _Server()..add(_song('old'));
    now = DateTime(2026, 12, 22);
  });

  group('likes', () {
    setUp(() async {
      server.liked.add('old');
      await keeper().checkLikes();
    });

    test('- move to the new copy, also after a restart', () async {
      server.replace('old', _song('new', album: 'Dummy (Deluxe)'));

      final moved = await keeper().checkLikes();

      expect(moved.single.id, 'new');
      expect(server.liked, ['new']);
      expect(await keeper().checkLikes(), isEmpty);
    });

    test('- taken back elsewhere stay taken back', () async {
      server.liked.clear();
      server.replace('old', _song('new'));

      expect(await keeper().checkLikes(), isEmpty);
      expect(server.liked, isEmpty);
    });

    test('- are not given again by a second device', () async {
      final otherRoot = Directory.systemTemp.createTempSync('keeper2');
      addTearDown(() => otherRoot.deleteSync(recursive: true));
      LibraryKeeper other() => LibraryKeeper(
        client: server,
        store: KeptLibraryFile(
          serverId: 's',
          userId: 'joe',
          root: () async => otherRoot,
        ),
        now: () => now,
      );
      await other().checkLikes();
      server.replace('old', _song('new'));
      await keeper().checkLikes();
      await server.setFavorite('new', favorite: false);

      expect(await other().checkLikes(), isEmpty);
      expect(server.liked, isEmpty);
    });

    test('- wait for a copy that comes later', () async {
      server.hidden.add('old');
      expect(await keeper().checkLikes(), isEmpty);

      server.add(_song('new'));
      final asked = server.lookups;
      expect(await keeper().checkLikes(), isEmpty);
      expect(server.lookups, asked, reason: 'looked for not long ago');

      now = now.add(LibraryKeeper.retryAfter);
      expect((await keeper().checkLikes()).single.id, 'new');
    });

    test('- move even when the server forgot the old song', () async {
      server
        ..songs.remove('old')
        ..liked.clear()
        ..add(_song('new'));

      expect((await keeper().checkLikes()).single.id, 'new');
    });
  });

  group('playlists', () {
    setUp(() async {
      for (final id in ['a', 'b', 'c']) {
        server.add(_song(id, title: 'Song $id'));
      }
      server.playlists['pl'] = ['a', 'old', 'b', 'c'];
      await keeper().checkPlaylist('pl', await _shown(server));
    });

    test('- get the new copy in the old place', () async {
      server.replace('old', _song('new'));
      final repair = await keeper().checkPlaylist('pl', await _shown(server));
      expect(repair?.replacements.keys, ['old']);

      await keeper().repairPlaylist(repair!);

      expect(server.playlists['pl'], ['a', 'new', 'b', 'c']);
      expect(
        await keeper().checkPlaylist('pl', await _shown(server)),
        isNull,
      );
    });

    test('- keep a song that has no copy yet, and later edits', () async {
      server.replace('old', _song('new'));
      server.hidden.add('b');
      final repair = await keeper().checkPlaylist('pl', await _shown(server));
      server
        ..add(_song('d', title: 'Song d'))
        ..playlists['pl']!.remove('c')
        ..playlists['pl']!.add('d');

      await keeper().repairPlaylist(repair!);

      expect(server.playlists['pl'], ['a', 'new', 'b', 'd']);
    });

    test('- do not get back what was taken out', () async {
      server.playlists['pl'] = ['a', 'c'];
      server.replace('c', _song('c2', title: 'Song c'));

      final repair = await keeper().checkPlaylist('pl', await _shown(server));

      expect(repair?.replacements.keys, ['c']);
    });

    test('- are left alone after "Ignore"', () async {
      server.replace('old', _song('new'));
      final repair = await keeper().checkPlaylist('pl', await _shown(server));
      await keeper().dismiss(repair!);

      expect(
        await keeper().checkPlaylist('pl', await _shown(server)),
        isNull,
      );
    });
  });
}

Future<List<LibraryItem>> _shown(_Server server) async =>
    (await server.getPlaylistSongs('pl')).items;
