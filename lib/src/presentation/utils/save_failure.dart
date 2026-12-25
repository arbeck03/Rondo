import 'package:dio/dio.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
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
  return known?.isUnauthorized ?? false
      ? s.saveNotAllowed
      : s.saveServerRefused;
}
