import 'package:dio/dio.dart';
import 'package:optional_features/src/lidarr/models.dart';

/// Client for a Lidarr server's v1 API (Lidarr 1.x to 3.x).
///
/// Every call sends the API key in `X-Api-Key`. Failures become a
/// [LidarrException] whose [LidarrException.statusCode] tells an unreachable
/// server (null), a wrong key (401) and a refused request (400, with Lidarr's
/// validation messages) apart.
class LidarrClient {
  LidarrClient({
    required String baseUrl,
    required String apiKey,
    Object? dio,
    String? userAgent,
  }) : _baseUrl = normalizeBaseUrl(baseUrl),
       _dio =
           dio as Dio? ??
           Dio(
             BaseOptions(
               connectTimeout: _timeout,
               receiveTimeout: _timeout,
               sendTimeout: _timeout,
             ),
           ) {
    // Dio refuses an empty base URL; without an address every call fails in
    // _request before it reaches Dio.
    if (_baseUrl.isNotEmpty) _dio.options.baseUrl = '$_baseUrl/api/v1/';
    _dio.options
      ..headers['X-Api-Key'] = apiKey
      ..headers['Accept'] = 'application/json';
    if (userAgent != null) _dio.options.headers['User-Agent'] = userAgent;
  }

  static const _timeout = Duration(seconds: 20);

  static const monitorAll = 'all';
  static const monitorNone = 'none';
  static const monitorFuture = 'future';

  final String _baseUrl;
  final Dio _dio;

  bool get available => true;

  /// The server root the user meant: adds `https://` when no scheme is
  /// given, and drops a trailing slash or `/api/v1`. A URL base such as
  /// `https://host/lidarr` is kept.
  static String normalizeBaseUrl(String value) {
    var url = value.trim();
    if (url.isEmpty) return url;
    if (!url.contains('://')) url = 'https://$url';
    url = url.replaceFirst(RegExp(r'/+$'), '');
    url = url.replaceFirst(RegExp(r'/api(/v1)?$', caseSensitive: false), '');
    return url.replaceFirst(RegExp(r'/+$'), '');
  }

  // ---- server --------------------------------------------------------------

  /// Checks the address and key. Throws when the server answers but isn't
  /// Lidarr.
  Future<LidarrSystem> status() async {
    final json = await _object('system/status');
    final system = LidarrSystem.fromJson(json);
    final app = system.appName;
    if (app != null && app.toLowerCase() != 'lidarr') {
      throw LidarrException('This server is $app, not Lidarr');
    }
    if (system.version.isEmpty) {
      throw const LidarrException('This server does not look like Lidarr');
    }
    return system;
  }

  Future<List<LidarrRootFolder>> rootFolders() =>
      _list('rootfolder', LidarrRootFolder.fromJson);

  Future<List<LidarrProfile>> qualityProfiles() =>
      _list('qualityprofile', LidarrProfile.fromJson);

  Future<List<LidarrProfile>> metadataProfiles() =>
      _list('metadataprofile', LidarrProfile.fromJson);

  // ---- lookup (MusicBrainz through Lidarr) ---------------------------------

  Future<List<LidarrArtist>> searchArtists(String term) => term.trim().isEmpty
      ? Future.value(const [])
      : _list(
          'artist/lookup',
          LidarrArtist.fromJson,
          query: {'term': term.trim()},
        );

  Future<LidarrArtist?> lookupArtist(String mbid) async => (await _list(
    'artist/lookup',
    LidarrArtist.fromJson,
    query: {'term': 'lidarr:$mbid'},
  )).where((artist) => artist.foreignArtistId == mbid).firstOrNull;

  Future<List<LidarrAlbum>> searchAlbums(String term) => term.trim().isEmpty
      ? Future.value(const [])
      : _list(
          'album/lookup',
          LidarrAlbum.fromJson,
          query: {'term': term.trim()},
        );

  Future<LidarrAlbum?> lookupAlbum(String releaseGroupId) async {
    final found = await _list(
      'album/lookup',
      LidarrAlbum.fromJson,
      query: {'term': 'lidarr:$releaseGroupId'},
    );
    return found
            .where((album) => album.foreignAlbumId == releaseGroupId)
            .firstOrNull ??
        found.firstOrNull;
  }

  // ---- library -------------------------------------------------------------

  Future<List<LidarrArtist>> artists() =>
      _list('artist', LidarrArtist.fromJson);

  Future<LidarrArtist?> artistByMbid(String mbid) async => (await _list(
    'artist',
    LidarrArtist.fromJson,
    query: {'mbId': mbid},
  )).firstOrNull;

  Future<List<LidarrAlbum>> albums({int? artistId, String? foreignAlbumId}) =>
      _list(
        'album',
        LidarrAlbum.fromJson,
        query: {
          if (artistId != null) 'artistId': '$artistId',
          'foreignAlbumId': ?foreignAlbumId,
        },
      );

  /// The album with Lidarr id [id], or null when it is gone.
  Future<LidarrAlbum?> album(int id) async {
    try {
      return LidarrAlbum.fromJson(await _object('album/$id'));
    } on LidarrException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<LidarrAlbum?> albumByReleaseGroup(String releaseGroupId) async =>
      (await albums(foreignAlbumId: releaseGroupId)).firstOrNull;

  /// Adds [artist] with [defaults]. [monitor] picks which existing albums are
  /// monitored ([monitorAll], [monitorFuture] or [monitorNone]), [watch]
  /// whether later ones are (unless told: when any are); with
  /// [search], Lidarr looks for the monitored albums straight away.
  Future<LidarrArtist> addArtist(
    LidarrArtist artist, {
    required LidarrAddDefaults defaults,
    bool search = true,
    String monitor = monitorAll,
    bool? watch,
  }) async {
    final body = {
      ...artist.json,
      ..._placement(defaults),
      'foreignArtistId': artist.foreignArtistId,
      'artistName': artist.name,
      'monitored': true,
      'monitorNewItems': watch ?? monitor != monitorNone ? 'all' : 'none',
      'addOptions': {
        'monitor': monitor,
        'searchForMissingAlbums': search && monitor != monitorNone,
      },
    }..remove('id');
    return LidarrArtist.fromJson(await _send('POST', 'artist', body));
  }

  /// Adds [album] and monitors it. When its artist isn't in Lidarr yet, the
  /// artist is added with no other album monitored; [monitorArtist] decides
  /// whether the artist's future releases are monitored.
  Future<LidarrAlbum> addAlbum(
    LidarrAlbum album, {
    required LidarrAddDefaults defaults,
    bool search = true,
    bool monitorArtist = true,
  }) async {
    final artist = album.artist;
    final artistJson = <String, dynamic>{
      ...?artist?.json,
      if (artist == null || !artist.isAdded) ...{
        ..._placement(defaults),
        'monitored': monitorArtist,
        'monitorNewItems': monitorArtist ? 'all' : 'none',
        'addOptions': {'monitor': 'none', 'searchForMissingAlbums': false},
      },
    };
    final body = {
      ...album.json,
      'foreignAlbumId': album.foreignAlbumId,
      'monitored': true,
      'artist': artistJson,
      'addOptions': {'searchForNewAlbum': search},
    }..remove('id');
    return LidarrAlbum.fromJson(await _send('POST', 'album', body));
  }

  /// Has Lidarr get what [artist], which it already has, releases from now
  /// on, or stops that. Albums it already gets stay as they are.
  Future<void> setArtistWatched(
    LidarrArtist artist, {
    required bool watched,
  }) => _send('PUT', 'artist/${artist.id}', {
    ...artist.json,
    'monitored': watched || artist.monitored,
    'monitorNewItems': watched ? 'all' : 'none',
  });

  Future<void> monitorAlbum(int albumId) =>
      setAlbumsMonitored([albumId], monitored: true);

  /// Sets the monitored flag of [albumIds] to [monitored].
  Future<void> setAlbumsMonitored(
    List<int> albumIds, {
    required bool monitored,
  }) => _send('PUT', 'album/monitor', {
    'albumIds': albumIds,
    'monitored': monitored,
  });

  /// The tracks of album [albumId], with the file each one has, if any.
  Future<List<LidarrTrack>> tracks({required int albumId}) => _list(
    'track',
    LidarrTrack.fromJson,
    query: {'albumId': '$albumId'},
  );

  /// Files in Lidarr's root folders that belong to no album it has.
  Future<List<LidarrTrackFile>> unmappedTrackFiles() => _list(
    'trackfile',
    LidarrTrackFile.fromJson,
    query: {'unmapped': 'true'},
  );

  /// Deletes the file [trackFileId] from disk (or Lidarr's recycle bin). The
  /// album and its monitoring stay as they are; the track becomes missing.
  Future<void> deleteTrackFile(int trackFileId) async {
    await _request<Object?>('DELETE', 'trackfile/$trackFileId');
  }

  /// Has Lidarr look for new files in [folders] and import the ones that
  /// belong to artists it has. Files it already knows are skipped, and no
  /// artist is added.
  Future<void> rescanFolders(List<String> folders) => _send('POST', 'command', {
    'name': 'RescanFolders',
    'folders': folders,
    'filter': 'Known',
    'addNewArtists': false,
  });

  Future<void> searchAlbum(int albumId) => _send('POST', 'command', {
    'name': 'AlbumSearch',
    'albumIds': [albumId],
  });

  Future<void> searchArtist(int artistId) => _send('POST', 'command', {
    'name': 'ArtistSearch',
    'artistId': artistId,
  });

  /// Items downloading or waiting to import, optionally for [artistIds].
  Future<List<LidarrQueueItem>> queue({List<int> artistIds = const []}) async {
    final items = <LidarrQueueItem>[];
    for (var page = 1; page <= 20; page++) {
      final json = await _object(
        'queue',
        query: {
          'page': '$page',
          'pageSize': '200',
          if (artistIds.isNotEmpty) 'artistIds': artistIds.join(','),
        },
      );
      final records = json['records'];
      if (records is! List || records.isEmpty) break;
      items.addAll(
        records.whereType<Map<String, dynamic>>().map(
          LidarrQueueItem.fromJson,
        ),
      );
      final total = (json['totalRecords'] as num?)?.toInt() ?? 0;
      if (items.length >= total) break;
    }
    return items;
  }

  // ---- transport -----------------------------------------------------------

  static Map<String, dynamic> _placement(LidarrAddDefaults defaults) => {
    'rootFolderPath': defaults.rootFolderPath,
    'qualityProfileId': defaults.qualityProfileId,
    'metadataProfileId': defaults.metadataProfileId,
  };

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) decode, {
    Map<String, String> query = const {},
  }) async {
    final data = await _request<Object?>('GET', path, query: query);
    if (data is! List) {
      throw const LidarrException('Lidarr returned an unexpected response');
    }
    return data.whereType<Map<String, dynamic>>().map(decode).toList();
  }

  Future<Map<String, dynamic>> _object(
    String path, {
    Map<String, String> query = const {},
  }) async {
    final data = await _request<Object?>('GET', path, query: query);
    if (data is! Map<String, dynamic>) {
      throw const LidarrException('Lidarr returned an unexpected response');
    }
    return data;
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path,
    Map<String, dynamic> body,
  ) async {
    final data = await _request<Object?>(method, path, body: body);
    return data is Map<String, dynamic> ? data : const {};
  }

  Future<T?> _request<T>(
    String method,
    String path, {
    Map<String, String> query = const {},
    Object? body,
  }) async {
    if (_baseUrl.isEmpty) {
      throw const LidarrException('No Lidarr address is set');
    }
    try {
      final response = await _dio.request<T>(
        path,
        queryParameters: query,
        data: body,
        options: Options(method: method, contentType: Headers.jsonContentType),
      );
      return response.data;
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  static LidarrException _failure(DioException error) {
    final response = error.response;
    final status = response?.statusCode;
    if (response == null || status == null) {
      return LidarrException(
        switch (error.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.sendTimeout => 'Lidarr did not answer in time',
          DioExceptionType.badCertificate =>
            "Lidarr's certificate is not trusted",
          _ => "Can't reach Lidarr. Check the address.",
        },
      );
    }
    if (status == 401 || status == 403) {
      return LidarrException(
        'Lidarr refused the API key',
        statusCode: status,
      );
    }
    final messages = _messages(response.data);
    return LidarrException(
      messages.isEmpty ? 'Lidarr answered $status' : messages.join('\n'),
      statusCode: status,
    );
  }

  static List<String> _messages(Object? data) => switch (data) {
    final List<Object?> list => [
      for (final item in list)
        if (item is Map && item['errorMessage'] is String)
          item['errorMessage'] as String,
    ],
    {'message': final String message} => [message],
    _ => const [],
  };
}
