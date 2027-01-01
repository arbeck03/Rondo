import 'package:dio/dio.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';

/// Why a share link could not be made.
enum ShareError { auth, unavailable, notSupported }

class ShareException implements Exception {
  const ShareException(this.error);

  final ShareError error;

  @override
  String toString() => 'ShareException(${error.name})';
}

/// One track of a shared album, for albums whose songs are not all on the
/// media server (some come from Octo).
class ShareTrack {
  const ShareTrack({
    required this.id,
    required this.title,
    required this.number,
    this.artist = '',
    this.duration = Duration.zero,
    this.discNumber = 1,
    this.fromOcto = false,
  });

  final String id;
  final String title;
  final String artist;
  final int number;
  final int discNumber;
  final Duration duration;

  /// Plays from Octo, not from the media server.
  final bool fromOcto;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'number': number,
    'discNumber': discNumber,
    'duration': duration.inSeconds,
    'source': fromOcto ? 'octo' : 'navidrome',
  };
}

/// Talks to the listener's own `rondo-share` service. The login goes to that
/// service once, to make the link; the page behind the link never sees it.
class ShareClient {
  ShareClient({required String baseUrl, required this.credentials, Dio? dio})
    : baseUrl = normalizeUrl(baseUrl) ?? baseUrl,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 60),
              sendTimeout: const Duration(seconds: 10),
            ),
          );

  final String baseUrl;
  final SubsonicCredentials credentials;
  final Dio _dio;

  /// [input] as an https address with no trailing slash, or null.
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
    final path = uri.pathSegments
        .where((part) => part.isNotEmpty)
        .map(Uri.encodeComponent)
        .join('/');
    return '${uri.origin}${path.isEmpty ? '' : '/$path'}';
  }

  Map<String, Object?> get _login => {
    'u': credentials.username,
    if (credentials.password case final password?)
      'p': password
    else ...{'t': credentials.token, 's': credentials.salt},
  };

  /// Checks that the service answers for this account.
  Future<void> validate() async {
    await _send(
      () => _dio.getUri<Object?>(
        Uri.parse('$baseUrl/api/ping').replace(
          queryParameters: {
            for (final entry in _login.entries) entry.key: '${entry.value}',
          },
        ),
        options: Options(validateStatus: (_) => true),
      ),
    );
  }

  /// A link to an album, opening on [songId] when given. [tracks] is only
  /// for albums that are partly Octo's; the service reads the rest itself.
  Future<Uri> create({
    String? albumId,
    String? songId,
    bool octo = false,
    String? sharedBy,
    Duration? expiresIn,
    String? title,
    String? artist,
    int? year,
    String? genre,
    String? coverUrl,
    List<ShareTrack> tracks = const [],
  }) async {
    final response = await _send(
      () => _dio.postUri<Object?>(
        Uri.parse('$baseUrl/api/shares'),
        data: {
          'credentials': {
            'u': credentials.username,
            if (credentials.password case final password?)
              'p': password
            else ...{'t': credentials.token, 's': credentials.salt},
          },
          'source': octo ? 'octo' : 'navidrome',
          'albumId': ?albumId,
          'songId': ?songId,
          'sharedBy': ?sharedBy,
          if (expiresIn != null) 'ttlSeconds': expiresIn.inSeconds,
          'title': ?title,
          'artist': ?artist,
          'year': ?year,
          'genre': ?genre,
          'coverUrl': ?coverUrl,
          if (tracks.isNotEmpty) 'tracks': [for (final t in tracks) t.toJson()],
        },
        options: Options(
          contentType: Headers.jsonContentType,
          validateStatus: (_) => true,
        ),
      ),
    );
    final body = response.data;
    final link = body is Map ? body['url'] : null;
    final uri = link is String ? Uri.tryParse(link) : null;
    if (uri == null) throw const ShareException(ShareError.unavailable);
    return uri;
  }

  Future<Response<Object?>> _send(
    Future<Response<Object?>> Function() request,
  ) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on Object {
      throw const ShareException(ShareError.unavailable);
    }
    final status = response.statusCode ?? 0;
    if (status == 401 || status == 403) {
      throw const ShareException(ShareError.auth);
    }
    if (status == 400) throw const ShareException(ShareError.notSupported);
    if (status < 200 || status >= 300) {
      throw const ShareException(ShareError.unavailable);
    }
    return response;
  }
}
