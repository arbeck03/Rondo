import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/dio_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Notices when the server goes away and when it is back.
///
/// A phone asks again when the network changes or the app returns to the
/// front. A computer keeps its cable and its window for days, so here a
/// request that got no answer is the sign to ask, and while the server is
/// away it is asked every [ServerWatch.retry].
final serverWatchProvider = Provider<void>((ref) {
  final watch = ServerWatch(
    // Offline mode promises that nothing is asked.
    refresh: () async {
      if (ref.read(manualOfflineProvider)) return;
      await ref.read(connectivityProvider.notifier).refresh();
    },
  );
  final dio = ref.watch(dioProvider)..interceptors.add(watch);
  ref
    ..listen(
      connectivityProvider,
      (_, online) => watch.away = !online,
      fireImmediately: true,
    )
    ..onDispose(() {
      dio.interceptors.remove(watch);
      watch.dispose();
    });
});

class ServerWatch extends Interceptor {
  ServerWatch({required this.refresh});

  static const retry = Duration(seconds: 20);

  /// Many requests fail together; one question is enough.
  static const pause = Duration(seconds: 5);

  final Future<void> Function() refresh;
  Timer? _retry;
  Timer? _pause;

  // ignore: avoid_setters_without_getters
  set away(bool away) {
    if (!away) {
      _retry?.cancel();
      _retry = null;
      return;
    }
    _retry ??= Timer.periodic(retry, (_) => unawaited(refresh()));
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final unanswered = switch (err.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => true,
      DioExceptionType.unknown => err.response == null,
      // A proxy in front of the server answers for it.
      DioExceptionType.badResponse => const {
        502,
        503,
        504,
      }.contains(err.response?.statusCode),
      _ => false,
    };
    if (unanswered && !(_pause?.isActive ?? false)) {
      _pause = Timer(pause, () {});
      unawaited(refresh());
    }
    handler.next(err);
  }

  void dispose() {
    _retry?.cancel();
    _pause?.cancel();
  }
}
