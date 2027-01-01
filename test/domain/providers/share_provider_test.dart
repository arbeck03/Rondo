import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/share/share_client.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? last;
  int status = 201;
  String body = '{"id":"tok1","url":"https://share.example.com/s/tok1"}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ProviderContainer makeContainer({
    required _RecordingAdapter adapter,
    ServerType serverType = ServerType.subsonic,
    bool cut = false,
  }) {
    final container = ProviderContainer(
      overrides: [
        currentServerIdProvider.overrideWith((ref) => 'srv-1'),
        currentServerTypeProvider.overrideWith((ref) => serverType),
        currentUserProvider.overrideWith(
          (ref) => const User(userId: 'alex', token: 'tok123:salt456'),
        ),
        onlyMyServerProvider.overrideWithValue(cut),
        shareClientFactoryProvider.overrideWithValue(
          (url, creds) => ShareClient(
            baseUrl: url,
            credentials: creds,
            dio: Dio()..httpClientAdapter = adapter,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('saves, restores, clears and respects onlyMyServer cut-off', () async {
    final adapter = _RecordingAdapter();
    final container = makeContainer(adapter: adapter);
    await container.read(shareUrlProvider.notifier).ready;

    expect(container.read(shareAvailableProvider), isFalse);
    expect(container.read(shareMakerProvider), isNull);

    expect(
      await container.read(shareUrlProvider.notifier).save('http://insecure'),
      isFalse,
    );
    expect(
      await container
          .read(shareUrlProvider.notifier)
          .save('https://share.example.com/'),
      isTrue,
    );
    expect(container.read(shareUrlProvider), 'https://share.example.com');
    expect(container.read(shareAvailableProvider), isTrue);
    expect(container.read(shareMakerProvider), isNotNull);

    // A second container restores the persisted URL, but stays disabled if cut.
    final cutContainer = makeContainer(adapter: adapter, cut: true);
    await cutContainer.read(shareUrlProvider.notifier).ready;
    expect(cutContainer.read(shareUrlProvider), 'https://share.example.com');
    expect(cutContainer.read(shareAvailableProvider), isFalse);
    expect(cutContainer.read(shareMakerProvider), isNull);

    // Clearing removes the URL.
    expect(await container.read(shareUrlProvider.notifier).save(''), isTrue);
    expect(container.read(shareUrlProvider), isEmpty);
    expect(container.read(shareMakerProvider), isNull);
  });

  test('shares a library song with its parent albumId', () async {
    final adapter = _RecordingAdapter();
    final container = makeContainer(adapter: adapter);
    await container.read(shareUrlProvider.notifier).ready;
    await container
        .read(shareUrlProvider.notifier)
        .save('https://share.example.com');

    final maker = container.read(shareMakerProvider)!;
    const song = LibraryItem(
      id: 'song-2',
      name: 'Harbour Lights',
      kind: ItemKind.song,
      albumId: 'alb-1',
      albumName: 'Low Tide Signals',
      duration: Duration(seconds: 248),
    );
    final url = await maker.link(song);
    expect(url, Uri.parse('https://share.example.com/s/tok1'));

    final payload = adapter.last!.data as Map<String, dynamic>;
    expect(payload['source'], 'navidrome');
    expect(payload['albumId'], 'alb-1');
    expect(payload['songId'], 'song-2');
    expect(payload['sharedBy'], 'alex');
  });

  test('shares a catalog album mixing owned Navidrome and Octo tracks', () async {
    final adapter = _RecordingAdapter();
    final container = makeContainer(adapter: adapter);
    await container.read(shareUrlProvider.notifier).ready;
    await container
        .read(shareUrlProvider.notifier)
        .save('https://share.example.com');

    final maker = container.read(shareMakerProvider)!;
    final detail = CatalogAlbumDetail(
      album: CatalogAlbum(
        id: 'dz-99',
        source: 'deezer',
        title: 'Wireframe',
        artistName: 'Harbor Static',
        releaseType: CatalogReleaseType.album,
        releaseDate: DateTime(2025),
        coverUrl: 'https://cdn.example.com/cover.jpg',
        additionalData: const {'genre': 'Electronic'},
      ),
      tracks: const [],
    );
    const songs = [
      LibraryItem(
        id: 'navi-1',
        name: 'Signal Path',
        kind: ItemKind.song,
        indexNumber: 1,
        discNumber: 1,
        duration: Duration(seconds: 192),
      ),
      LibraryItem(
        id: 'octo-2',
        name: 'Ground Loop',
        kind: ItemKind.song,
        indexNumber: 2,
        discNumber: 1,
        duration: Duration(seconds: 241),
        octoExternal: true,
      ),
    ];

    final url = await maker.linkCatalogAlbum(detail, songs, focusSong: songs[1]);
    expect(url, Uri.parse('https://share.example.com/s/tok1'));

    final payload = adapter.last!.data as Map<String, dynamic>;
    expect(payload['source'], 'octo');
    expect(payload['albumId'], 'dz-99');
    expect(payload['songId'], 'octo-2');
    expect(payload['title'], 'Wireframe');
    expect(payload['artist'], 'Harbor Static');
    expect(payload['year'], 2025);
    expect(payload['genre'], 'Electronic');
    expect(payload['coverUrl'], 'https://cdn.example.com/cover.jpg');
    final tracks = payload['tracks'] as List<dynamic>;
    expect(tracks, hasLength(2));
    expect((tracks[0] as Map)['source'], 'navidrome');
    expect((tracks[1] as Map)['source'], 'octo');
  });

  test('forget removes persisted share url for a server and user', () async {
    final adapter = _RecordingAdapter();
    final container = makeContainer(adapter: adapter);
    await container.read(shareUrlProvider.notifier).ready;
    await container
        .read(shareUrlProvider.notifier)
        .save('https://share.example.com');

    final prefs = await container.read(sharedPreferencesProvider.future);
    await ShareUrlNotifier.forget(prefs, serverId: 'srv-1', userId: 'alex');
    expect(
      prefs.getString(ShareUrlNotifier.urlKey('srv-1', 'alex')),
      isNull,
    );
  });
}
