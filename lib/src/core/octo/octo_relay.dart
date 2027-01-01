import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/network/stream_proxy_server.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/domain/models/models.dart';

typedef OctoStreamFailure = void Function(OctoError error, LibraryItem item);

class _Stream {
  _Stream(this.item, this.octoId);

  final LibraryItem item;
  String octoId;
  OctoError? failed;
  DateTime? failedAt;
  var breaks = 0;
}

/// A loopback server between the player and Octo. The player never sees the
/// credentials, and the retry rules hold whatever the player does on its own:
/// one retry for a 502 or a broken connection, one new lookup for a stale ID,
/// none for anything else. It runs on the main isolate, where that lookup is.
/// It can also [prefetch] a stream's first byte ahead of the player asking.
class OctoRelay {
  OctoRelay({
    required Uri Function(String octoId) streamUri,
    Future<String?> Function(LibraryItem item, String failed)? findAgain,
    OctoStreamFailure? onFailure,
    HttpClient Function()? httpClient,
    this.retryDelay = const Duration(seconds: 1),
    this.headerTimeout = const Duration(seconds: 30),
    this.failureMemory = const Duration(seconds: 10),
    this.warmMemory = const Duration(minutes: 5),
  }) : _streamUri = streamUri,
       _findAgain = findAgain,
       _onFailure = onFailure,
       _httpClient = httpClient ?? HttpClient.new;

  final Uri Function(String octoId) _streamUri;
  final Future<String?> Function(LibraryItem item, String failed)? _findAgain;
  final OctoStreamFailure? _onFailure;
  final HttpClient Function() _httpClient;
  final Duration retryDelay;
  final Duration headerTimeout;

  /// How long a failed stream is refused without asking Octo again: the player
  /// repeats a request a few times of its own accord.
  final Duration failureMemory;

  /// How long a warmed stream is not warmed again.
  final Duration warmMemory;

  final _secret = StreamProxyServer.randomSecret();
  final _streams = <String, _Stream>{};
  final _warmedAt = <String, DateTime>{};
  final _warming = <String>{};
  final _warmWaiters = <Completer<void>>[];
  var _warmSlots = _maxWarmsAtOnce;
  Future<HttpServer>? _server;
  HttpClient? _client;
  var _closed = false;

  /// How many streams are warmed at once: warming is background work and
  /// Octo is asked gently, like everywhere else.
  static const _maxWarmsAtOnce = 2;

  /// The loopback address that plays [item], whose ID is an Octo ID.
  Future<Uri> register(LibraryItem item, {String? octoId}) async {
    final server = await (_server ??= _bind());
    final name = base64Url.encode(utf8.encode(item.id));
    final known = _streams[name];
    final resolved = octoId ?? known?.octoId ?? item.id;
    // A new ID is another file: what was warmed for the old one is no use.
    if (resolved != known?.octoId) _warmedAt.remove(name);
    _streams[name] = _Stream(item, resolved);
    return Uri(
      scheme: 'http',
      host: InternetAddress.loopbackIPv4.address,
      port: server.port,
      pathSegments: [_secret, name],
    );
  }

  /// Warms the stream of [item] — asks Octo for its first byte only, so that
  /// whatever Octo must do to answer (find, download, transcode) is done
  /// while the listener is still browsing or listening to the track before,
  /// not at the tap or the change of track. Best-effort: a warm that fails
  /// says nothing and blocks nothing; the player's own request is unaffected.
  Future<void> prefetch(LibraryItem item, {String? octoId}) async {
    if (_closed) return;
    final name = base64Url.encode(utf8.encode(item.id));
    final at = _warmedAt[name];
    if (at != null && DateTime.now().difference(at) < warmMemory) return;
    if (!_warming.add(name)) return;
    final known = _streams[name];
    if (known == null) {
      _streams[name] = _Stream(item, octoId ?? item.id);
    } else if (octoId != null && octoId != known.octoId) {
      known.octoId = octoId;
    }
    try {
      await _acquireWarm();
      try {
        if (await _warm(name)) _warmedAt[name] = DateTime.now();
      } finally {
        _releaseWarm();
      }
    } finally {
      _warming.remove(name);
    }
  }

  Future<void> _acquireWarm() async {
    if (_closed) return;
    if (_warmSlots > 0 && _warmWaiters.isEmpty) {
      _warmSlots--;
      return;
    }
    final waiter = Completer<void>();
    _warmWaiters.add(waiter);
    await waiter.future;
  }

  void _releaseWarm() {
    if (_warmWaiters.isNotEmpty) {
      _warmWaiters.removeAt(0).complete();
      return;
    }
    _warmSlots++;
  }

  /// One byte of [name] from Octo, the reply stopped after its first chunk.
  /// True only when Octo answered with audio.
  Future<bool> _warm(String name) async {
    final stream = _streams[name];
    if (stream == null || _closed) return false;
    HttpClientRequest? outgoing;
    try {
      outgoing = await _upstream.getUrl(_streamUri(stream.octoId));
      outgoing.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
      outgoing.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
      final response = await outgoing.close().timeout(
        headerTimeout,
        onTimeout: () {
          outgoing?.abort();
          throw TimeoutException('no first byte');
        },
      );
      final type = response.headers.contentType?.mimeType.toLowerCase();
      final isError =
          type != null &&
          (type.endsWith('json') ||
              type.endsWith('xml') ||
              type == 'text/html');
      if (response.statusCode >= 300 || isError) {
        unawaited(_discard(response));
        return false;
      }
      try {
        await response.first.timeout(headerTimeout);
      } on Object {
        // The headers already had the answer; an empty body is fine too.
      }
      return true;
    } on Object {
      return false;
    } finally {
      try {
        outgoing?.abort();
      } on Object {
        // Already finished.
      }
    }
  }

  HttpClient get _upstream => _client ??= _httpClient()
    ..autoUncompress = false
    ..connectionTimeout = const Duration(seconds: 10);

  /// Forgets that the stream of [itemId] failed, so that a retry asks again.
  void forgive(String itemId) {
    final stream = _streams[base64Url.encode(utf8.encode(itemId))];
    stream
      ?..failed = null
      ..failedAt = null
      ..breaks = 0;
  }

  Future<void> close() async {
    _closed = true;
    for (final waiter in _warmWaiters) {
      if (!waiter.isCompleted) waiter.complete();
    }
    _warmWaiters.clear();
    _client?.close(force: true);
    await (await _server)?.close(force: true);
  }

  Future<HttpServer> _bind() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(
      (request) => unawaited(_serve(request)),
      onError: (Object _) {},
    );
    return server;
  }

  Future<void> _serve(HttpRequest request) async {
    try {
      final segments = request.uri.pathSegments;
      final stream = segments.length == 2 && segments.first == _secret
          ? _streams[segments.last]
          : null;
      if (stream == null) return await _refuse(request, HttpStatus.forbidden);

      final failedAt = stream.failedAt;
      if (failedAt != null &&
          DateTime.now().difference(failedAt) < failureMemory) {
        return await _refuse(request, _statusOf(stream.failed!));
      }

      final HttpClientResponse upstream;
      try {
        upstream = await _open(request, stream);
      } on OctoException catch (error) {
        _fail(stream, error.error);
        return await _refuse(request, _statusOf(error.error));
      }
      await _pipe(request, upstream, stream);
    } on Object catch (error) {
      debugPrint('[Octo] relaying a stream failed: ${error.runtimeType}');
    }
  }

  Future<HttpClientResponse> _open(HttpRequest request, _Stream stream) async {
    final client = _upstream;
    var retried = false;
    var lookedUp = false;
    while (true) {
      if (_closed) throw const OctoException(OctoError.unavailable);
      HttpClientResponse? response;
      try {
        final outgoing = await client.openUrl(
          request.method,
          _streamUri(stream.octoId),
        );
        final range = request.headers.value(HttpHeaders.rangeHeader);
        if (range != null) {
          outgoing.headers.set(HttpHeaders.rangeHeader, range);
        }
        outgoing.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
        response = await outgoing.close().timeout(
          headerTimeout,
          onTimeout: () {
            outgoing.abort();
            throw TimeoutException('no first byte');
          },
        );
      } on Object {
        response = null;
      }

      final status = response?.statusCode;
      if (status == null || status == HttpStatus.badGateway) {
        unawaited(_discard(response));
        if (!retried) {
          retried = true;
          debugPrint('[Octo] stream failed (${status ?? 'network'}); retrying');
          await Future<void>.delayed(retryDelay);
          continue;
        }
        // Twice for the same ID: it may have gone stale. A broken network
        // says nothing about the ID.
        if (status == null || lookedUp) {
          throw const OctoException(OctoError.unavailable);
        }
        lookedUp = true;
        await _replace(stream);
        continue;
      }
      final type = response!.headers.contentType?.mimeType.toLowerCase();
      final isError =
          type != null &&
          (type.endsWith('json') ||
              type.endsWith('xml') ||
              type == 'text/html');
      if (status < 300 && !isError) return response;
      if (status == HttpStatus.requestedRangeNotSatisfiable) return response;

      var error = switch (status) {
        HttpStatus.unauthorized || HttpStatus.forbidden => OctoError.auth,
        HttpStatus.notFound => OctoError.notFound,
        _ => OctoError.unavailable,
      };
      if (status < 300) {
        final body = OctoClient.subsonicBody(await _text(response));
        if (body != null) error = OctoClient.errorOf(body);
      } else {
        unawaited(_discard(response));
      }
      if (status < 300 && error == OctoError.notFound && !lookedUp) {
        lookedUp = true;
        await _replace(stream);
        continue;
      }
      throw OctoException(error);
    }
  }

  /// Gives [stream] a new ID, or ends it as not available when there is none.
  Future<void> _replace(_Stream stream) async {
    final again = await _findAgain?.call(stream.item, stream.octoId);
    if (again == null || again == stream.octoId) {
      throw const OctoException(OctoError.notFound);
    }
    stream.octoId = again;
  }

  /// Copies [upstream] to the player, chunked when its length is unknown. A
  /// stream that breaks off must not look finished, so the connection is cut
  /// rather than closed.
  Future<void> _pipe(
    HttpRequest request,
    HttpClientResponse upstream,
    _Stream stream,
  ) async {
    final isHead = request.method.toUpperCase() == 'HEAD';
    final length = upstream.contentLength;
    final chunked = !isHead && length < 0;
    final reason = upstream.statusCode == HttpStatus.partialContent
        ? 'Partial Content'
        : 'OK';
    final socket = await request.response.detachSocket(writeHeaders: false);
    final head = StringBuffer()
      ..write('HTTP/1.1 ${upstream.statusCode} $reason\r\n')
      ..write('Connection: close\r\n');
    for (final header in const [
      HttpHeaders.contentTypeHeader,
      HttpHeaders.contentRangeHeader,
      HttpHeaders.acceptRangesHeader,
    ]) {
      final value = upstream.headers.value(header);
      if (value != null) head.write('$header: $value\r\n');
    }
    if (length >= 0) {
      head.write('Content-Length: $length\r\n');
    } else if (chunked) {
      head.write('Transfer-Encoding: chunked\r\n');
    }
    head.write('\r\n');

    if (isHead) {
      socket.add(latin1.encode(head.toString()));
      try {
        await socket.flush();
        await socket.close();
      } on Object {
        // Ignore if client closed early.
      }
      unawaited(_discard(upstream));
      socket.destroy();
      return;
    }

    // true: all of it arrived; false: Octo broke off; null: the player left.
    final ended = Completer<bool?>();
    void end(bool? complete) {
      if (!ended.isCompleted) ended.complete(complete);
    }

    socket.listen(
      (_) {},
      onDone: () => end(null),
      onError: (Object _) => end(null),
    );
    unawaited(socket.done.then((_) {}, onError: (Object _) => end(null)));
    socket.add(latin1.encode(head.toString()));

    late final StreamSubscription<List<int>> body;
    body = upstream.listen(
      (chunk) {
        if (chunk.isEmpty || ended.isCompleted) return;
        if (chunked) {
          socket.add(latin1.encode('${chunk.length.toRadixString(16)}\r\n'));
        }
        socket.add(chunk);
        if (chunked) socket.add(const [13, 10]);
        body.pause(socket.flush().catchError((Object _) => end(null)));
      },
      onError: (Object _) => end(false),
      onDone: () => end(true),
      cancelOnError: true,
    );

    final complete = await ended.future;
    await body.cancel();
    if (complete ?? false) {
      stream.breaks = 0;
      try {
        if (chunked) socket.add(latin1.encode('0\r\n\r\n'));
        await socket.flush();
        await socket.close();
      } on Object {
        // The player left just as the last bytes went out.
      }
    } else if (complete == false && !_closed) {
      debugPrint('[Octo] a stream broke off');
      // One more try is left to the player; after that the track has failed.
      if (++stream.breaks > 1) _fail(stream, OctoError.unavailable);
    }
    socket.destroy();
  }

  void _fail(_Stream stream, OctoError error) {
    stream
      ..failed = error
      ..failedAt = DateTime.now()
      ..breaks = 0;
    debugPrint('[Octo] stream refused: ${error.name}');
    _onFailure?.call(error, stream.item);
  }

  static int _statusOf(OctoError error) => switch (error) {
    OctoError.auth => HttpStatus.unauthorized,
    OctoError.notFound => HttpStatus.notFound,
    OctoError.unavailable => HttpStatus.badGateway,
  };

  static Future<String?> _text(HttpClientResponse response) async {
    try {
      return await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 10));
    } on Object {
      return null;
    }
  }

  static Future<void> _discard(HttpClientResponse? response) async {
    try {
      await response?.drain<void>();
    } on Object {
      return;
    }
  }

  static Future<void> _refuse(HttpRequest request, int status) async {
    request.response.statusCode = status;
    await request.response.close();
  }
}
