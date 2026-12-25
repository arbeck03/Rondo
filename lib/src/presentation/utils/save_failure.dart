import 'package:dio/dio.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/data/api/subsonic/subsonic_api.dart';
import 'package:jplayer/src/data/backend/media_server_exception.dart';
import 'package:jplayer/src/data/backend/subsonic/offline_edits_client.dart';

/// Why a playlist could not be saved, in words for the person who made it.
String saveFailureText(S s, Object error) {
  if (error is OfflineException || isServerAway(error)) {
    return s.saveServerSilent;
  }
  final known = switch (error) {
    final MediaServerException error => error,
    final DioException error => MediaServerException.fromDio(error),
    _ => null,
  };
  if (known?.isUnauthorized ?? false) return s.saveNotAllowed;
  final reason = _reasonOf(error);
  return reason == null
      ? s.saveServerRefused
      : s.saveServerRefusedBecause(reason);
}

/// What the server gave as the reason, else the number of its answer.
String? _reasonOf(Object error) {
  if (error is! DioException) return null;
  final response = error.response;
  final envelope = SubsonicApi.envelopeOf(response?.data);
  final said = switch (envelope?['error']) {
    {'message': final String message} when message.trim().isNotEmpty =>
      message.trim(),
    _ => null,
  };
  return said ?? (response?.statusCode)?.toString();
}
