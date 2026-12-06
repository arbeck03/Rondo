// Opt-in, read-only check against a real Lidarr:
//
//   RONDO_SMOKE=1 dart test test/lidarr/lidarr_live_test.dart
//
// Reads RONDO_LIDARR_URL and RONDO_LIDARR_API_KEY from the file named by
// RONDO_LIDARR_ENV (default ~/.config/rondo/lidarr.env). Never commit those.
// Only GET requests are made: nothing on the server changes.
import 'dart:io';

import 'package:optional_features/lidarr.dart';
import 'package:test/test.dart';

Map<String, String> _env() {
  final path =
      Platform.environment['RONDO_LIDARR_ENV'] ??
      '${Platform.environment['HOME']}/.config/rondo/lidarr.env';
  final file = File(path);
  if (!file.existsSync()) return const {};
  return {
    for (final line in file.readAsLinesSync())
      if (line.contains('=') && !line.trimLeft().startsWith('#'))
        line.substring(0, line.indexOf('=')).trim(): line
            .substring(line.indexOf('=') + 1)
            .trim(),
  };
}

void main() {
  final env = _env();
  final url = env['RONDO_LIDARR_URL'] ?? '';
  final key = env['RONDO_LIDARR_API_KEY'] ?? '';
  final skip = Platform.environment['RONDO_SMOKE'] != '1'
      ? 'set RONDO_SMOKE=1 to call a real Lidarr'
      : (url.isEmpty || key.isEmpty ? 'no Lidarr in the env file' : false);

  test('status, settings, library, lookups and queue', () async {
    final client = LidarrClient(baseUrl: url, apiKey: key);

    expect((await client.status()).version, isNotEmpty);
    expect(await client.rootFolders(), isNotEmpty);
    expect(await client.qualityProfiles(), isNotEmpty);
    expect(await client.metadataProfiles(), isNotEmpty);

    final artists = await client.artists();
    if (artists.isNotEmpty) {
      final first = artists.first;
      expect((await client.artistByMbid(first.foreignArtistId))?.id, first.id);
      expect(
        (await client.lookupArtist(first.foreignArtistId))?.isAdded,
        isTrue,
      );
      final albums = await client.albums(artistId: first.id);
      if (albums.isNotEmpty) {
        final byGroup = await client.albumByReleaseGroup(
          albums.first.foreignAlbumId,
        );
        expect(byGroup?.id, albums.first.id);
      }
    }

    final ram = await client.lookupAlbum(
      'aa997ea0-2936-40bd-884d-3af8a0e064dc',
    );
    expect(ram?.title, 'Random Access Memories');
    expect(await client.searchArtists('Daft Punk'), isNotEmpty);
    await client.queue();
  }, skip: skip);

  test('a wrong key is refused', () async {
    final client = LidarrClient(baseUrl: url, apiKey: 'wrong');
    await expectLater(
      client.status(),
      throwsA(
        isA<LidarrException>().having(
          (e) => e.isUnauthorized,
          'isUnauthorized',
          isTrue,
        ),
      ),
    );
  }, skip: skip);

  test('signing in with the Lidarr login reads the same API key', () async {
    final user = env['RONDO_LIDARR_USER'] ?? '';
    final password = env['RONDO_LIDARR_PASS'] ?? '';
    if (user.isEmpty) return;
    final read = await LidarrSignIn().apiKey(
      url: url,
      username: user,
      password: password,
    );
    expect(read == key, isTrue, reason: 'the keys differ');
    await expectLater(
      LidarrSignIn().apiKey(
        url: url,
        username: user,
        password: 'wrong-$password',
      ),
      throwsA(isA<LidarrException>()),
    );
  }, skip: skip);
}
