import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class ArtworkCache extends CacheManager {
  ArtworkCache._()
    : super(
        Config(
          key,
          stalePeriod: const Duration(days: 90),
          maxNrOfCacheObjects: 5000,
          fileService: RoutedArtworkFileService(),
        ),
      );

  static const key = 'jellyboxArtwork';

  static const _textLike = {'.json', '.xml', '.html', '.htm', '.txt'};

  static final ArtworkCache instance = ArtworkCache._();

  static ArtworkRoute route = const ArtworkRoute();

  static String cacheKeyFor(String url) => route.keyFor(url);

  static bool isArtwork(FileServiceResponse response) =>
      response.statusCode != HttpStatus.ok ||
      !_textLike.contains(response.fileExtension.toLowerCase());

  static final _deezerSize = RegExp(r'/(?:1000x1000|500x500)(-[^/]+)$');

  /// Picks a smaller native variant for external artwork CDNs when displaying
  /// a thumbnail (e.g. Deezer `250x250` or `500x500` instead of `1000x1000`,
  /// Cover Art Archive `front-250` instead of `front-500`), cutting mobile
  /// transfer size by 4–10× without hurting sharpness.
  static String sizedExternalUrl(String url, int maxPixels) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) return url;
    final host = uri.host.toLowerCase();
    if (host.endsWith('dzcdn.net')) {
      final bucket = maxPixels <= 250
          ? '250x250'
          : maxPixels <= 500
          ? '500x500'
          : null;
      if (bucket != null && _deezerSize.hasMatch(uri.path)) {
        return uri
            .replace(
              path: uri.path.replaceFirstMapped(
                _deezerSize,
                (m) => '/$bucket${m[1]}',
              ),
            )
            .toString();
      }
    } else if (host.endsWith('coverartarchive.org') &&
        maxPixels <= 250 &&
        uri.path.endsWith('/front-500')) {
      return uri
          .replace(
            path:
                '${uri.path.substring(0, uri.path.length - '/front-500'.length)}/front-250',
          )
          .toString();
    }
    return url;
  }

  /// Cached network image backed by [ArtworkCache.instance] (connection
  /// timeouts, retry and 90-day disk cache), optionally sized for thumbnails.
  static ImageProvider imageProvider(String url, {int? maxPixels}) {
    final resolved = maxPixels == null ? url : sizedExternalUrl(url, maxPixels);
    return CachedNetworkImageProvider(
      resolved,
      cacheKey: cacheKeyFor(resolved),
      cacheManager: instance,
    );
  }

  Future<String?> pathFor(String url) async {
    final cacheKey = cacheKeyFor(url);
    try {
      final cached = await getFileFromCache(cacheKey);
      if (cached != null) return cached.file.path;
      return (await getSingleFile(url, key: cacheKey)).path;
    } on Object {
      return null;
    }
  }
}

class ArtworkRoute {
  const ArtworkRoute({this.addresses = const [], this.active});

  final List<String> addresses;
  final String? active;

  String keyFor(String url) {
    final base = _baseOf(url);
    return base == null ? url : url.substring(base.length);
  }

  String fetchUrl(String url) {
    final base = _baseOf(url);
    final target = active;
    return base == null || target == null
        ? url
        : target + url.substring(base.length);
  }

  String? _baseOf(String url) {
    for (final base in addresses) {
      if (!url.startsWith(base)) continue;
      final rest = url.substring(base.length);
      if (rest.isEmpty || rest.startsWith('/') || rest.startsWith('?')) {
        return base;
      }
    }
    return null;
  }
}

/// Fetches artwork over a tuned [HttpClient] with explicit connection/response
/// timeouts and one quick retry on transient network failures or 5xx/429
/// responses, so stalled mobile sockets never leave covers stuck blank.
class RoutedArtworkFileService extends FileService {
  RoutedArtworkFileService({
    HttpClient? client,
    this.responseTimeout = const Duration(seconds: 12),
    this.retryDelay = const Duration(milliseconds: 300),
    this.maxRetries = 1,
  }) : _client =
           client ??
           (HttpClient()
             ..connectionTimeout = const Duration(seconds: 8)
             ..idleTimeout = const Duration(seconds: 15)
             ..maxConnectionsPerHost = 8);

  final HttpClient _client;
  final Duration responseTimeout;
  final Duration retryDelay;
  final int maxRetries;

  static bool _retryableStatus(int status) =>
      status == HttpStatus.tooManyRequests ||
      status == HttpStatus.requestTimeout ||
      status >= 500;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final target = Uri.parse(ArtworkCache.route.fetchUrl(url));
    for (var attempt = 0; ; attempt++) {
      try {
        final request = await _client
            .getUrl(target)
            .timeout(responseTimeout);
        headers?.forEach(request.headers.set);
        final response = await request.close().timeout(responseTimeout);
        if (_retryableStatus(response.statusCode) && attempt < maxRetries) {
          unawaited(response.drain<void>().catchError((_) {}));
          await Future<void>.delayed(retryDelay);
          continue;
        }
        final wrapped = _IoFileServiceResponse(
          response,
          chunkTimeout: responseTimeout,
        );
        if (ArtworkCache.isArtwork(wrapped)) return wrapped;
        unawaited(response.drain<void>().catchError((_) {}));
        throw HttpExceptionWithStatus(
          HttpStatus.unsupportedMediaType,
          'Expected an image, got ${wrapped.fileExtension}',
          uri: Uri.parse(url),
        );
      } on HttpExceptionWithStatus {
        rethrow;
      } on Object catch (error) {
        final transient =
            error is TimeoutException ||
            error is SocketException ||
            error is HandshakeException ||
            error is HttpException;
        if (transient && attempt < maxRetries) {
          await Future<void>.delayed(retryDelay);
          continue;
        }
        rethrow;
      }
    }
  }
}

class _IoFileServiceResponse implements FileServiceResponse {
  _IoFileServiceResponse(this._response, {required this.chunkTimeout});

  final HttpClientResponse _response;
  final Duration chunkTimeout;
  final DateTime _received = DateTime.now();

  @override
  int get statusCode => _response.statusCode;

  @override
  int? get contentLength =>
      _response.contentLength < 0 ? null : _response.contentLength;

  @override
  Stream<List<int>> get content => _response.timeout(chunkTimeout);

  @override
  String? get eTag => _response.headers.value(HttpHeaders.etagHeader);

  @override
  DateTime get validTill {
    var age = const Duration(days: 7);
    final control = _response.headers.value(HttpHeaders.cacheControlHeader);
    if (control != null) {
      for (final raw in control.split(',')) {
        final part = raw.trim().toLowerCase();
        if (part == 'no-cache') {
          age = Duration.zero;
        } else if (part.startsWith('max-age=')) {
          final seconds = int.tryParse(part.substring('max-age='.length)) ?? 0;
          if (seconds > 0) age = Duration(seconds: seconds);
        }
      }
    }
    return _received.add(age);
  }

  @override
  String get fileExtension {
    final mime = _response.headers.contentType?.mimeType.toLowerCase();
    return switch (mime) {
      'image/jpeg' || 'image/jpg' => '.jpg',
      'image/png' => '.png',
      'image/webp' => '.webp',
      'image/gif' => '.gif',
      'image/avif' => '.avif',
      'image/svg+xml' => '.svg',
      'application/json' || 'text/json' => '.json',
      'application/xml' || 'text/xml' => '.xml',
      'text/html' => '.html',
      'text/plain' => '.txt',
      _ => '',
    };
  }
}
