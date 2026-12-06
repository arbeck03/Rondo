import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:optional_features/src/catalog/source.dart';

/// Fetches one Deezer API path and returns the decoded JSON object.
typedef DeezerFetch =
    Future<Map<String, Object?>> Function(
      String path,
      Map<String, String> query,
    );

/// Deezer error codes that matter to the client.
abstract final class DeezerErrorCode {
  static const quota = 4;
  static const dataNotFound = 800;
}

class DeezerApiException extends CatalogException {
  const DeezerApiException(super.message, {this.code});

  final int? code;

  bool get notFound => code == DeezerErrorCode.dataNotFound;
}

/// Keyless client for `api.deezer.com` with a client-side rate limit.
///
/// Deezer allows about 50 requests per 5 seconds per IP; the limiter stays
/// below that, and a quota reply is retried once after a pause.
class DeezerApi {
  DeezerApi({
    DeezerFetch? fetch,
    String? userAgent,
    this.maxRequests = 40,
    this.window = const Duration(seconds: 5),
    Future<void> Function(Duration)? wait,
    DateTime Function()? clock,
  }) : _fetch = fetch ?? _dioFetch(userAgent),
       _wait = wait ?? Future<void>.delayed,
       _clock = clock ?? DateTime.now;

  static const baseUrl = 'https://api.deezer.com/';
  static const _timeout = Duration(seconds: 15);

  final DeezerFetch _fetch;
  final Future<void> Function(Duration) _wait;
  final DateTime Function() _clock;
  final int maxRequests;
  final Duration window;
  final _sent = Queue<DateTime>();
  var _gate = Future<void>.value();

  /// Returns the JSON object at [path]; throws [DeezerApiException] on a
  /// Deezer error reply or a transport failure.
  Future<Map<String, Object?>> get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    for (var attempt = 0; ; attempt++) {
      await _slot();
      final Map<String, Object?> body;
      try {
        body = await _fetch(path, query);
      } on DeezerApiException {
        rethrow;
      } on Object catch (error) {
        throw DeezerApiException('Deezer request failed: $error');
      }
      final error = body['error'];
      if (error is! Map) return body;
      final code = int.tryParse('${error['code']}');
      if (code == DeezerErrorCode.quota && attempt == 0) {
        await _wait(window);
        continue;
      }
      throw DeezerApiException(
        '${error['message'] ?? 'Deezer error'}',
        code: code,
      );
    }
  }

  /// Like [get], but `null` when Deezer has no such object.
  Future<Map<String, Object?>?> find(String path) async {
    try {
      return await get(path);
    } on DeezerApiException catch (error) {
      if (error.notFound) return null;
      rethrow;
    }
  }

  /// Follows `next` links of a list reply until [max] items are collected.
  Future<List<Map<String, Object?>>> list(
    String path, {
    Map<String, String> query = const {},
    int pageSize = 100,
    int max = 500,
  }) async {
    final items = <Map<String, Object?>>[];
    var index = 0;
    while (items.length < max) {
      final page = await get(path, {
        ...query,
        'limit': '$pageSize',
        'index': '$index',
      });
      final data = page['data'];
      if (data is! List || data.isEmpty) break;
      items.addAll(data.whereType<Map<Object?, Object?>>().map(_object));
      index += data.length;
      final total = (page['total'] as num?)?.toInt();
      if (page['next'] == null || (total != null && index >= total)) break;
    }
    return items.length > max ? items.sublist(0, max) : items;
  }

  Future<void> _slot() {
    final next = _gate.then((_) async {
      final now = _clock();
      while (_sent.isNotEmpty && now.difference(_sent.first) >= window) {
        _sent.removeFirst();
      }
      if (_sent.length >= maxRequests) {
        await _wait(window - now.difference(_sent.first));
        _sent.removeFirst();
      }
      _sent.addLast(_clock());
    });
    _gate = next.catchError((Object _) {});
    return next;
  }

  static DeezerFetch _dioFetch(String? userAgent) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
        headers: {'User-Agent': ?userAgent},
      ),
    );
    return (path, query) async {
      final response = await dio.get<Object?>(path, queryParameters: query);
      final data = response.data;
      if (data is Map) return _object(data);
      throw const DeezerApiException('Deezer returned an unexpected response');
    };
  }
}

Map<String, Object?> _object(Map<Object?, Object?> value) =>
    value.map((key, value) => MapEntry('$key', value));
