// Phone layouts of the catalogue pages (`ice-C-Album`, `ice-C-Artist`):
// previews on, Lidarr connected, nothing added yet.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/catalog/catalog_album_page.dart';
import 'package:jplayer/src/presentation/pages/catalog/catalog_artist_page.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

import '../design/design_harness.dart';

class _Source implements CatalogSource {
  @override
  String get id => 'deezer';
  @override
  CatalogBrand get brand => DeezerCatalogSource().brand;
  @override
  Future<CatalogAlbumDetail?> album(String id) async => CatalogAlbumDetail(
    album: _album,
    tracks: [
      for (final (i, t) in [
        'Signal Path',
        'Ground Loop',
        'Patch Bay',
        'Soft Clip',
      ].indexed)
        CatalogTrack(
          source: 'deezer',
          id: '$i',
          title: t,
          duration: Duration(seconds: 180 + i * 20),
          trackNumber: i + 1,
          hasPreview: true,
        ),
    ],
  );
  @override
  Future<List<CatalogAlbum>> albums(String artistId) async => [
    _album,
    CatalogAlbum(
      source: 'deezer',
      id: '2',
      title: 'Low Voltage',
      releaseType: CatalogReleaseType.album,
      releaseDate: DateTime(2023),
    ),
    CatalogAlbum(
      source: 'deezer',
      id: '3',
      title: 'Ground EP',
      releaseType: CatalogReleaseType.ep,
      releaseDate: DateTime(2022),
    ),
  ];
  @override
  Future<List<CatalogArtist>> relatedArtists(
    String artistId, {
    int limit = 20,
  }) async => const [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _album = CatalogAlbum(
  source: 'deezer',
  id: '1',
  title: 'Wireframe',
  releaseType: CatalogReleaseType.album,
  releaseDate: DateTime(2025),
  artistName: 'Harbor Static',
);
const _artist = CatalogArtist(
  source: 'deezer',
  id: '9',
  name: 'Harbor Static',
  fans: 214000,
);

void main() {
  setUpAll(loadDesignFonts);
  for (final width in [360.0, 390.0]) {
    for (final (name, page) in [
      ('album', CatalogAlbumPage(album: _album) as Widget),
      ('artist', const CatalogArtistPage(artist: _artist) as Widget),
    ]) {
      testWidgets('catalog $name at $width px matches the design', (
        tester,
      ) async {
        stubScreenPlugins({
          'flutter.app_settings': jsonEncode({'catalog_previews': true}),
        });
        useWindow(tester, width, 844);
        await precacheDesignAssets(tester, const [
          Images.artistSample,
          Images.album,
        ]);
        final source = _Source();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              isOfflineProvider.overrideWithValue(false),
              catalogSourcesProvider.overrideWithValue([source]),
              installedCatalogSourcesProvider.overrideWithValue([source]),
              lidarrAddVisibleProvider.overrideWithValue(true),
              lidarrClientProvider.overrideWithValue(null),
            ],
            child: designApp(page),
          ),
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/catalog_${name}_${width.toInt()}.png'),
        );
      });
    }
  }
}
