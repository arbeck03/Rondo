import 'dart:async';

import 'package:dio/dio.dart';
import 'package:optional_features/src/catalog/source.dart';

/// One raw MusicBrainz reply: the HTTP status, the JSON body when there is
/// one, and the `Retry-After` header.
typedef MusicBrainzReply = ({
  int status,
  Map<String, Object?>? body,
  Duration? retryAfter,
});

/// Fetches one MusicBrainz web service path (below `/ws/2/`).
typedef MusicBrainzFetch =
    Future<MusicBrainzReply> Function(String path, Map<String, String> query);

class MusicBrainzApiException extends CatalogException {
  const MusicBrainzApiException(super.message, {this.statusCode});

  final int? statusCode;

  bool get notFound => statusCode == 404;
}

/// Keyless client for `musicbrainz.org/ws/2` that keeps to its rate limit.
///
/// MusicBrainz allows one request per second per client and answers 503 when
/// it is busy; requests are spaced [minInterval] apart and a 503 is retried
/// after the pause it asks for.
class MusicBrainzApi {
  MusicBrainzApi({
    MusicBrainzFetch? fetch,
    String? userAgent,
    this.minInterval = const Duration(milliseconds: 1100),
    Future<void> Function(Duration)? wait,
    DateTime Function()? clock,
  }) : _fetch = fetch ?? _dioFetch(userAgent),
       _wait = wait ?? Future<void>.delayed,
       _clock = clock ?? DateTime.now;

  static const baseUrl = 'https://musicbrainz.org/ws/2/';
  static const _timeout = Duration(seconds: 15);
  static const _retries = 3;

  final MusicBrainzFetch _fetch;
  final Future<void> Function(Duration) _wait;
  final DateTime Function() _clock;
  final Duration minInterval;
  DateTime? _last;
  var _gate = Future<void>.value();

  /// Returns the JSON object at [path]; throws [MusicBrainzApiException] on
  /// an error reply or a transport failure.
  Future<Map<String, Object?>> get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    for (var attempt = 0; ; attempt++) {
      await _slot();
      final MusicBrainzReply reply;
      try {
        reply = await _fetch(path, query);
      } on MusicBrainzApiException {
        rethrow;
      } on Object catch (error) {
        throw MusicBrainzApiException('MusicBrainz request failed: $error');
      }
      final body = reply.body;
      if (reply.status == 200 && body != null && body['error'] == null) {
        return body;
      }
      if (reply.status == 503 && attempt < _retries) {
        await _wait(reply.retryAfter ?? Duration(seconds: 1 << attempt));
        continue;
      }
      throw MusicBrainzApiException(
        '${body?['error'] ?? 'MusicBrainz replied ${reply.status}'}',
        statusCode: reply.status,
      );
    }
  }

  /// Like [get], but `null` when MusicBrainz has no such entity.
  Future<Map<String, Object?>?> find(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    try {
      return await get(path, query);
    } on MusicBrainzApiException catch (error) {
      if (error.notFound) return null;
      rethrow;
    }
  }

  /// Pages through a browse reply, reading the list under [field], until
  /// [max] items are collected or the list ends.
  Future<List<Map<String, Object?>>> browse(
    String path,
    String field, {
    Map<String, String> query = const {},
    int pageSize = 100,
    int max = 300,
  }) async {
    final items = <Map<String, Object?>>[];
    while (items.length < max) {
      final page = await get(path, {
        ...query,
        'limit': '$pageSize',
        'offset': '${items.length}',
      });
      final data = page[field];
      if (data is! List || data.isEmpty) break;
      items.addAll(data.whereType<Map<Object?, Object?>>().map(_object));
      // "release-groups" is counted in "release-group-count".
      final singular = field.endsWith('s')
          ? field.substring(0, field.length - 1)
          : field;
      final total = (page['$singular-count'] as num?)?.toInt();
      if (data.length < pageSize || (total != null && items.length >= total)) {
        break;
      }
    }
    return items.length > max ? items.sublist(0, max) : items;
  }

  Future<void> _slot() {
    final next = _gate.then((_) async {
      final last = _last;
      if (last != null) {
        final since = _clock().difference(last);
        if (since < minInterval) await _wait(minInterval - since);
      }
      _last = _clock();
    });
    _gate = next.catchError((Object _) {});
    return next;
  }

  static MusicBrainzFetch _dioFetch(String? userAgent) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
        validateStatus: (_) => true,
        headers: {'User-Agent': ?userAgent, 'Accept': 'application/json'},
      ),
    );
    return (path, query) async {
      final response = await dio.get<Object?>(
        path,
        queryParameters: {...query, 'fmt': 'json'},
      );
      final data = response.data;
      final seconds = int.tryParse(
        response.headers.value('retry-after') ?? '',
      );
      return (
        status: response.statusCode ?? 0,
        body: data is Map ? _object(data) : null,
        retryAfter: seconds == null || seconds <= 0
            ? null
            : Duration(seconds: seconds),
      );
    };
  }
}

Map<String, Object?> _object(Map<Object?, Object?> value) =>
    value.map((key, value) => MapEntry('$key', value));
