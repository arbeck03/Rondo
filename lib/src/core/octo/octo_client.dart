import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// Why a request to the Octo endpoint failed. Nothing else is kept: request
/// URLs carry the credentials, so they never reach an error or a log.
enum OctoError { auth, notFound, unavailable }

class OctoException implements Exception {
  const OctoException(
    this.error, {
    this.throttled = false,
    this.retryAfter,
    this.code,
  });

  final OctoError error;

  /// The Subsonic error code of a refused call, such as `50` for "not
  /// allowed".
  final int? code;

  /// The server answered `429` or `502`: worth asking again after a wait.
  final bool throttled;

  /// The wait the server named, if it did.
  final Duration? retryAfter;

  @override
  String toString() => 'OctoException(${error.name})';
}

class OctoSong {
  const OctoSong({
    required this.id,
    required this.title,
    this.artist = '',
    this.album = '',
    this.track = 0,
    this.discNumber = 1,
    this.duration = Duration.zero,
  });

  factory OctoSong.fromJson(Map<String, dynamic> json) => OctoSong(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    artist: json['artist'] as String? ?? '',
    album: json['album'] as String? ?? '',
    track: (json['track'] as num?)?.toInt() ?? 0,
    discNumber: (json['discNumber'] as num?)?.toInt() ?? 1,
    duration: Duration(seconds: (json['duration'] as num?)?.toInt() ?? 0),
  );

  final String id;
  final String title;
  final String artist;
  final String album;
  final int track;
  final int discNumber;
  final Duration duration;
}

class OctoAlbum {
  const OctoAlbum({
    required this.id,
    required this.name,
    this.artist = '',
    this.songCount = 0,
    this.songs = const [],
  });

  factory OctoAlbum.fromJson(Map<String, dynamic> json) => OctoAlbum(
    id: json['id'] as String,
    name: (json['name'] ?? json['title'] ?? json['album']) as String? ?? '',
    artist: json['artist'] as String? ?? '',
    songCount: (json['songCount'] as num?)?.toInt() ?? 0,
    songs: [
      for (final song in json['song'] as List<dynamic>? ?? const [])
        OctoSong.fromJson(song as Map<String, dynamic>),
    ],
  );

  final String id;
  final String name;
  final String artist;
  final int songCount;
  final List<OctoSong> songs;
}

typedef OctoSearchResult = ({List<OctoSong> songs, List<OctoAlbum> albums});

/// The Octo endpoint, spoken to in plain Subsonic. It has its own HTTP client:
/// none of the media server's interceptors may see these requests.
class OctoClient {
  OctoClient({required this.baseUrl, required this.credentials, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 30),
              sendTimeout: const Duration(seconds: 10),
            ),
          );

  static const apiVersion = '1.16.1';
  static const clientName = 'rondo';
  static const requiredExtension = 'octoFiesta';

  final String baseUrl;
  final SubsonicCredentials credentials;
  final Dio _dio;

  /// [input] as a base URL with no trailing slash or `/rest`, or null when it
  /// is not a plain https address.
  static String? normalizeUrl(String input) {
    final uri = Uri.tryParse(input.trim());
    if (uri == null ||
        !uri.isScheme('https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    final segments = [...uri.pathSegments.where((part) => part.isNotEmpty)];
    if (segments.lastOrNull == 'rest') segments.removeLast();
    final path = segments.map(Uri.encodeComponent).join('/');
    return '${uri.origin}${path.isEmpty ? '' : '/$path'}';
  }

  Uri uri(String method, [Map<String, String> params = const {}]) =>
      Uri.parse('$baseUrl/rest/$method').replace(
        queryParameters: {
          ...credentials.queryParameters,
          'v': apiVersion,
          'c': clientName,
          'f': 'json',
          ...params,
        },
      );

  /// The stream of [id]; with [maxBitRate] (kbps) transcoded to MP3 at most
  /// that rate, else the file as it is (often lossless).
  Uri streamUri(String id, {int? maxBitRate}) => uri('stream', {
    'id': id,
    if (maxBitRate != null) ...{'format': 'mp3', 'maxBitRate': '$maxBitRate'},
  });

  /// The whole of a track, for saving. Carries the credentials.
  Uri downloadUri(String id) => uri('download', {'id': id});

  Future<Map<String, dynamic>> call(
    String method, [
    Map<String, String> params = const {},
    Duration? timeout,
  ]) async {
    final Response<String> response;
    try {
      response = await _dio.getUri<String>(
        uri(method, params),
        options: Options(
          receiveTimeout: timeout,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );
    } on Object {
      throw const OctoException(OctoError.unavailable);
    }
    if (response.statusCode == 401) throw const OctoException(OctoError.auth);
    if (response.statusCode == 429 || response.statusCode == 502) {
      final seconds = int.tryParse(
        response.headers.value('retry-after')?.trim() ?? '',
      );
      throw OctoException(
        OctoError.unavailable,
        throttled: true,
        retryAfter: seconds == null ? null : Duration(seconds: seconds),
      );
    }
    final body = subsonicBody(response.data);
    if (response.statusCode != 200 || body == null) {
      throw const OctoException(OctoError.unavailable);
    }
    if (body['status'] != 'ok') {
      final error = body['error'];
      final code = error is Map ? error['code'] : null;
      throw OctoException(
        errorOf(body),
        code: code is num ? code.toInt() : null,
      );
    }
    return body;
  }

  /// The `subsonic-response` object of [data], or null when it is not one.
  static Map<String, dynamic>? subsonicBody(String? data) {
    if (data == null) return null;
    try {
      final json = jsonDecode(data);
      if (json is! Map<String, dynamic>) return null;
      return json['subsonic-response'] as Map<String, dynamic>?;
    } on Object {
      return null;
    }
  }

  static OctoError errorOf(Map<String, dynamic> body) {
    final error = body['error'];
    return switch (error is Map ? error['code'] : null) {
      40 || 41 => OctoError.auth,
      70 => OctoError.notFound,
      _ => OctoError.unavailable,
    };
  }

  /// Checks that the endpoint answers for this account and is the expected
  /// plugin.
  Future<void> validate() async {
    await call('ping');
    final versions = await _pluginVersions();
    if (!versions.contains(1)) throw const OctoException(OctoError.unavailable);
  }

  Future<Set<int>>? _versions;

  /// The versions of the plugin the endpoint advertises; asked once.
  Future<Set<int>> _pluginVersions() => _versions ??= () async {
    try {
      final body = await call('getOpenSubsonicExtensions');
      final extensions = body['openSubsonicExtensions'];
      return {
        if (extensions is List)
          for (final extension in extensions)
            if (extension is Map &&
                extension['name'] == requiredExtension &&
                extension['versions'] is List)
              for (final version in extension['versions'] as List)
                if (version is num) version.toInt(),
      };
    } on Object {
      _versions = null;
      rethrow;
    }
  }();

  /// Whether the endpoint can delete a downloaded copy (plugin v2).
  Future<bool> canDeleteLocalSongs() async {
    try {
      return (await _pluginVersions()).contains(2);
    } on OctoException {
      return false;
    }
  }

  /// Deletes the downloaded file of song [id] (and its lyrics sidecar); the
  /// album, artist and their monitoring stay. A file already gone is fine.
  Future<void> deleteLocalSong(String id) =>
      call('deleteLocalSong', {'id': id});

  Future<OctoSearchResult> search(
    String query, {
    int songs = 0,
    int albums = 0,
  }) async {
    final body = await call('search3', {
      'query': query,
      'songCount': '$songs',
      'albumCount': '$albums',
      'artistCount': '0',
    });
    return _parse(() {
      final result = body['searchResult3'] as Map<String, dynamic>? ?? const {};
      return (
        songs: [
          for (final song in result['song'] as List<dynamic>? ?? const [])
            OctoSong.fromJson(song as Map<String, dynamic>),
        ],
        albums: [
          for (final album in result['album'] as List<dynamic>? ?? const [])
            OctoAlbum.fromJson(album as Map<String, dynamic>),
        ],
      );
    });
  }

  Future<OctoAlbum> getAlbum(String id) async {
    final body = await call('getAlbum', {'id': id});
    return _parse(
      () => OctoAlbum.fromJson(body['album'] as Map<String, dynamic>),
    );
  }

  Future<Lyrics?> getLyrics(String id) async {
    final body = await call('getLyricsBySongId', {'id': id});
    return _parse(() {
      final list = body['lyricsList'] as Map<String, dynamic>?;
      final all = list?['structuredLyrics'] as List<dynamic>? ?? const [];
      final entries = all.cast<Map<String, dynamic>>();
      final entry =
          entries.where((entry) => entry['synced'] == true).firstOrNull ??
          entries.firstOrNull;
      if (entry == null) return null;
      final synced = entry['synced'] == true;
      return Lyrics(
        isSynced: synced,
        offset: Duration(
          milliseconds: (entry['offset'] as num?)?.toInt() ?? 0,
        ),
        lines: [
          for (final line in entry['line'] as List<dynamic>? ?? const [])
            LyricLine(
              text: (line as Map<String, dynamic>)['value'] as String? ?? '',
              start: synced && line['start'] is num
                  ? Duration(milliseconds: (line['start'] as num).toInt())
                  : null,
            ),
        ],
      );
    });
  }

  /// Stars or unstars a track. Starring one that is not in the library yet
  /// has the server copy it there.
  Future<void> star(String id, {required bool starred}) async {
    try {
      await call(starred ? 'star' : 'unstar', {'id': id});
    } on OctoException catch (error) {
      // Nothing to unstar yet.
      if (starred || error.error != OctoError.notFound) rethrow;
    }
  }

  /// Stars a whole album, which has the server copy it into the library.
  Future<void> starAlbum(String albumId) => call('star', {'albumId': albumId});

  /// Adds a track to one of the library's playlists. The server copies the
  /// track into the library first, which can take a while.
  Future<void> addToPlaylist(String playlistId, String songId) => call(
    'updatePlaylist',
    {'playlistId': playlistId, 'songIdToAdd': songId},
    const Duration(minutes: 2),
  );

  static T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on Object {
      throw const OctoException(OctoError.unavailable);
    }
  }
}
