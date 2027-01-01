import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/catalog_cache_database.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _Deezer extends Mock implements DeezerCatalogSource {}

const _key = (artistId: 'ar', name: 'Harbor Static', musicBrainzId: null);
const CatalogKey _match = (source: 'musicbrainz', id: 'mb-1');

CatalogTopTrack _top(String title) => CatalogTopTrack(
  track: CatalogTrack(
    source: 'deezer',
    id: title,
    title: title,
    duration: const Duration(minutes: 3),
  ),
  album: const CatalogAlbum(
    source: 'deezer',
    id: '10',
    title: 'Wireframe',
    releaseType: CatalogReleaseType.album,
  ),
);

CatalogArtist _artist(String id, {String? deezerId}) => CatalogArtist(
  source: 'deezer',
  id: id,
  name: 'Harbor Static',
  additionalData: {'deezerId': ?deezerId},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late _Deezer deezer;
  late CatalogCacheDatabase links;

  setUp(() async {
    final dir = await Directory.systemTemp.createTemp('popular_db');
    await databaseFactory.setDatabasesPath(dir.path);
    links = CatalogCacheDatabase(DownloadDatabase(serverId: 'server'));
    deezer = _Deezer();
    when(() => deezer.id).thenReturn('deezer');
    when(
      () => deezer.artistKnownBy(any(), albumTitles: any(named: 'albumTitles')),
    ).thenAnswer((_) async => null);
    when(
      () => deezer.findArtist(any(), albumTitles: any(named: 'albumTitles')),
    ).thenAnswer((_) async => _artist('guess'));
    when(() => deezer.savedTopTracks(any())).thenAnswer((_) async => null);
    when(() => deezer.albums(any())).thenAnswer((_) async => const []);
    when(
      () => deezer.topTracks(any()),
    ).thenAnswer((_) async => [_top('Today')]);
  });

  ProviderContainer container({
    Future<CatalogKey?> Function()? match,
    String? link = 'linked',
    Future<List<CatalogAlbum>> Function()? albums,
  }) {
    final container = ProviderContainer(
      overrides: [
        catalogSourcesProvider.overrideWithValue([deezer]),
        catalogCacheDatabaseProvider.overrideWithValue(links),
        currentUserProvider.overrideWith((_) => null),
        libraryAlbumTitlesProvider.overrideWith((_, _) => const ['Wireframe']),
        catalogMatchProvider.overrideWith(
          (_, _) => match == null ? Future.value(_match) : match(),
        ),
        catalogAlbumsProvider.overrideWith(
          (_, _) => albums == null ? Future.value(const []) : albums(),
        ),
        catalogArtistProvider.overrideWith(
          (_, _) async => _artist('mb-1', deezerId: link),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<String?> idOf(ProviderContainer container) {
    container.listen(deezerArtistIdProvider(_key), (_, _) {});
    return container.read(deezerArtistIdProvider(_key).future);
  }

  Future<String?> kept() async =>
      (await links.artistLink('ar', 'deezer'))?.catalogId;

  test('a certain name does not wait for MusicBrainz', () async {
    when(
      () => deezer.artistKnownBy(any(), albumTitles: any(named: 'albumTitles')),
    ).thenAnswer((_) async => _artist('named'));
    final never = Completer<CatalogKey?>();

    expect(await idOf(container(match: () => never.future)), 'named');
    expect(await kept(), 'named');
  });

  test('a kept ID asks nobody', () async {
    await links.saveArtistLink('ar', 'deezer', catalogId: 'kept');

    expect(await idOf(container()), 'kept');
    verifyNever(
      () => deezer.artistKnownBy(any(), albumTitles: any(named: 'albumTitles')),
    );
  });

  test("an uncertain name waits for MusicBrainz's link", () async {
    expect(await idOf(container()), 'linked');
    expect(await kept(), 'linked');
  });

  test('a guess is used but not kept', () async {
    expect(await idOf(container(link: null)), 'guess');
    expect(await kept(), isNull);
  });

  test('without MusicBrainz nothing is guessed', () async {
    await expectLater(
      idOf(container(match: () => Future.error(StateError('down')))),
      throwsStateError,
    );
    expect(await kept(), isNull);
  });

  group('the list', () {
    Future<List<String>> shown({
      required bool fresh,
      List<CatalogTopTrack>? now,
    }) async {
      var kept = (tracks: [_top('Yesterday')], fresh: fresh);
      when(() => deezer.savedTopTracks(any())).thenAnswer((_) async => kept);
      if (now == null) {
        when(() => deezer.topTracks(any())).thenThrow(StateError('down'));
      } else {
        when(() => deezer.topTracks(any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 40));
          kept = (tracks: now, fresh: true);
          return now;
        });
      }
      final app = container();
      final seen = <String>[];
      app.listen(artistPopularProvider(_key), (_, next) {
        final titles = next.valueOrNull?.tracks.map((t) => t.title).join();
        if (titles != null && (seen.isEmpty || seen.last != titles)) {
          seen.add(titles);
        }
      });
      for (var i = 0; i < 30; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      return seen;
    }

    test("shows the kept one, then today's", () async {
      expect(await shown(fresh: false, now: [_top('Today')]), [
        'Yesterday',
        'Today',
      ]);
    });

    test('asks nothing within a day', () async {
      expect(await shown(fresh: true, now: [_top('Today')]), ['Yesterday']);
      verifyNever(() => deezer.topTracks(any()));
    });

    test('keeps the old one when Deezer is down', () async {
      expect(await shown(fresh: false), ['Yesterday']);
    });
  });

  group("a page shared with a namesake", () {
    CatalogAlbum release(String title) => CatalogAlbum(
      source: 'deezer',
      id: title,
      title: title,
      releaseType: CatalogReleaseType.album,
    );
    const own = ['One', 'Two', 'Three', 'Four', 'Five'];

    Future<(List<String>, List<String>)> shown({
      required Future<List<CatalogAlbum>> Function() listed,
    }) async {
      when(() => deezer.albums(any())).thenAnswer(
        (_) async => [
          for (final title in [...own, 'New', 'Stranger']) release(title),
        ],
      );
      when(() => deezer.credits(any())).thenAnswer(
        (call) async => ReleaseCredits(
          label: call.positionalArguments.single == 'Stranger'
              ? 'Elsewhere'
              : 'Home',
          artistIds: const ['linked'],
        ),
      );
      when(() => deezer.topTracks(any())).thenAnswer(
        (_) async => [
          for (final title in ['One', 'Stranger'])
            CatalogTopTrack(track: _top(title).track, album: release(title)),
        ],
      );
      final app = container(albums: listed);
      app
        ..listen(deezerReleasesProvider(_key), (_, _) {})
        ..listen(artistPopularProvider(_key), (_, _) {});
      for (var i = 0; i < 40; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      return (
        [
          for (final album
              in app.read(deezerReleasesProvider(_key)).requireValue)
            album.title,
        ],
        [
          for (final track
              in app.read(artistPopularProvider(_key)).requireValue.tracks)
            track.title,
        ],
      );
    }

    test('shows neither their releases nor their songs', () async {
      final (releases, songs) = await shown(
        listed: () async => [for (final title in own) release(title)],
      );
      expect(releases, unorderedEquals([...own, 'New']));
      expect(songs, ['One']);
    });

    test('is shown whole when MusicBrainz is down', () async {
      final (releases, songs) = await shown(
        listed: () => Future.error(StateError('down')),
      );
      expect(releases, unorderedEquals([...own, 'New', 'Stranger']));
      expect(songs, ['One', 'Stranger']);
    });

    test('waits for top tracks before running credit lookups', () async {
      final topGate = Completer<List<CatalogTopTrack>>();
      var creditsCalled = 0;
      when(() => deezer.albums(any())).thenAnswer(
        (_) async => [
          for (final title in [...own, 'Stranger']) release(title),
        ],
      );
      when(() => deezer.topTracks(any())).thenAnswer((_) => topGate.future);
      when(() => deezer.credits(any())).thenAnswer((call) async {
        creditsCalled++;
        return ReleaseCredits(
          label: call.positionalArguments.single == 'Stranger'
              ? 'Elsewhere'
              : 'Home',
          artistIds: const ['linked'],
        );
      });

      final app = container(
        albums: () async => [for (final title in own) release(title)],
      )..listen(namesakeReleasesProvider(_key), (_, _) {});
      for (var i = 0; i < 15; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(creditsCalled, 0);

      topGate.complete([
        CatalogTopTrack(track: _top('One').track, album: release('One')),
      ]);
      final namesakes = await app.read(namesakeReleasesProvider(_key).future);
      expect(creditsCalled, greaterThan(0));
      expect(namesakes, {'Stranger'});
    });
  });

  test('catalogDeezerArtistIdProvider extracts deezer-prefixed ID directly', () async {
    var askedCatalog = 0;
    final app = ProviderContainer(
      overrides: [
        catalogSourcesProvider.overrideWithValue([deezer]),
        catalogArtistProvider.overrideWith((_, _) async {
          askedCatalog++;
          return null;
        }),
      ],
    );
    addTearDown(app.dispose);

    const key = (
      source: 'musicbrainz',
      id: '${MusicBrainzCatalogSource.deezerPrefix}4242',
    );
    expect(await app.read(catalogDeezerArtistIdProvider(key).future), '4242');
    expect(askedCatalog, 0);
  });
}
