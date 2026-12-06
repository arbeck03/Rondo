import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:optional_features/src/lidarr/client.dart';
import 'package:optional_features/src/lidarr/models.dart';

/// Reads a Lidarr server's API key with the user's Lidarr login, so nobody
/// has to copy the key by hand.
///
/// Lidarr's web UI loads its key from `/initialize.json` once signed in.
/// This signs in the way the UI does, with forms or basic authentication, or
/// none, reads the key and keeps nothing else: the password and the session
/// cookie are dropped when the call returns.
class LidarrSignIn {
  LidarrSignIn({Dio? dio, String? userAgent})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 20),
            ),
          ) {
    if (userAgent != null) _dio.options.headers['User-Agent'] = userAgent;
  }

  final Dio _dio;

  Future<String> apiKey({
    required String url,
    required String username,
    required String password,
  }) async {
    final base = LidarrClient.normalizeBaseUrl(url);
    if (base.isEmpty) {
      throw const LidarrException('Enter the address of your Lidarr server');
    }

    final open = await _initialize(base);
    if (_key(open) case final key?) return key;

    if (_basicAuth(open)) {
      final basic = base64.encode(utf8.encode('$username:$password'));
      final reply = await _initialize(
        base,
        headers: {'Authorization': 'Basic $basic'},
      );
      if (_key(reply) case final key?) return key;
      throw _wrongLogin;
    }

    final cookie = await _formLogin(base, username, password);
    final reply = await _initialize(base, headers: {'Cookie': cookie});
    if (_key(reply) case final key?) return key;
    throw const LidarrException(
      "Signed in, but Lidarr didn't hand out its API key. "
      'Paste the key from Settings > General instead.',
    );
  }

  static const _wrongLogin = LidarrException(
    'Lidarr refused this username or password',
    statusCode: 401,
  );

  Future<Response<Object?>> _initialize(
    String base, {
    Map<String, String> headers = const {},
  }) => _call(
    () => _dio.get<Object?>(
      '$base/initialize.json',
      options: Options(
        headers: headers,
        followRedirects: false,
        validateStatus: (_) => true,
        responseType: ResponseType.plain,
      ),
    ),
  );

  Future<String> _formLogin(String base, String user, String password) async {
    final reply = await _call(
      () => _dio.post<Object?>(
        '$base/login',
        queryParameters: const {'returnUrl': '/'},
        data: {'username': user, 'password': password, 'rememberMe': 'on'},
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          followRedirects: false,
          validateStatus: (_) => true,
          responseType: ResponseType.plain,
        ),
      ),
    );
    final cookies = [
      for (final header in reply.headers['set-cookie'] ?? const <String>[])
        header.split(';').first.trim(),
    ].where((cookie) => cookie.contains('=')).toList();
    if (cookies.isEmpty) throw _wrongLogin;
    return cookies.join('; ');
  }

  static bool _basicAuth(Response<Object?> reply) =>
      reply.statusCode == 401 &&
      (reply.headers.value('www-authenticate') ?? '').toLowerCase().contains(
        'basic',
      );

  static String? _key(Response<Object?> reply) {
    if (reply.statusCode != 200) return null;
    final data = reply.data;
    try {
      final json = data is String ? jsonDecode(data) : data;
      if (json is Map && json['apiKey'] is String) {
        final key = (json['apiKey'] as String).trim();
        return key.isEmpty ? null : key;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  static Future<Response<Object?>> _call(
    Future<Response<Object?>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw LidarrException(
        error.type == DioExceptionType.badCertificate
            ? "Lidarr's certificate is not trusted"
            : "Can't reach Lidarr. Check the address.",
      );
    }
  }
}
