import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/services/album_cover_store.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

const _secretQueryKeys = {'ApiKey', 'api_key', 'X-Emby-Token', 't', 's', 'p'};

class DownloadService {
  DownloadService() {
    _forwardDownloaderLogs();
  }

  static var _forwardingLogs = false;

  static void _forwardDownloaderLogs() {
    if (_forwardingLogs || !kDebugMode) return;
    _forwardingLogs = true;
    hierarchicalLoggingEnabled = true;
    for (final name in const ['FileDownloader', 'DesktopDownloader']) {
      Logger(name)
        ..level = Level.ALL
        ..onRecord.listen(
          (record) => debugPrint('[Download] ${record.message}'),
        );
    }
  }

  static String _redacted(String url) {
    final uri = Uri.parse(url);
    return uri
        .replace(
          queryParameters: {
            for (final MapEntry(:key, :value) in uri.queryParameters.entries)
              key: _secretQueryKeys.contains(key) ? '***' : value,
          },
        )
        .toString();
  }

  final _covers = AlbumCoverStore();
  final _tasks = <String, DownloadTask>{};
  final _bdTasks = <String, bd.DownloadTask>{};

  Future<String> getDownloadDirectory() => DownloadPaths.init();

  Future<DownloadTask> downloadSong(
    LibraryItem song,
    MediaServerClient client, {
    required String deviceId,
    StreamPreference preference = StreamPreference.original,
  }) async {
    await getDownloadDirectory();
    final albumId = song.albumId;
    final albumSubdir = DownloadPaths.segment(
      albumId == null || albumId.isEmpty ? 'unknown' : albumId,
    );

    // Download through the same transcoding endpoint the player streams from,
    // so codecs the local player can't decode (e.g. ALAC on Android/ExoPlayer)
    // are fetched as a playable, still-lossless FLAC rather than the raw
    // original. The file extension must match the container that endpoint
    // actually returns. See [AudioStreamProfile].
    final resolved = await client.resolveStreamSource(
      song,
      playSessionId: 'download-$deviceId-${song.id}',
      target: StreamTargetProfile.download().withPreference(preference),
    );

    final fileName = DownloadPaths.fileName(song.id, resolved.outputContainer);
    final destination = DownloadPaths.songPath(albumSubdir, fileName)!;
    final albumDirectory = Directory(destination).parent;
    await albumDirectory.create(recursive: true);
    if (!await DownloadPaths.isResolvedWithinRoot(albumDirectory.path)) {
      throw UnsafePathException(destination, DownloadPaths.root!);
    }

    final task = DownloadTask(
      id: song.id,
      name: song.name,
      url: resolved.uri.toString(),
      destination: destination,
    );
    if (resolved.requiresTranscode) task.delivered = resolved.delivered;

    _tasks[song.id] = task;
    unawaited(_startDownload(task, albumSubdir, fileName));

    return task;
  }

  static const _externalDirectory = 'external';
  static const _extensions = {
    'audio/mpeg': 'mp3',
    'audio/mp3': 'mp3',
    'audio/flac': 'flac',
    'audio/x-flac': 'flac',
    'audio/ogg': 'ogg',
    'audio/opus': 'opus',
    'audio/mp4': 'm4a',
    'audio/x-m4a': 'm4a',
    'audio/aac': 'aac',
    'audio/wav': 'wav',
    'audio/x-wav': 'wav',
    'audio/webm': 'webm',
  };

  /// A track with no library copy. The app fetches it itself: its length is
  /// unknown, its type only known from the response, and its address carries
  /// credentials that must stay out of the system downloader's records.
  Future<DownloadTask> downloadExternal(LibraryItem song, Uri uri) async {
    await getDownloadDirectory();
    final destination = DownloadPaths.songPath(
      _externalDirectory,
      DownloadPaths.fileName(song.id, 'audio'),
    )!;
    final directory = Directory(destination).parent;
    await directory.create(recursive: true);
    if (!await DownloadPaths.isResolvedWithinRoot(directory.path)) {
      throw UnsafePathException(destination, DownloadPaths.root!);
    }
    final task = DownloadTask(
      id: song.id,
      name: song.name,
      url: uri.toString(),
      destination: destination,
    );
    _tasks[song.id] = task;
    unawaited(_fetchExternal(task, uri));
    return task;
  }

  Future<void> _fetchExternal(DownloadTask task, Uri uri) async {
    // Unknown until the response says how long the track is.
    task.progress.value = null;
    task.status.value = DownloadStatus.downloading;
    _directCancelled.remove(task.id);
    final partial = File('${task.destination}.part');
    String? failure;
    // One more try after a 502 or a broken connection, none for the rest.
    for (var attempt = 0; attempt < 2; attempt++) {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 20);
      var again = false;
      try {
        final response = await (await client.getUrl(uri)).close();
        final extension = _extensions[response.headers.contentType?.mimeType];
        if (response.statusCode != HttpStatus.ok) {
          failure = 'HTTP ${response.statusCode}';
          again = response.statusCode == HttpStatus.badGateway;
        } else if (extension == null) {
          failure = 'not an audio file';
        } else {
          var received = 0;
          final sink = partial.openWrite();
          try {
            await for (final chunk in response) {
              if (_directCancelled.contains(task.id)) break;
              sink.add(chunk);
              received += chunk.length;
              final total = response.contentLength;
              if (total > 0) {
                task.progress.value = (received / total).clamp(0, 1);
              }
            }
          } finally {
            await sink.close();
          }
          if (_directCancelled.contains(task.id)) {
            failure = 'cancelled';
          } else if (received == 0) {
            failure = 'empty response';
          } else {
            final base = p.withoutExtension(task.destination);
            final target = '$base.$extension';
            await partial.rename(target);
            task
              ..destination = target
              ..progress.value = 1
              ..status.value = DownloadStatus.completed;
            return;
          }
        }
      } on Object {
        // The error's text would carry the address.
        failure = 'network error';
        again = true;
      } finally {
        client.close(force: true);
      }
      if (partial.existsSync()) await partial.delete();
      if (!again || _directCancelled.contains(task.id)) break;
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    if (task.status.value == DownloadStatus.canceled) return;
    task
      ..failure = failure
      ..status.value = DownloadStatus.failed;
  }

  /// Set once the system downloader failed where the app's own download
  /// worked: for the rest of the session songs skip straight to the latter.
  static var _systemDownloaderBroken = false;

  /// Off on the desktop: the system downloader writes under the documents
  /// folder, while the desktop keeps downloads in a folder of its own.
  static var useSystemDownloader = true;

  Future<void> _startDownload(
    DownloadTask task,
    String albumSubdir,
    String fileName,
  ) async {
    task.status.value = DownloadStatus.downloading;

    if (_systemDownloaderBroken || !useSystemDownloader) {
      final direct = await fetchDirect(task);
      if (task.status.value == DownloadStatus.canceled) return;
      if (direct == null) {
        task.progress.value = 1;
        task.status.value = DownloadStatus.completed;
      } else {
        task.failure = 'app download: $direct';
        task.status.value = DownloadStatus.failed;
      }
      return;
    }

    final bdTask = bd.DownloadTask(
      taskId: task.id,
      url: task.url,
      filename: fileName,
      directory: 'music/$albumSubdir',
      baseDirectory: bd.BaseDirectory.applicationDocuments,
      allowPause: true,
      retries: 3,
    );

    _bdTasks[task.id] = bdTask;

    debugPrint(
      '[Download] Starting "${task.name}" → $fileName from ${_redacted(task.url)}',
    );

    final result = await bd.FileDownloader().download(
      bdTask,
      onProgress: (progress) {
        task.progress.value = progress;
        debugPrint(
          '[Download] "${task.name}": ${(progress * 100).toStringAsFixed(1)}%',
        );
      },
      onStatus: (status) {
        debugPrint('[Download] "${task.name}" status: $status');
        switch (status) {
          case bd.TaskStatus.running:
            task.status.value = DownloadStatus.downloading;
          case bd.TaskStatus.paused:
            task.status.value = DownloadStatus.paused;
          case bd.TaskStatus.failed:
          case bd.TaskStatus.notFound:
            // Settled below, once the result carries the reason.
            break;
          case bd.TaskStatus.canceled:
            task.status.value = DownloadStatus.canceled;
          case bd.TaskStatus.complete:
            task.progress.value = 1;
            task.status.value = DownloadStatus.completed;
          default:
            break;
        }
      },
    );

    debugPrint(
      '[Download] "${task.name}" finished with result: ${result.status} (exception: ${result.exception})',
    );

    // Ensure final state is set after await returns
    if (result.status == bd.TaskStatus.complete) {
      task.progress.value = 1;
      task.status.value = DownloadStatus.completed;
    } else if (result.status == bd.TaskStatus.failed ||
        result.status == bd.TaskStatus.notFound) {
      final reason = _describe(result);
      debugPrint('[Download] "${task.name}" system downloader: $reason');
      // The app's own HTTP stack is what streaming uses; when the system
      // downloader gives up, fetch the file through it instead.
      final direct = await fetchDirect(task);
      if (direct == null) {
        _systemDownloaderBroken = true;
        task.progress.value = 1;
        task.status.value = DownloadStatus.completed;
      } else if (task.status.value != DownloadStatus.canceled) {
        task.failure = 'system downloader: $reason; app download: $direct';
        task.status.value = DownloadStatus.failed;
      }
    }
  }

  final _directCancelled = <String>{};

  static Completer<void>? _hold;

  /// Pauses the app's own downloads mid-file, until [release].
  static void hold() => _hold ??= Completer<void>();

  static void release() {
    final hold = _hold;
    _hold = null;
    hold?.complete();
  }

  /// Downloads [task] with dart:io into its destination. Returns null on
  /// success, otherwise why it failed.
  @visibleForTesting
  Future<String?> fetchDirect(DownloadTask task, {bool retried = false}) async {
    _directCancelled.remove(task.id);
    var held = false;
    final target = File(task.destination);
    final partial = File('${task.destination}.part');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(Uri.parse(task.url));
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        return 'HTTP ${response.statusCode}';
      }
      final total = response.contentLength;
      var received = 0;
      await partial.parent.create(recursive: true);
      final sink = partial.openWrite();
      try {
        await for (final chunk in response) {
          if (_directCancelled.contains(task.id)) {
            await sink.close();
            if (partial.existsSync()) await partial.delete();
            return 'cancelled';
          }
          if (_hold case final hold?) {
            held = true;
            await hold.future;
          }
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) task.progress.value = (received / total).clamp(0, 1);
        }
      } finally {
        await sink.close();
      }
      if (received == 0) return 'empty response';
      await partial.rename(target.path);
      return null;
    } on Object catch (error) {
      if (partial.existsSync()) await partial.delete();
      // A long pause can outlast the server's patience: start over once.
      if (held && !retried && !_directCancelled.contains(task.id)) {
        client.close(force: true);
        return fetchDirect(task, retried: true);
      }
      return '$error';
    } finally {
      client.close(force: true);
    }
  }

  static String _describe(bd.TaskStatusUpdate result) {
    final exception = result.exception;
    final code = result.responseStatusCode;
    final body = result.responseBody?.trim();
    return [
      if (result.status == bd.TaskStatus.notFound) 'server said not found',
      if (exception is bd.TaskHttpException)
        'server answered HTTP ${exception.httpResponseCode}'
      else if (exception != null)
        '${exception.exceptionType}: ${exception.description}',
      if (code != null && exception is! bd.TaskHttpException) 'HTTP $code',
      if (body != null && body.isNotEmpty)
        body.length > 120 ? '${body.substring(0, 120)}…' : body,
      if (exception == null && code == null)
        'no reason given (${result.status.name})',
    ].join(' · ');
  }

  Future<File?> downloadAlbumCover(String albumId, Uri? uri) =>
      _covers.ensure(albumId, uri);

  Future<void> pauseDownload(String id) async {
    final bdTask = _bdTasks[id];
    if (bdTask != null) {
      await bd.FileDownloader().pause(bdTask);
    }
  }

  Future<void> resumeDownload(String id) async {
    final bdTask = _bdTasks[id];
    if (bdTask != null) {
      await bd.FileDownloader().resume(bdTask);
    }
  }

  Future<void> cancelAll() async {
    for (final id in [..._tasks.keys]) {
      await cancelDownload(id);
    }
  }

  Future<void> cancelDownload(String id) async {
    final task = _tasks[id];
    if (task != null) {
      _directCancelled.add(id);
      final bdTask = _bdTasks.remove(id);
      if (bdTask != null) {
        await bd.FileDownloader().cancelTasksWithIds([id]);
      }
      task.status.value = DownloadStatus.canceled;
      File(task.destination).delete().ignore();
      _tasks.remove(id);
    }
  }
}
