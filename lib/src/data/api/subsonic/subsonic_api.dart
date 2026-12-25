import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/network/server_location.dart';
import 'package:jplayer/src/data/backend/media_server_exception.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/data/dto/subsonic/subsonic_dto.dart';

class SubsonicApi {
  SubsonicApi(this._dio, {required String baseUrl, this.credentials})
    : _baseUrl = baseUrl;

  static const apiVersion = '1.16.1';
  static const clientId = AppIdentity.name;
  static const allMusicFolderId = 'all-music';

  final Dio _dio;
  final String _baseUrl;
  final SubsonicCredentials? credentials;

  static Map<String, dynamic>? envelopeOf(Object? data) {
    var body = data;
    if (body is String) {
      try {
        body = jsonDecode(body);
      } on FormatException {
        return null;
      }
    }
    if (body is! Map) return null;
    final envelope = body[SubsonicEnvelopeDTO.key];
    return envelope is Map ? Map<String, dynamic>.from(envelope) : null;
  }

  Uri uri(String method, [Map<String, Object?> params = const {}]) =>
      resolve(location(method, params));

  Uri resolve(Uri location) => joinServerLocation(_baseUrl, location);

  Uri location(String method, [Map<String, Object?> params = const {}]) {
    final query = <String, dynamic>{
      ...?credentials?.queryParameters,
      'v': apiVersion,
      'c': clientId,
      'f': 'json',
    };
    for (final entry in params.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (entry.key == 'musicFolderId' && value == allMusicFolderId) continue;
      if (value is Iterable) {
        final values = [for (final item in value) '$item'];
        if (values.isNotEmpty) query[entry.key] = values;
      } else {
        query[entry.key] = '$value';
      }
    }
    return Uri(path: 'rest/$method', queryParameters: query);
  }

  Future<Map<String, dynamic>> call(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    final response = await _dio.getUri<Object?>(
      uri(method, params),
      options: Options(responseType: ResponseType.json),
    );
    return envelopeOf(response.data) ?? const {};
  }

  /// Like [call], for a change that must not get lost: an answer that isn't
  /// the server's own (a proxy's error page, a Wi-Fi login page) is an error.
  Future<Map<String, dynamic>> _command(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    final response = await _dio.getUri<Object?>(
      uri(method, params),
      options: Options(responseType: ResponseType.json),
    );
    final envelope = envelopeOf(response.data);
    if (envelope == null) {
      throw const MediaServerException(MediaServerErrorKind.unavailable);
    }
    return envelope;
  }

  /// Like [_command], with the parameters in the body (the `formPost`
  /// extension), for more of them than fit in an address.
  Future<Map<String, dynamic>> _post(
    String method,
    Map<String, Object?> params,
  ) async {
    final query = location(method, params).queryParametersAll;
    final data = Uri(queryParameters: query).query;
    final options = Options(
      responseType: ResponseType.json,
      contentType: Headers.formUrlEncodedContentType,
    );
    var target = resolve(Uri(path: 'rest/$method'));
    for (var redirects = 0; ; redirects++) {
      try {
        final response = await _dio.postUri<Object?>(
          target,
          data: data,
          options: options,
        );
        final envelope = envelopeOf(response.data);
        if (envelope == null) {
          throw const MediaServerException(MediaServerErrorKind.unavailable);
        }
        return envelope;
      } on DioException catch (error) {
        // Redirects are only followed for addresses, not for bodies: an
        // http:// server behind a proxy that wants https:// is common.
        final next = _redirectOf(error, target);
        if (next == null || redirects >= 3) rethrow;
        target = next;
      }
    }
  }

  /// Where [error] sends a request to [from]; null when it isn't a redirect
  /// or leads to another host, which must not get the login.
  static Uri? _redirectOf(DioException error, Uri from) {
    final status = error.response?.statusCode;
    if (!const {301, 302, 307, 308}.contains(status)) return null;
    final location = Uri.tryParse(
      error.response?.headers.value('location') ?? '',
    );
    if (location == null) return null;
    final next = from.resolveUri(location);
    final sameHost = next.host == from.host;
    final downgraded = from.isScheme('https') && !next.isScheme('https');
    return sameHost && !downgraded && next != from ? next : null;
  }

  /// Makes [songId] the whole contents of a playlist, in one request.
  Future<void> replacePlaylist(String playlistId, List<String> songId) =>
      _post('createPlaylist', {'playlistId': playlistId, 'songId': songId});

  /// Saves what is playing, for other devices. [device] stands in for the
  /// app's name: the server repeats it to them as `changedBy`.
  Future<void> savePlayQueue({
    required List<String> id,
    required String current,
    required Duration position,
    required String device,
    required bool inBody,
  }) async {
    final params = {
      'c': device,
      'id': id,
      'current': current,
      'position': position.inMilliseconds,
    };
    if (inBody) {
      await _post('savePlayQueue', params);
    } else {
      await _command('savePlayQueue', params);
    }
  }

  /// The `playQueue` section; empty when nothing was saved yet.
  Future<Map<String, dynamic>> getPlayQueue() async =>
      _section(await call('getPlayQueue'), 'playQueue');

  Map<String, dynamic> _section(Map<String, dynamic> body, String key) {
    final section = body[key];
    return section is Map ? Map<String, dynamic>.from(section) : const {};
  }

  Future<SubsonicEnvelopeDTO> ping() async =>
      SubsonicEnvelopeDTO.fromJson(await call('ping'));

  Future<List<SubsonicExtensionDTO>> getOpenSubsonicExtensions() async =>
      SubsonicExtensionsDTO.fromJson(
        await call('getOpenSubsonicExtensions'),
      ).openSubsonicExtensions;

  Future<List<SubsonicMusicFolderDTO>> getMusicFolders() async =>
      SubsonicMusicFoldersDTO.fromJson(
        _section(await call('getMusicFolders'), 'musicFolders'),
      ).musicFolder;

  Future<List<SubsonicArtistDTO>> getArtists({String? musicFolderId}) async {
    final body = await call('getArtists', {'musicFolderId': musicFolderId});
    final indexes = SubsonicArtistsDTO.fromJson(_section(body, 'artists'));
    return [for (final index in indexes.index) ...index.artist];
  }

  Future<SubsonicArtistDTO> getArtist(String id) async =>
      SubsonicArtistDTO.fromJson(
        _section(await call('getArtist', {'id': id}), 'artist'),
      );

  Future<SubsonicArtistInfoDTO> getArtistInfo2(
    String id, {
    int count = 0,
  }) async => SubsonicArtistInfoDTO.fromJson(
    _section(
      await call('getArtistInfo2', {'id': id, 'count': count}),
      'artistInfo2',
    ),
  );

  Future<SubsonicAlbumInfoDTO> getAlbumInfo2(String id) async =>
      SubsonicAlbumInfoDTO.fromJson(
        _section(await call('getAlbumInfo2', {'id': id}), 'albumInfo'),
      );

  Future<SubsonicAlbumDTO> getAlbum(String id) async =>
      SubsonicAlbumDTO.fromJson(
        _section(await call('getAlbum', {'id': id}), 'album'),
      );

  Future<SubsonicChildDTO> getSong(String id) async =>
      SubsonicChildDTO.fromJson(
        _section(await call('getSong', {'id': id}), 'song'),
      );

  Future<List<SubsonicGenreDTO>> getGenres() async =>
      SubsonicGenresDTO.fromJson(
        _section(await call('getGenres'), 'genres'),
      ).genre;

  Future<List<SubsonicAlbumDTO>> getAlbumList2({
    required String type,
    int size = 10,
    int offset = 0,
    String? genre,
    String? musicFolderId,
    int? fromYear,
    int? toYear,
  }) async {
    final body = await call('getAlbumList2', {
      'type': type,
      'size': size,
      'offset': offset,
      'genre': genre,
      'musicFolderId': musicFolderId,
      'fromYear': fromYear,
      'toYear': toYear,
    });
    return SubsonicAlbumListDTO.fromJson(_section(body, 'albumList2')).album;
  }

  Future<List<SubsonicChildDTO>> getRandomSongs({
    int size = 10,
    String? genre,
    String? musicFolderId,
  }) async {
    final body = await call('getRandomSongs', {
      'size': size,
      'genre': genre,
      'musicFolderId': musicFolderId,
    });
    return SubsonicSongListDTO.fromJson(_section(body, 'randomSongs')).song;
  }

  Future<List<SubsonicChildDTO>> getSongsByGenre({
    required String genre,
    int count = 10,
    int offset = 0,
    String? musicFolderId,
  }) async {
    final body = await call('getSongsByGenre', {
      'genre': genre,
      'count': count,
      'offset': offset,
      'musicFolderId': musicFolderId,
    });
    return SubsonicSongListDTO.fromJson(_section(body, 'songsByGenre')).song;
  }

  Future<List<SubsonicChildDTO>> getTopSongs({
    required String artist,
    String? id,
    int count = 50,
  }) async {
    final body = await call('getTopSongs', {
      'artist': artist,
      'id': id,
      'count': count,
    });
    return SubsonicSongListDTO.fromJson(_section(body, 'topSongs')).song;
  }

  Future<List<SubsonicChildDTO>> getSimilarSongs({
    required String id,
    int count = 50,
  }) async {
    final body = await call('getSimilarSongs', {'id': id, 'count': count});
    return SubsonicSongListDTO.fromJson(_section(body, 'similarSongs')).song;
  }

  Future<SubsonicItemSetDTO> getStarred2({String? musicFolderId}) async =>
      SubsonicItemSetDTO.fromJson(
        _section(
          await call('getStarred2', {'musicFolderId': musicFolderId}),
          'starred2',
        ),
      );

  Future<SubsonicItemSetDTO> search3({
    required String query,
    int artistCount = 0,
    int artistOffset = 0,
    int albumCount = 0,
    int albumOffset = 0,
    int songCount = 0,
    int songOffset = 0,
    String? musicFolderId,
  }) async {
    final body = await call('search3', {
      'query': query,
      'artistCount': artistCount,
      'artistOffset': artistOffset,
      'albumCount': albumCount,
      'albumOffset': albumOffset,
      'songCount': songCount,
      'songOffset': songOffset,
      'musicFolderId': musicFolderId,
    });
    return SubsonicItemSetDTO.fromJson(_section(body, 'searchResult3'));
  }

  Future<List<SubsonicPlaylistDTO>> getPlaylists() async =>
      SubsonicPlaylistsDTO.fromJson(
        _section(await call('getPlaylists'), 'playlists'),
      ).playlist;

  Future<SubsonicPlaylistDTO> getPlaylist(String id) async =>
      SubsonicPlaylistDTO.fromJson(
        _section(await call('getPlaylist', {'id': id}), 'playlist'),
      );

  Future<SubsonicPlaylistDTO?> createPlaylist({
    String? name,
    String? playlistId,
    List<String> songId = const [],
  }) async {
    final body = await _command('createPlaylist', {
      'name': name,
      'playlistId': playlistId,
      'songId': songId,
    });
    final playlist = body['playlist'];
    if (playlist is! Map) return null;
    return SubsonicPlaylistDTO.fromJson(Map<String, dynamic>.from(playlist));
  }

  Future<void> updatePlaylist({
    required String playlistId,
    String? name,
    bool? public,
    List<String> songIdToAdd = const [],
    List<int> songIndexToRemove = const [],
  }) => _command('updatePlaylist', {
    'playlistId': playlistId,
    'name': name,
    'public': public,
    'songIdToAdd': songIdToAdd,
    'songIndexToRemove': songIndexToRemove,
  });

  Future<void> deletePlaylist(String id) => call('deletePlaylist', {'id': id});

  Future<void> star(String id) => _command('star', {'id': id});

  Future<void> unstar(String id) => _command('unstar', {'id': id});

  /// The `user` section of `getUser` for [username] (roles such as
  /// `adminRole`).
  Future<Map<String, dynamic>> getUser(String username) async =>
      _section(await call('getUser', {'username': username}), 'user');

  /// Asks the server to rescan its music folders (admins only).
  Future<void> startScan() => call('startScan');

  Future<void> setRating(String id, int rating) =>
      _command('setRating', {'id': id, 'rating': rating});

  Future<void> scrobble({
    required String id,
    required bool submission,
    DateTime? time,
  }) => call('scrobble', {
    'id': id,
    'submission': submission,
    'time': time?.toUtc().millisecondsSinceEpoch,
  });

  Future<void> reportPlayback({
    required String mediaId,
    required String state,
    Duration? position,
    bool ignoreScrobble = false,
  }) => call('reportPlayback', {
    'mediaId': mediaId,
    'mediaType': 'song',
    'state': state,
    'positionMs': position?.inMilliseconds,
    'ignoreScrobble': ignoreScrobble ? true : null,
  });

  Future<SubsonicLyricsListDTO> getLyricsBySongId(String id) async =>
      SubsonicLyricsListDTO.fromJson(
        _section(await call('getLyricsBySongId', {'id': id}), 'lyricsList'),
      );

  Uri streamLocation(
    String id, {
    String? format,
    int? maxBitRate,
    bool estimateContentLength = true,
  }) => location('stream', {
    'id': id,
    'format': format,
    'maxBitRate': maxBitRate,
    'estimateContentLength': estimateContentLength,
  });

  Uri coverArtUri(String id, {int? size}) =>
      uri('getCoverArt', {'id': id, 'size': size});
}
