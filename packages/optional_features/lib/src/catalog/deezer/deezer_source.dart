import 'package:optional_features/src/catalog/cache.dart';
import 'package:optional_features/src/catalog/cached.dart';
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
       _cache = CatalogCacheAccess(sourceId, cache, clock: clock);

  static const sourceId = 'deezer';

  static const searchTtl = Duration(days: 1);
  static const detailTtl = Duration(days: 7);

  /// An artist's releases are read daily, so a new one shows the next day.
  static const discographyTtl = Duration(days: 1);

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
  final CatalogCacheAccess _cache;

  /// The API client, shared with sources that borrow Deezer's extras.
  DeezerApi get api => _api;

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
    return _cache.list(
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
    return _cache.list(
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
  Future<CatalogArtist?> artist(String id) => _cache.one(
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
  }) => _cache.list(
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

  static String _topKey(String artistId, int limit) => 'top:$limit:$artistId';

  /// The artist's most played tracks on Deezer, most played first, each with
  /// the album it is on. Read again once a day.
  Future<List<CatalogTopTrack>> topTracks(
    String artistId, {
    int limit = topTracksLimit,
  }) async {
    final saved = await savedTopTracks(artistId, limit: limit);
    if (saved != null && saved.fresh) return saved.tracks;
    final page = await _api.get('artist/$artistId/top', {'limit': '$limit'});
    final tracks = [
      for (final json in _data(page))
        if (json['album'] case final Map<Object?, Object?> album)
          CatalogTopTrack(
            track: _track(json),
            album: _album(
              album.map((key, value) => MapEntry('$key', value)),
              artistName: _artistName(json),
            ),
          ),
    ].take(limit).toList();
    // An empty answer never takes the place of a list, and is asked again.
    if (tracks.isNotEmpty) {
      await _cache.keep(
        _topKey(artistId, limit),
        tracks,
        (top) => top.toJson(),
        topTracksKept,
      );
    }
    return tracks;
  }

  /// The top tracks as last read, and whether that was within a day; null
  /// when none are kept.
  Future<({List<CatalogTopTrack> tracks, bool fresh})?> savedTopTracks(
    String artistId, {
    int limit = topTracksLimit,
  }) async {
    final saved = await _cache.saved(
      _topKey(artistId, limit),
      topTracksTtl,
      CatalogTopTrack.fromJson,
    );
    if (saved == null || saved.items.isEmpty) return null;
    return (tracks: saved.items, fresh: saved.fresh);
  }

  static const topTracksLimit = 50;
  static const topTracksTtl = Duration(days: 1);

  /// How long a list is kept to be shown while a new one is read.
  static const topTracksKept = Duration(days: 90);

  static String? _artistName(Map<String, Object?> json) {
    final artist = json['artist'];
    return artist is Map ? _string(artist['name']) : null;
  }

  @override
  Future<List<CatalogAlbum>> albums(String artistId) => _cache.list(
    'albums:$artistId',
    discographyTtl,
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
  Future<CatalogAlbumDetail?> album(String id) => _cache.one(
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

  /// The label and the credited artists of a release; null when it is gone.
  Future<ReleaseCredits?> credits(String albumId) => _cache.one(
    'credits:$albumId',
    creditsTtl,
    ReleaseCredits.fromJson,
    (credits) => credits.toJson(),
    () async {
      final json = await _api.find('album/$albumId');
      if (json == null) return null;
      return ReleaseCredits(
        label: _string(json['label']),
        artistIds: [
          for (final artist in json['contributors'] as List? ?? const [])
            if (artist is Map) '${artist['id']}',
        ],
      );
    },
  );

  /// A release that is out keeps its label.
  static const creditsTtl = Duration(days: 90);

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
    String? musicBrainzId,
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

  /// Titles too many artists use to tell one from another.
  static final _commonTitle = RegExp(
    '^(live|unplugged|thealbum|remixes|the)?'
    '(greatesthits|bestof|thebestof|collection|thecollection|anthology|'
    r'singles|hits)?\d*$',
  );

  /// The artist called [name], only when it is certain: the one artist of
  /// that name on Deezer, with a release that is in [albumTitles] too. Null
  /// when there is any doubt.
  Future<CatalogArtist?> artistKnownBy(
    String name, {
    required Iterable<String> albumTitles,
  }) async {
    final wanted = normalizeCatalogName(name);
    final owned = {
      for (final title in albumTitles) normalizeCatalogName(title),
    }..removeWhere((title) => title == wanted || _commonTitle.hasMatch(title));
    if (wanted.isEmpty || owned.isEmpty) return null;
    final found = await searchArtists(name, limit: _searchCandidates);
    final candidates = [
      for (final artist in found)
        if (normalizeCatalogName(artist.name) == wanted) artist,
    ];
    if (candidates.length != 1) return null;
    final titles = await albums(candidates.single.id);
    return titles.any(
          (album) => owned.contains(normalizeCatalogName(album.title)),
        )
        ? candidates.single
        : null;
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
        if (artist is Map && artist['id'] != null) 'artistId': '${artist['id']}',
        if (json['nb_tracks'] case final num tracks) 'tracks': tracks.toInt(),
        if (json['genres'] case {
          'data': [{'name': final String genre}, ...],
        })
          'genre': genre,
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
}
