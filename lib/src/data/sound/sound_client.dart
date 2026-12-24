import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/network/server_location.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';

/// What came of asking the server for the songs' sound.
sealed class SoundAnswer {
  const SoundAnswer();
}

/// The server has no such service: nothing to tell the user.
class SoundNotInstalled extends SoundAnswer {
  const SoundNotInstalled();
}

/// The login was refused; what is stored stays.
class SoundRefused extends SoundAnswer {
  const SoundRefused();
}

/// Not now: unreachable, busy, or an answer that makes no sense.
class SoundUnavailable extends SoundAnswer {
  const SoundUnavailable({this.retryAfter});

  final Duration? retryAfter;
}

/// What is stored is still what the server has.
class SoundUnchanged extends SoundAnswer {
  const SoundUnchanged();
}

class SoundFile extends SoundAnswer {
  const SoundFile(this.bytes, {this.etag});

  final Uint8List bytes;
  final String? etag;
}

/// Asks the music server for `vectors.bin`, next to `/rest/` and with the same
/// login. The login goes in headers only, never in an address, and nothing
/// about what was played is sent.
class SoundClient {
  const SoundClient(
    this._dio, {
    required this.baseUrl,
    required this.credentials,
  });

  static const int maxBytes = 128 * 1024 * 1024;

  final Dio _dio;
  final String baseUrl;
  final SubsonicCredentials credentials;

  Uri _uri(String path) =>
      joinServerLocation(baseUrl, Uri(path: 'rondo-sound/v1/$path'));

  Options _options(ResponseType type, {String? etag}) => Options(
    responseType: type,
    // A redirect would carry the login elsewhere.
    followRedirects: false,
    validateStatus: (_) => true,
    receiveTimeout: const Duration(minutes: 2),
    contentType: '',
    headers: {
      'X-Subsonic-User': credentials.username,
      'X-Subsonic-Token': credentials.token,
      'X-Subsonic-Salt': credentials.salt,
      'If-None-Match': ?etag,
    },
  );

  static SoundAnswer? _refusal(Response<Object?> response) =>
      switch (response.statusCode) {
        404 => const SoundNotInstalled(),
        401 || 403 => const SoundRefused(),
        200 || 304 => null,
        _ => SoundUnavailable(
          retryAfter: switch (int.tryParse(
            response.headers.value('retry-after') ?? '',
          )) {
            final seconds? when seconds > 0 => Duration(seconds: seconds),
            _ => null,
          },
        ),
      };

  /// The file, unless it is still the one with [etag].
  Future<SoundAnswer> fetch({String? etag}) async {
    try {
      final info = await _dio.getUri<String>(
        _uri('info'),
        options: _options(ResponseType.plain),
      );
      if (_refusal(info) case final refusal?) return refusal;
      final Object? about;
      try {
        about = jsonDecode(info.data ?? '');
      } on FormatException {
        // Some other page, such as the login of a proxy.
        return const SoundUnavailable();
      }
      if (about is! Map || about['projection'] is! String) {
        return const SoundUnavailable();
      }
      if (about['size'] case final int size when size > maxBytes) {
        return const SoundUnavailable();
      }
      final file = await _dio.getUri<List<int>>(
        _uri('vectors'),
        options: _options(ResponseType.bytes, etag: etag),
      );
      if (_refusal(file) case final refusal?) return refusal;
      if (file.statusCode == 304) {
        return etag == null ? const SoundUnavailable() : const SoundUnchanged();
      }
      final bytes = file.data;
      if (bytes == null || bytes.isEmpty) return const SoundUnavailable();
      return SoundFile(
        bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
        etag: file.headers.value('etag'),
      );
    } on DioException catch (error) {
      debugPrint('[Sound] server not reached: ${error.type.name}');
      return const SoundUnavailable();
    }
  }
}
