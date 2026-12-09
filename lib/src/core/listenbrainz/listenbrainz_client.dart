import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_popularity.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';

abstract final class ListenType {
  static const single = 'single';
  static const playingNow = 'playing_now';
  static const import = 'import';
}

class NotListenBrainzServerException implements Exception {
  const NotListenBrainzServerException(this.apiUrl);

  final String apiUrl;

  @override
  String toString() => 'NotListenBrainzServerException: $apiUrl';
}

class ListenBrainzClient {
  ListenBrainzClient();

  static const defaultApiUrl = 'https://api.listenbrainz.org';
  static const _timeout = Duration(seconds: 15);

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      sendTimeout: _timeout,
    ),
  );

  @visibleForTesting
  Dio get dio => _dio;

  static String? normalizeApiUrl(String input) {
    var value = input.trim();
    if (value.isEmpty) return defaultApiUrl;
    if (!value.contains('://')) value = 'https://$value';
    value = value.replaceFirst(RegExp(r'/+$'), '');
    value = value.replaceFirst(RegExp(r'/1$'), '');
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return null;
    }
    return value;
  }

  Future<String> validateToken(
    String token, {
    String apiUrl = defaultApiUrl,
  }) async {
    final Response<Object?> response;
    try {
      response = await _request(
        () => _dio.get<Object?>(
          '$apiUrl/1/validate-token',
          options: _options(token),
        ),
      );
    } on ScrobbleException catch (error) {
      if (error.statusCode == 404) {
        throw NotListenBrainzServerException(apiUrl);
      }
      rethrow;
    }
    final data = response.data;
    if (data is! Map || !data.containsKey('valid')) {
      throw NotListenBrainzServerException(apiUrl);
    }
    if (data['valid'] == true && data['user_name'] is String) {
      return data['user_name'] as String;
    }
    throw ScrobbleException.fromStatus(
      401,
      data['message']?.toString() ?? 'Invalid token',
    );
  }

  Future<void> submitListens({
    required String token,
    required String listenType,
    required List<Map<String, Object?>> payload,
    String apiUrl = defaultApiUrl,
  }) async {
    await _request(
      () => _dio.post<void>(
        '$apiUrl/1/submit-listens',
        data: {'listen_type': listenType, 'payload': payload},
        options: _options(token),
      ),
    );
  }

  Future<List<ListenBrainzRecording>> topRecordingsForArtist(
    String artistMbid, {
    String apiUrl = defaultApiUrl,
  }) async {
    final response = await _request(
      () => _dio.get<Object?>(
        '$apiUrl/1/popularity/top-recordings-for-artist/$artistMbid',
        options: Options(responseType: ResponseType.json),
      ),
    );
    final data = response.data;
    if (data is! List) return const [];
    return [
      for (final entry in data)
        if (entry is Map)
          ListenBrainzRecording.fromJson(entry.cast<String, Object?>()),
    ];
  }

  /// One of a user's statistics (`artists`, `release-groups`, `recordings`,
  /// `listening-activity`, `daily-activity`, `artist-map`) for [range].
  /// Returns its `payload`, or null while ListenBrainz has not calculated
  /// it yet (HTTP 204). Stats are public; the token only raises rate limits.
  Future<Map<String, Object?>?> userStats(
    String userName,
    String stat, {
    required String range,
    int? count,
    String? token,
    String apiUrl = defaultApiUrl,
  }) async {
    final response = await _request(
      () => _dio.get<Object?>(
        '$apiUrl/1/stats/user/${Uri.encodeComponent(userName)}/$stat',
        queryParameters: {'range': range, 'count': ?count},
        options: token == null
            ? Options(responseType: ResponseType.json)
            : _options(token),
      ),
    );
    if (response.statusCode == 204) return null;
    final data = response.data;
    if (data is! Map) return null;
    final payload = data['payload'];
    return payload is Map ? payload.cast<String, Object?>() : null;
  }

  /// Up to [count] of a user's listens before [maxTs] (seconds, exclusive),
  /// newest first; the latest ones when [maxTs] is null.
  Future<List<Map<String, Object?>>> userListens(
    String userName, {
    int? maxTs,
    int count = 1000,
    String? token,
    String apiUrl = defaultApiUrl,
  }) async {
    final response = await _request(
      () => _dio.get<Object?>(
        '$apiUrl/1/user/${Uri.encodeComponent(userName)}/listens',
        queryParameters: {'count': count, 'max_ts': ?maxTs},
        options: token == null
            ? Options(responseType: ResponseType.json)
            : _options(token),
      ),
    );
    final data = response.data;
    final payload = data is Map ? data['payload'] : null;
    final listens = payload is Map ? payload['listens'] : null;
    return [
      if (listens is List)
        for (final entry in listens)
          if (entry is Map) entry.cast<String, Object?>(),
    ];
  }

  static const labsUrl = 'https://labs.api.listenbrainz.org';
  static const similarArtistsAlgorithm =
      'session_based_days_7500_session_300_contribution_5_threshold_10_'
      'limit_100_filter_True_skip_30';

  /// Artists ListenBrainz listeners play together with [artistMbid]:
  /// name, MBID and a raw score (higher is closer), best first.
  Future<List<({String name, String mbid, double score})>> similarArtists(
    String artistMbid,
  ) async {
    final response = await _request(
      () => _dio.get<Object?>(
        '$labsUrl/similar-artists/json',
        queryParameters: {
          'artist_mbids': artistMbid,
          'algorithm': similarArtistsAlgorithm,
        },
        options: Options(responseType: ResponseType.json),
      ),
    );
    final data = response.data;
    return [
      if (data is List)
        for (final entry in data)
          if (entry is Map &&
              entry['name'] is String &&
              entry['artist_mbid'] is String &&
              entry['score'] is num)
            (
              name: entry['name'] as String,
              mbid: entry['artist_mbid'] as String,
              score: (entry['score'] as num).toDouble(),
            ),
    ];
  }

  /// The playlists ListenBrainz made for [userName] (Daily Jams, Weekly
  /// Exploration…), newest first: title and playlist MBID.
  Future<List<({String title, String mbid})>> playlistsCreatedFor(
    String userName, {
    String? token,
    String apiUrl = defaultApiUrl,
  }) async {
    final response = await _request(
      () => _dio.get<Object?>(
        '$apiUrl/1/user/${Uri.encodeComponent(userName)}/playlists/createdfor',
        queryParameters: {'count': 25},
        options: token == null
            ? Options(responseType: ResponseType.json)
            : _options(token),
      ),
    );
    final data = response.data;
    final playlists = data is Map ? data['playlists'] : null;
    return [
      if (playlists is List)
        for (final entry in playlists)
          if (entry is Map && entry['playlist'] is Map)
            if (_playlistRef(entry['playlist'] as Map) case final ref?) ref,
    ];
  }

  /// A playlist's tracks: artist credit, title and recording MBID.
  Future<List<({String artist, String title, String? recordingMbid})>>
  playlistTracks(
    String playlistMbid, {
    String? token,
    String apiUrl = defaultApiUrl,
  }) async {
    final response = await _request(
      () => _dio.get<Object?>(
        '$apiUrl/1/playlist/$playlistMbid',
        options: token == null
            ? Options(responseType: ResponseType.json)
            : _options(token),
      ),
    );
    final data = response.data;
    final playlist = data is Map ? data['playlist'] : null;
    final tracks = playlist is Map ? playlist['track'] : null;
    return [
      if (tracks is List)
        for (final track in tracks)
          if (track is Map &&
              track['creator'] is String &&
              track['title'] is String)
            (
              artist: track['creator'] as String,
              title: track['title'] as String,
              recordingMbid: _recordingMbid(track['identifier']),
            ),
    ];
  }

  static ({String title, String mbid})? _playlistRef(Map<Object?, Object?> p) {
    final title = p['title'];
    final identifier = p['identifier'];
    if (title is! String || identifier is! String) return null;
    final mbid = identifier.split('/').where((s) => s.isNotEmpty).lastOrNull;
    return mbid == null ? null : (title: title, mbid: mbid);
  }

  static String? _recordingMbid(Object? identifier) {
    final values = identifier is List ? identifier : [identifier];
    for (final value in values) {
      if (value is String && value.contains('/recording/')) {
        return value.split('/').where((s) => s.isNotEmpty).last;
      }
    }
    return null;
  }

  Options _options(String token) => Options(
    headers: {
      'Authorization': 'Token $token',
      Headers.contentTypeHeader: Headers.jsonContentType,
    },
    responseType: ResponseType.json,
  );

  Future<Response<T>> _request<T>(Future<Response<T>> Function() call) async {
    try {
      return await call();
    } on DioException catch (error) {
      final response = error.response;
      final data = response?.data;
      final message = data is Map && data['error'] != null
          ? data['error'].toString()
          : (error.message ?? 'Request failed');
      throw ScrobbleException.fromStatus(
        response?.statusCode,
        message,
        retryAfter: _retryAfter(response),
      );
    }
  }

  static Duration? _retryAfter(Response<Object?>? response) {
    if (response == null) return null;
    for (final name in const ['x-ratelimit-reset-in', 'retry-after']) {
      final seconds = int.tryParse(response.headers.value(name) ?? '');
      if (seconds != null && seconds > 0) return Duration(seconds: seconds);
    }
    return null;
  }
}
