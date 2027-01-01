import 'package:optional_features/src/catalog/cache.dart';
import 'package:optional_features/src/catalog/cached.dart';
import 'package:optional_features/src/catalog/deezer/deezer_api.dart';
import 'package:optional_features/src/catalog/deezer/deezer_source.dart';
import 'package:optional_features/src/catalog/models.dart';
import 'package:optional_features/src/catalog/musicbrainz/musicbrainz_api.dart';
import 'package:optional_features/src/catalog/source.dart';

/// Catalogue backed by MusicBrainz, with Deezer for what MusicBrainz lacks.
///
/// MusicBrainz keeps artists who share a name apart, so discographies never
/// mix, and its ids are the ones Lidarr uses. It has no artist photos, related
/// artists or previews, and its album search ranks poorly, so those come from
/// [deezer]: photos and related artists through the Deezer link on the
/// MusicBrainz artist, previews through the release's barcode, and album
/// search results stay Deezer albums.
///
/// Related artists found on Deezer get ids of the form `deezer:<id>`; every
/// method resolves such an id to its MusicBrainz artist first.
class MusicBrainzCatalogSource implements CatalogSource {
  MusicBrainzCatalogSource({
    MusicBrainzApi? api,
    DeezerCatalogSource? deezer,
    CatalogCacheStore? cache,
    String? userAgent,
    DateTime Function()? clock,
  }) : _api = api ?? MusicBrainzApi(userAgent: userAgent),
       deezer =
           deezer ??
           DeezerCatalogSource(
             cache: cache,
             userAgent: userAgent,
             clock: clock,
           ),
       _cache = CatalogCacheAccess(sourceId, cache, clock: clock);

  static const sourceId = 'musicbrainz';
  static const deezerPrefix = 'deezer:';

  static const searchTtl = Duration(days: 1);
  static const detailTtl = Duration(days: 7);
  static const noMatchTtl = Duration(days: 1);

  /// How many search results [findArtist] considers.
  static const _searchCandidates = 10;

  /// How many same-name artists [findArtist] compares discographies of.
  static const _comparedCandidates = 3;

  /// How many barcodes are tried on Deezer to find an album's previews.
  static const _triedBarcodes = 4;

  static const _brand = CatalogBrand(
    name: 'MusicBrainz',
    color: 0xFFBA478F,
    logoSvg: '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M11 2 2 7v10l9 5z"/>
<path d="M13 2v20l9-5V7z" opacity=".6"/></svg>''',
    description:
        'Artists and albums that are not on your server come from '
        'MusicBrainz, with photos, related artists and album search from '
        'Deezer. Your search text is sent to both.',
  );

  final MusicBrainzApi _api;
  final CatalogCacheAccess _cache;

  /// The Deezer catalogue used for photos, related artists, album search and
  /// previews. Album search results belong to it.
  final DeezerCatalogSource deezer;

  @override
  String get id => sourceId;

  @override
  CatalogBrand get brand => _brand;

  // ---- search --------------------------------------------------------------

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
        final page = await _api.get('artist', {
          'query': luceneEscape(term),
          'limit': '$limit',
        });
        final found = _list(page, 'artists').map(_artist).toList();
        if (found.isNotEmpty) return found;
        // MusicBrainz does not tolerate typos by default; fall back to
        // Deezer's fuzzy artist search so misspelled names still find the
        // artist (and resolve through `deezer:<id>` when opened).
        try {
          final fallback = await deezer.searchArtists(term, limit: limit);
          return [
            for (final artist in fallback)
              CatalogArtist(
                source: sourceId,
                id: '$deezerPrefix${artist.id}',
                name: artist.name,
                pictureUrl: artist.pictureUrl,
                fans: artist.fans,
                url: artist.url,
              ),
          ];
        } on Object {
          return const [];
        }
      },
    );
  }

  /// MusicBrainz ranks album titles without regard to popularity, so a search
  /// for "nirvana nevermind" lists tributes first; Deezer's ranking is used.
  @override
  Future<List<CatalogAlbum>> searchAlbums(String query, {int limit = 20}) =>
      deezer.searchAlbums(query, limit: limit);

  // ---- artists -------------------------------------------------------------

  @override
  Future<CatalogArtist?> artist(String id) async {
    final mbid = await _resolveArtist(id);
    if (mbid == null) return null;
    return _cache.one(
      'artist:$mbid',
      detailTtl,
      CatalogArtist.fromJson,
      (artist) => artist.toJson(),
      () async {
        final json = await _api.find('artist/$mbid', {'inc': 'url-rels'});
        if (json == null) return null;
        final deezerId = deezerArtistId(json);
        final extras = deezerId == null ? null : await _deezerArtist(deezerId);
        return _artist(json, extras: extras, deezerId: deezerId);
      },
    );
  }

  @override
  Future<List<CatalogArtist>> relatedArtists(
    String artistId, {
    int limit = 20,
  }) async {
    final found = await artist(artistId);
    final deezerId = found?.additionalData['deezerId'];
    if (deezerId is! String) return const [];
    final related = await deezer.relatedArtists(deezerId, limit: limit);
    return [
      for (final artist in related)
        CatalogArtist(
          source: sourceId,
          id: '$deezerPrefix${artist.id}',
          name: artist.name,
          pictureUrl: artist.pictureUrl,
          fans: artist.fans,
          url: artist.url,
        ),
    ];
  }

  @override
  Future<List<CatalogAlbum>> albums(String artistId) async {
    final mbid = await _resolveArtist(artistId);
    if (mbid == null) return const [];
    return _cache.list(
      'albums:$mbid',
      detailTtl,
      CatalogAlbum.fromJson,
      (album) => album.toJson(),
      () async {
        final groups = await _api.browse(
          'release-group',
          'release-groups',
          query: {
            'artist': mbid,
            'release-group-status': 'website-default',
            'inc': 'artist-credits',
          },
        );
        return groups.map(_album).toList();
      },
    );
  }

  /// Finds the MusicBrainz artist for a library artist.
  ///
  /// A [musicBrainzId] from the server is used as is. Otherwise only artists
  /// whose normalised name equals [name] are candidates: one wins outright;
  /// among several, the one sharing the most album titles with [albumTitles]
  /// wins, then the best search score. Returns `null` rather than guess when
  /// no name matches.
  @override
  Future<CatalogArtist?> findArtist(
    String name, {
    Iterable<String> albumTitles = const [],
    String? musicBrainzId,
  }) async {
    if (musicBrainzId != null && isMusicBrainzId(musicBrainzId)) {
      final known = await artist(musicBrainzId);
      if (known != null) return known;
    }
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
    if (owned.isEmpty) return candidates.first;

    CatalogArtist? best;
    var bestOverlap = 0;
    for (final candidate in candidates.take(_comparedCandidates)) {
      final titles = (await albums(
        candidate.id,
      )).map((album) => normalizeCatalogName(album.title)).toSet();
      final overlap = titles.intersection(owned).length;
      if (overlap > bestOverlap) {
        best = candidate;
        bestOverlap = overlap;
      }
    }
    return best ?? candidates.first;
  }

  // ---- albums --------------------------------------------------------------

  /// The release group [id] with the track list of its most typical release:
  /// official, the fewest discs, digital first, then the earliest.
  @override
  Future<CatalogAlbumDetail?> album(String id) => _cache.one(
    'album:$id',
    detailTtl,
    CatalogAlbumDetail.fromJson,
    (detail) => detail.toJson(),
    () async {
      final group = await _api.find('release-group/$id', {
        'inc': 'artist-credits',
      });
      if (group == null) return null;
      var releases = _list(
        await _api.get('release', {
          'release-group': id,
          'status': 'official',
          'inc': 'media',
          'limit': '100',
        }),
        'releases',
      ).toList();
      if (releases.isEmpty) {
        releases = _list(
          await _api.get('release', {
            'release-group': id,
            'inc': 'media',
            'limit': '100',
          }),
          'releases',
        ).toList();
      }
      final chosen = pickRelease(releases);
      if (chosen == null) {
        return CatalogAlbumDetail(album: _album(group), tracks: const []);
      }
      final release = await _api.get('release/${chosen['id']}', {
        'inc': 'recordings artist-credits labels isrcs url-rels',
      });
      return _releaseDetail(
        group,
        release,
        otherBarcodes: [
          for (final other in pickOrder(releases)) ?_string(other['barcode']),
        ],
      );
    },
  );

  /// The album of one exact release, [releaseId], with that release's track
  /// list: what a music file tagged with "MusicBrainz Album Id" belongs to.
  /// The album is still its release group, so it opens and requests as one.
  Future<CatalogAlbumDetail?> albumOfRelease(String releaseId) => _cache.one(
    'album-of-release:$releaseId',
    detailTtl,
    CatalogAlbumDetail.fromJson,
    (detail) => detail.toJson(),
    () async {
      final release = await _api.find('release/$releaseId', {
        'inc': 'release-groups recordings artist-credits labels isrcs url-rels',
      });
      if (release == null) return null;
      final linked = release['release-group'];
      if (linked is! Map) return null;
      final group = _object(linked);
      // The release group inside a release may come without its credits.
      if (group['artist-credit'] == null) {
        group['artist-credit'] = release['artist-credit'];
      }
      return _releaseDetail(group, release);
    },
  );

  Future<CatalogAlbumDetail> _releaseDetail(
    Map<String, Object?> group,
    Map<String, Object?> release, {
    Iterable<String> otherBarcodes = const [],
  }) async {
    final barcode = _string(release['barcode']);
    final previews = await _deezerTracks(
      release,
      barcodes: {?barcode, ...otherBarcodes}.take(_triedBarcodes),
      artist: creditedName(group),
      title: _string(group['title']),
      trackCount: _list(release, 'media').fold<int>(
        0,
        (sum, medium) => sum + ((medium['track-count'] as num?)?.toInt() ?? 0),
      ),
    );
    final tracks = _tracks(release, previews);
    return CatalogAlbumDetail(
      album: _album(
        group,
        upc: barcode,
        extra: {
          'tracks': tracks.length,
          'label': ?_label(release),
          'releaseId': ?_string(release['id']),
        },
      ),
      tracks: tracks,
    );
  }

  /// Previews are Deezer's; a track with one has a `deezer:<id>` id.
  @override
  Future<Uri?> previewUrl(String trackId) async {
    if (!trackId.startsWith(deezerPrefix)) return null;
    return deezer.previewUrl(trackId.substring(deezerPrefix.length));
  }

  /// The release to show for a release group: official, the fewest discs,
  /// digital media first (it matches streaming track lists), then earliest.
  static Map<String, Object?>? pickRelease(
    List<Map<String, Object?>> releases,
  ) {
    final ordered = pickOrder(releases);
    return ordered.isEmpty ? null : ordered.first;
  }

  /// [releases] in the order [pickRelease] prefers them.
  static List<Map<String, Object?>> pickOrder(
    List<Map<String, Object?>> releases,
  ) {
    int discs(Map<String, Object?> release) {
      final media = release['media'];
      return media is List && media.isNotEmpty ? media.length : 99;
    }

    bool digital(Map<String, Object?> release) {
      final media = release['media'];
      return media is List &&
          media.isNotEmpty &&
          media.every((m) => m is Map && m['format'] == 'Digital Media');
    }

    final sorted = [...releases]
      ..sort((a, b) {
        final official =
            (a['status'] == 'Official' ? 0 : 1) -
            (b['status'] == 'Official' ? 0 : 1);
        if (official != 0) return official;
        final byDiscs = discs(a) - discs(b);
        if (byDiscs != 0) return byDiscs;
        final byDigital = (digital(a) ? 0 : 1) - (digital(b) ? 0 : 1);
        if (byDigital != 0) return byDigital;
        final left = _string(a['date']) ?? '9999';
        final right = _string(b['date']) ?? '9999';
        return left.compareTo(right);
      });
    return sorted;
  }

  // ---- Deezer extras -------------------------------------------------------

  Future<CatalogArtist?> _deezerArtist(String deezerId) async {
    try {
      return await deezer.artist(deezerId);
    } on CatalogException {
      return null;
    }
  }

  /// Deezer's tracks for [release], found through its Deezer link, then one
  /// of the [barcodes] of its release group, then a Deezer search for
  /// [artist] and [title]; empty when Deezer doesn't have it.
  Future<List<CatalogTrack>> _deezerTracks(
    Map<String, Object?> release, {
    required Iterable<String> barcodes,
    required String? artist,
    required String? title,
    required int trackCount,
  }) async {
    try {
      var albumId = deezerAlbumId(release);
      for (final barcode in barcodes) {
        if (albumId != null) break;
        final found = await deezer.api.find('album/upc:$barcode');
        if (found?['id'] case final Object id) albumId = '$id';
      }
      if (albumId == null && artist != null && title != null) {
        albumId = _closestAlbum(
          await deezer.searchAlbums('$artist $title', limit: 10),
          artist: artist,
          title: title,
          trackCount: trackCount,
        )?.id;
      }
      if (albumId == null) return const [];
      return (await deezer.album(albumId))?.tracks ?? const [];
    } on DeezerApiException {
      return const [];
    }
  }

  /// The search hit by [artist] whose title, without bracketed edition notes,
  /// is [title]; one with [trackCount] tracks first.
  static CatalogAlbum? _closestAlbum(
    List<CatalogAlbum> found, {
    required String artist,
    required String title,
    required int trackCount,
  }) {
    String bare(String value) => normalizeCatalogName(
      value.replaceAll(RegExp(r'\s*[\(\[][^\)\]]*[\)\]]'), ''),
    );
    final wantedTitle = bare(title);
    final wantedArtist = normalizeCatalogName(artist);
    final same = [
      for (final album in found)
        if (bare(album.title) == wantedTitle &&
            normalizeCatalogName(album.artistName ?? '') == wantedArtist)
          album,
    ];
    return same
            .where((album) => album.additionalData['tracks'] == trackCount)
            .firstOrNull ??
        same.firstOrNull;
  }

  /// Resolves an artist id: a MusicBrainz id is returned as is, a
  /// `deezer:<id>` one through MusicBrainz's link to that Deezer page, then
  /// by the Deezer artist's name.
  Future<String?> _resolveArtist(String id) async {
    if (!id.startsWith(deezerPrefix)) return id;
    final deezerId = id.substring(deezerPrefix.length);
    return _cache.text(
      'deezer-artist:$deezerId',
      detailTtl,
      missTtl: noMatchTtl,
      () async {
        final extras = await _deezerArtist(deezerId);
        final url = await _api.find('url', {
          'resource': 'https://www.deezer.com/artist/$deezerId',
          'inc': 'artist-rels',
        });
        final linked = [
          for (final relation in _list(url ?? const {}, 'relations'))
            if (relation['artist'] case final Map<Object?, Object?> artist)
              _object(artist),
        ];
        if (linked.length == 1) return '${linked.single['id']}';
        if (extras == null) return null;
        final wanted = normalizeCatalogName(extras.name);
        for (final artist in linked) {
          if (normalizeCatalogName('${artist['name']}') == wanted) {
            return '${artist['id']}';
          }
        }
        if (linked.isNotEmpty) return '${linked.first['id']}';
        return (await findArtist(extras.name))?.id;
      },
    );
  }

  // ---- mapping -------------------------------------------------------------

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  static bool isMusicBrainzId(String value) => _uuid.hasMatch(value.trim());

  static final _deezerArtistUrl = RegExp(
    r'deezer\.com/(?:[a-z]{2}(?:-[a-z]{2})?/)?artist/(\d+)',
  );
  static final _deezerAlbumUrl = RegExp(
    r'deezer\.com/(?:[a-z]{2}(?:-[a-z]{2})?/)?album/(\d+)',
  );

  /// The Deezer id in an entity's url relations, if it has one.
  static String? deezerArtistId(Map<String, Object?> json) =>
      _linked(json, _deezerArtistUrl);

  static String? deezerAlbumId(Map<String, Object?> json) =>
      _linked(json, _deezerAlbumUrl);

  static String? _linked(Map<String, Object?> json, RegExp pattern) {
    for (final relation in _list(json, 'relations')) {
      final url = relation['url'];
      final resource = url is Map ? _string(url['resource']) : null;
      final match = resource == null ? null : pattern.firstMatch(resource);
      if (match != null) return match[1];
    }
    return null;
  }

  static CatalogArtist _artist(
    Map<String, Object?> json, {
    CatalogArtist? extras,
    String? deezerId,
  }) {
    final id = '${json['id']}';
    return CatalogArtist(
      source: sourceId,
      id: id,
      name: _string(json['name']) ?? 'Unknown artist',
      pictureUrl: extras?.pictureUrl,
      fans: extras?.fans ?? 0,
      url: Uri.parse('https://musicbrainz.org/artist/$id'),
      additionalData: {
        'disambiguation': ?_string(json['disambiguation']),
        'type': ?_string(json['type']),
        'country': ?_string(json['country']),
        'deezerId': ?deezerId,
      },
    );
  }

  static CatalogAlbum _album(
    Map<String, Object?> json, {
    String? upc,
    Map<String, Object?> extra = const {},
  }) {
    final id = '${json['id']}';
    return CatalogAlbum(
      source: sourceId,
      id: id,
      title: _string(json['title']) ?? 'Unknown album',
      releaseType: releaseTypeOf(
        _string(json['primary-type']),
        [
          for (final type in json['secondary-types'] as List<Object?>? ?? [])
            if (type is String) type,
        ],
      ),
      coverUrl: 'https://coverartarchive.org/release-group/$id/front-500',
      releaseDate: parseDate(_string(json['first-release-date'])),
      artistName: creditedName(json),
      upc: upc,
      url: Uri.parse('https://musicbrainz.org/release-group/$id'),
      additionalData: {
        'disambiguation': ?_string(json['disambiguation']),
        ...extra,
      },
    );
  }

  static List<CatalogTrack> _tracks(
    Map<String, Object?> release,
    List<CatalogTrack> previews,
  ) {
    final media = _list(release, 'media').toList();
    final tracks = <CatalogTrack>[];
    for (final (index, medium) in media.indexed) {
      final disc = (medium['position'] as num?)?.toInt() ?? index + 1;
      for (final track in _list(medium, 'tracks')) {
        final recording = track['recording'];
        final rec = recording is Map ? _object(recording) : <String, Object?>{};
        final isrcs = rec['isrcs'];
        tracks.add(
          CatalogTrack(
            source: sourceId,
            id: '${rec['id'] ?? track['id']}',
            title:
                _string(track['title']) ??
                _string(rec['title']) ??
                'Unknown track',
            duration: Duration(
              milliseconds:
                  ((track['length'] ?? rec['length']) as num?)?.toInt() ?? 0,
            ),
            artistName: creditedName(track) ?? creditedName(rec),
            trackNumber: (track['position'] as num?)?.toInt(),
            discNumber: disc,
            isrc: isrcs is List && isrcs.isNotEmpty ? '${isrcs.first}' : null,
          ),
        );
      }
    }
    return matchPreviews(tracks, previews);
  }

  /// Gives each track the Deezer preview of the same track: by ISRC, then
  /// by disc and position when the two lists are as long, then by title.
  static List<CatalogTrack> matchPreviews(
    List<CatalogTrack> tracks,
    List<CatalogTrack> previews,
  ) {
    if (previews.isEmpty) return tracks;
    final byIsrc = {
      for (final preview in previews)
        if (preview.isrc case final isrc?) isrc.toUpperCase(): preview,
    };
    final byPosition = tracks.length == previews.length
        ? {
            for (final preview in previews)
              '${preview.discNumber ?? 1}/${preview.trackNumber}': preview,
          }
        : const <String, CatalogTrack>{};
    final byTitle = {
      for (final preview in previews)
        normalizeCatalogName(preview.title): preview,
    };
    return [
      for (final track in tracks)
        switch (byIsrc[track.isrc?.toUpperCase()] ??
            byPosition['${track.discNumber ?? 1}/${track.trackNumber}'] ??
            byTitle[normalizeCatalogName(track.title)]) {
          final preview? when preview.hasPreview => CatalogTrack(
            source: track.source,
            id: '$deezerPrefix${preview.id}',
            title: track.title,
            duration: track.duration,
            artistName: track.artistName,
            trackNumber: track.trackNumber,
            discNumber: track.discNumber,
            isrc: track.isrc,
            hasPreview: true,
            additionalData: {'recordingId': track.id},
          ),
          _ => track,
        },
    ];
  }

  /// "Album" + ["Live"] is a live album; any other secondary type than
  /// Compilation, Soundtrack, Mixtape/Street or Demo makes it "other".
  static CatalogReleaseType releaseTypeOf(
    String? primary,
    List<String> secondary,
  ) {
    if (secondary.contains('Live')) return CatalogReleaseType.live;
    if (secondary.contains('Compilation')) {
      return CatalogReleaseType.compilation;
    }
    const plain = {'Soundtrack', 'Mixtape/Street', 'Demo'};
    if (secondary.any((type) => !plain.contains(type))) {
      return CatalogReleaseType.other;
    }
    return switch (primary) {
      'Album' => CatalogReleaseType.album,
      'EP' => CatalogReleaseType.ep,
      'Single' => CatalogReleaseType.single,
      null => CatalogReleaseType.album,
      _ => CatalogReleaseType.other,
    };
  }

  /// MusicBrainz dates may be a year or a month only.
  static DateTime? parseDate(String? value) {
    if (value == null) return null;
    final parts = value.split('-');
    final year = int.tryParse(parts.first);
    if (year == null) return null;
    final month = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
    final day = parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1;
    return DateTime(year, month, day);
  }

  /// The credit as printed: "Simon & Garfunkel", "A feat. B".
  static String? creditedName(Map<String, Object?> json) {
    final credits = json['artist-credit'];
    if (credits is! List || credits.isEmpty) return null;
    final name = [
      for (final credit in credits.whereType<Map<Object?, Object?>>())
        '${credit['name'] ?? ''}${credit['joinphrase'] ?? ''}',
    ].join();
    return _string(name);
  }

  static String? _label(Map<String, Object?> release) {
    for (final info in _list(release, 'label-info')) {
      final label = info['label'];
      if (label is Map) {
        if (_string(label['name']) case final name?) return name;
      }
    }
    return null;
  }

  /// [term] with Lucene's special characters escaped, so "AC/DC" or
  /// "Sunn O)))" search as typed.
  static String luceneEscape(String term) => term.replaceAllMapped(
    RegExp(r'[+\-&|!(){}\[\]^"~*?:\\/]'),
    (match) => '\\${match[0]}',
  );

  static Iterable<Map<String, Object?>> _list(
    Map<String, Object?> json,
    String field,
  ) {
    final data = json[field];
    if (data is! List) return const [];
    return data.whereType<Map<Object?, Object?>>().map(_object);
  }

  static String? _string(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

Map<String, Object?> _object(Map<Object?, Object?> value) =>
    value.map((key, value) => MapEntry('$key', value));
