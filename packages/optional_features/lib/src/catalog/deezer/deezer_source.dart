import 'dart:convert';

import 'package:optional_features/src/catalog/cache.dart';
import 'package:optional_features/src/catalog/deezer/deezer_api.dart';
import 'package:optional_features/src/catalog/models.dart';
import 'package:optional_features/src/catalog/source.dart';

/// Catalogue backed by Deezer's public, keyless API.
class DeezerCatalogSource implements CatalogSource {
  DeezerCatalogSource({
    DeezerApi? api,
    CatalogCacheStore? cache,
    String? userAgent,
    DateTime Function()? clock,
  }) : _api = api ?? DeezerApi(userAgent: userAgent),
       _cache = cache,
       _clock = clock ?? DateTime.now;

  static const sourceId = 'deezer';

  static const searchTtl = Duration(days: 1);
  static const detailTtl = Duration(days: 7);

  /// How many search results [findArtist] considers.
  static const _searchCandidates = 10;

  static const _brand = CatalogBrand(
    name: 'Deezer',
    color: 0xFFA238FF,
    logoSvg: '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<rect x="1" y="15" width="4" height="6" rx="1"/>
<rect x="7" y="11" width="4" height="10" rx="1"/>
<rect x="13" y="7" width="4" height="14" rx="1"/>
<rect x="19" y="3" width="4" height="18" rx="1"/></svg>''',
    description:
        'Artists and albums that are not on your server come from Deezer. '
        'Your search text is sent to Deezer.',
  );

  final DeezerApi _api;
  final CatalogCacheStore? _cache;
  final DateTime Function() _clock;

  @override
  String get id => sourceId;

  @override
  CatalogBrand get brand => _brand;

  @override
  Future<List<CatalogArtist>> searchArtists(
    String query, {
    int limit = 20,
  }) async {
    final term = query.trim();
    if (term.isEmpty) return const [];
    return _cachedList(
      'search-artist:$limit:${term.toLowerCase()}',
      searchTtl,
      CatalogArtist.fromJson,
      (artist) => artist.toJson(),
      () async {
        final page = await _api.get('search/artist', {
          'q': term,
          'limit': '$limit',
        });
        return _data(page).map(_artist).toList();
      },
    );
  }

  @override
  Future<List<CatalogAlbum>> searchAlbums(
    String query, {
    int limit = 20,
  }) async {
    final term = query.trim();
    if (term.isEmpty) return const [];
    return _cachedList(
      'search-album:$limit:${term.toLowerCase()}',
      searchTtl,
      CatalogAlbum.fromJson,
      (album) => album.toJson(),
      () async {
        final page = await _api.get('search/album', {
          'q': term,
          'limit': '$limit',
        });
        return _data(page).map(_album).toList();
      },
    );
  }

  @override
  Future<CatalogArtist?> artist(String id) => _cachedOne(
    'artist:$id',
    detailTtl,
    CatalogArtist.fromJson,
    (artist) => artist.toJson(),
    () async {
      final json = await _api.find('artist/$id');
      return json == null ? null : _artist(json);
    },
  );

  @override
  Future<List<CatalogArtist>> relatedArtists(
    String artistId, {
    int limit = 20,
  }) => _cachedList(
    'related:$limit:$artistId',
    detailTtl,
    CatalogArtist.fromJson,
    (artist) => artist.toJson(),
    () async {
      final page = await _api.get('artist/$artistId/related', {
        'limit': '$limit',
      });
      return _data(page).map(_artist).take(limit).toList();
    },
  );

  @override
  Future<List<CatalogAlbum>> albums(String artistId) => _cachedList(
    'albums:$artistId',
    detailTtl,
    CatalogAlbum.fromJson,
    (album) => album.toJson(),
    () async {
      final artist = await this.artist(artistId);
      final items = await _api.list('artist/$artistId/albums');
      return [
        for (final json in items) _album(json, artistName: artist?.name),
      ];
    },
  );

  @override
  Future<CatalogAlbumDetail?> album(String id) => _cachedOne(
    'album:$id',
    detailTtl,
    CatalogAlbumDetail.fromJson,
    (detail) => detail.toJson(),
    () async {
      final json = await _api.find('album/$id');
      if (json == null) return null;
      final tracks = await _api.list('album/$id/tracks');
      return CatalogAlbumDetail(
        album: _album(json),
        tracks: [for (final track in tracks) _track(track)],
      );
    },
  );

  /// Preview links are signed and expire, so they are never cached.
  @override
  Future<Uri?> previewUrl(String trackId) async {
    final json = await _api.find('track/$trackId');
    final preview = _string(json?['preview']);
    return preview == null ? null : Uri.tryParse(preview);
  }

  /// Finds the Deezer artist for a library artist.
  ///
  /// Only artists whose normalised name equals [name] are candidates. With one
  /// candidate it wins; with several, the one sharing the most album titles
  /// with [albumTitles] wins, then the one with the most fans. Returns `null`
  /// rather than guess when no name matches.
  @override
  Future<CatalogArtist?> findArtist(
    String name, {
    Iterable<String> albumTitles = const [],
  }) async {
    final wanted = normalizeCatalogName(name);
    if (wanted.isEmpty) return null;
    final found = await searchArtists(name, limit: _searchCandidates);
    final candidates = [
      for (final artist in found)
        if (normalizeCatalogName(artist.name) == wanted) artist,
    ];
    if (candidates.isEmpty) return null;
    if (candidates.length == 1) return candidates.single;

    final owned = {
      for (final title in albumTitles) normalizeCatalogName(title),
    }..remove('');
    if (owned.isEmpty) return _mostFans(candidates);

    CatalogArtist? best;
    var bestOverlap = 0;
    for (final candidate in candidates.take(3)) {
      final titles = (await albums(
        candidate.id,
      )).map((album) => normalizeCatalogName(album.title)).toSet();
      final overlap = titles.intersection(owned).length;
      if (overlap > bestOverlap) {
        best = candidate;
        bestOverlap = overlap;
      }
    }
    return best ?? _mostFans(candidates);
  }

  static CatalogArtist _mostFans(List<CatalogArtist> artists) =>
      artists.reduce((a, b) => b.fans > a.fans ? b : a);

  // ---- mapping -------------------------------------------------------------

  static CatalogArtist _artist(Map<String, Object?> json) => CatalogArtist(
    source: sourceId,
    id: '${json['id']}',
    name: _string(json['name']) ?? 'Unknown artist',
    pictureUrl: _image(json, 'picture'),
    fans: (json['nb_fan'] as num?)?.toInt() ?? 0,
    url: _uri(json['link']),
  );

  static CatalogAlbum _album(Map<String, Object?> json, {String? artistName}) {
    final artist = json['artist'];
    return CatalogAlbum(
      source: sourceId,
      id: '${json['id']}',
      title: _string(json['title']) ?? 'Unknown album',
      releaseType: releaseTypeOf(_string(json['record_type'])),
      coverUrl: _image(json, 'cover'),
      releaseDate: DateTime.tryParse(_string(json['release_date']) ?? ''),
      artistName: artist is Map ? _string(artist['name']) : artistName,
      upc: _string(json['upc']),
      url: _uri(json['link']),
      additionalData: {
        if (json['nb_tracks'] case final num tracks) 'tracks': tracks.toInt(),
        'label': ?_string(json['label']),
      },
    );
  }

  static CatalogTrack _track(Map<String, Object?> json) {
    final artist = json['artist'];
    return CatalogTrack(
      source: sourceId,
      id: '${json['id']}',
      title: _string(json['title']) ?? 'Unknown track',
      duration: Duration(seconds: (json['duration'] as num?)?.toInt() ?? 0),
      artistName: artist is Map ? _string(artist['name']) : null,
      trackNumber: (json['track_position'] as num?)?.toInt(),
      discNumber: (json['disk_number'] as num?)?.toInt(),
      isrc: _string(json['isrc']),
      hasPreview: _string(json['preview']) != null,
    );
  }

  static CatalogReleaseType releaseTypeOf(String? value) => switch (value) {
    'ep' => CatalogReleaseType.ep,
    'single' => CatalogReleaseType.single,
    'compile' || 'compilation' => CatalogReleaseType.compilation,
    _ => CatalogReleaseType.album,
  };

  static String? _image(Map<String, Object?> json, String field) =>
      _string(json['${field}_xl']) ??
      _string(json['${field}_big']) ??
      _string(json['${field}_medium']) ??
      _string(json[field]);

  static Iterable<Map<String, Object?>> _data(Map<String, Object?> page) {
    final data = page['data'];
    if (data is! List) return const [];
    return data.whereType<Map<Object?, Object?>>().map(
      (item) => item.map((key, value) => MapEntry('$key', value)),
    );
  }

  static String? _string(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static Uri? _uri(Object? value) {
    final text = _string(value);
    return text == null ? null : Uri.tryParse(text);
  }

  // ---- cache ---------------------------------------------------------------

  Future<List<T>> _cachedList<T>(
    String key,
    Duration ttl,
    T Function(Map<String, dynamic>) decode,
    Map<String, Object?> Function(T) encode,
    Future<List<T>> Function() load,
  ) async {
    final cached = await _read(key);
    if (cached is List) {
      try {
        return [
          for (final item in cached) decode(item as Map<String, dynamic>),
        ];
      } on Object {
        // A cache entry from an older format: load it again.
      }
    }
    final value = await load();
    await _write(key, [for (final item in value) encode(item)], ttl);
    return value;
  }

  Future<T?> _cachedOne<T>(
    String key,
    Duration ttl,
    T Function(Map<String, dynamic>) decode,
    Map<String, Object?> Function(T) encode,
    Future<T?> Function() load,
  ) async {
    final cached = await _read(key);
    if (cached is Map<String, dynamic>) {
      try {
        return decode(cached);
      } on Object {
        // A cache entry from an older format: load it again.
      }
    }
    final value = await load();
    if (value != null) await _write(key, encode(value), ttl);
    return value;
  }

  Future<Object?> _read(String key) async {
    final cache = _cache;
    if (cache == null) return null;
    try {
      final entry = await cache.read(sourceId, key);
      if (entry == null || !entry.expires.isAfter(_clock())) return null;
      return jsonDecode(entry.json);
    } on Object {
      return null;
    }
  }

  Future<void> _write(String key, Object value, Duration ttl) async {
    final cache = _cache;
    if (cache == null) return;
    try {
      await cache.write(
        sourceId,
        key,
        jsonEncode(value),
        expires: _clock().add(ttl),
      );
    } on Object {
      // The cache is an optimisation; a failed write must not fail the call.
    }
  }
}
