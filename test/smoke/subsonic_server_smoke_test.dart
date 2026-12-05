// Opt-in smoke test against a real Subsonic / OpenSubsonic server.
//
//   RONDO_SMOKE=1 flutter test test/smoke
//
// Reads RONDO_TEST_SERVER, RONDO_TEST_USER and RONDO_TEST_PASSWORD from the
// file named by RONDO_TEST_SERVER_ENV (default ~/.config/rondo/test-server.env).
// Never put those values in the repository. Output is limited to counts and
// yes/no checks, so the server address and credentials do not reach logs.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_authenticator.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_client.dart';
import 'package:jplayer/src/data/params/params.dart';

Map<String, String> _readEnv() {
  final path =
      Platform.environment['RONDO_TEST_SERVER_ENV'] ??
      '${Platform.environment['HOME']}/.config/rondo/test-server.env';
  final file = File(path);
  if (!file.existsSync()) return const {};
  return {
    for (final line in file.readAsLinesSync())
      if (line.contains('=') && !line.trimLeft().startsWith('#'))
        line.substring(0, line.indexOf('=')).trim(): line
            .substring(line.indexOf('=') + 1)
            .trim()
            .replaceAll(RegExp(r'''^["']|["']$'''), ''),
  };
}

void main() {
  final env = _readEnv();
  final enabled = Platform.environment['RONDO_SMOKE'] == '1';
  final skip = !enabled
      ? 'set RONDO_SMOKE=1 to run'
      : env['RONDO_TEST_SERVER'] == null
      ? 'no test server configured'
      : null;

  late SubsonicClient client;

  setUpAll(() async {
    if (skip != null) return;
    final serverUrl = env['RONDO_TEST_SERVER']!;
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    final session = await SubsonicAuthenticator(dio).signIn(
      UserCredentials(
        username: env['RONDO_TEST_USER']!,
        pw: env['RONDO_TEST_PASSWORD']!,
        serverUrl: serverUrl,
      ),
      serverUrl: serverUrl,
    );
    printOnFailure('signed in to a ${session.serverName} server');
    client = SubsonicClient(
      dio: Dio(),
      baseUrl: serverUrl,
      userId: session.userId,
      token: session.token,
      deviceId: 'rondo-smoke-test',
    );
  });

  test('- signs in and reads the capabilities', skip: skip, () async {
    final capabilities = await client.resolveCapabilities();
    print('lyrics extension: ${capabilities.lyrics}');
  });

  test('- lists music folders, albums and artists', skip: skip, () async {
    final folders = await client.getLibraries();
    final albums = await client.getAlbums(const LibraryQuery(limit: 20));
    final artists = await client.getArtists(const LibraryQuery(limit: 20));
    print(
      'folders: ${folders.items.length}, albums: ${albums.items.length}, '
      'artists: ${artists.items.length}',
    );
    expect(folders.items, isNotEmpty);
    expect(albums.items, isNotEmpty);
  });

  test('- opens an album and resolves a song stream', skip: skip, () async {
    final albums = await client.getAlbums(const LibraryQuery(limit: 1));
    final songs = await client.getSongs(albums.items.first.id);
    print('songs on the first album: ${songs.items.length}');
    expect(songs.items, isNotEmpty);

    final song = songs.items.first;
    final source = await client.resolveStreamSource(
      song,
      playSessionId: 'rondo-smoke-test',
      target: StreamTargetProfile.localPlayer(isAndroid: true),
    );
    final response = await Dio().getUri<List<int>>(
      source.uri,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {'Range': 'bytes=0-1023'},
      ),
    );
    print(
      'stream: HTTP ${response.statusCode}, ${response.data?.length} bytes, '
      'transcode: ${source.requiresTranscode}',
    );
    expect(response.statusCode, anyOf(200, 206));
    expect(response.data, isNotEmpty);

    final cover = client.imageUri(albums.items.first, size: 300);
    if (cover != null) {
      final image = await Dio().getUri<List<int>>(
        cover,
        options: Options(responseType: ResponseType.bytes),
      );
      print('cover: HTTP ${image.statusCode}, ${image.data?.length} bytes');
      expect(image.statusCode, 200);
    }

    final lyrics = await client.getLyrics(song.id);
    print('lyrics for the first song: ${lyrics?.lines.length ?? 0} lines');
  });
}
