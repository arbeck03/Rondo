import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/http/user_agent.dart';
import 'package:jplayer/src/core/update/app_release.dart';
import 'package:jplayer/src/core/update/update_platform.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where new versions are announced. Release builds set it with
/// `--dart-define=UPDATE_URL=https://…/update.json`; without it the app has
/// no update check at all.
const appUpdateUrl = String.fromEnvironment('UPDATE_URL');

enum UpdatePhase {
  idle,
  checking,
  upToDate,
  available,
  downloading,

  /// Handed to Android, which asks or installs.
  installing,
}

@immutable
class AppUpdateState {
  const AppUpdateState({
    this.enabled = false,
    this.phase = UpdatePhase.idle,
    this.release,
    this.progress = 0,
    this.error,
    this.notify = true,
    this.dismissed,
  });

  /// Whether this build has an update check.
  final bool enabled;
  final UpdatePhase phase;

  /// The newer version, once found.
  final AppRelease? release;

  /// 0 to 1 while downloading.
  final double progress;

  /// Why the last check, download or installation failed.
  final String? error;

  /// Whether the phone checks in the background and notifies.
  final bool notify;

  /// The announcement whose banner was closed.
  final String? dismissed;

  bool get busy =>
      phase == UpdatePhase.downloading || phase == UpdatePhase.installing;

  bool get showBanner => release != null && release!.id != dismissed;

  AppUpdateState copyWith({
    UpdatePhase? phase,
    AppRelease? Function()? release,
    double? progress,
    String? Function()? error,
    bool? notify,
    String? dismissed,
  }) => AppUpdateState(
    enabled: enabled,
    phase: phase ?? this.phase,
    release: release == null ? this.release : release(),
    progress: progress ?? this.progress,
    error: error == null ? this.error : error(),
    notify: notify ?? this.notify,
    dismissed: dismissed ?? this.dismissed,
  );
}

/// Finds, downloads and installs new versions of the app.
class AppUpdateNotifier extends StateNotifier<AppUpdateState> {
  AppUpdateNotifier({
    String url = appUpdateUrl,
    Dio? dio,
    UpdatePlatform? platform,
    int? versionCode,
    Future<Directory> Function()? cacheDirectory,
  }) : _url = url.isEmpty ? null : Uri.parse(url),
       _dio = dio ?? Dio(),
       _platform = platform ?? UpdatePlatform(),
       _versionCode = versionCode,
       _cacheDirectory = cacheDirectory ?? getApplicationCacheDirectory,
       super(
         AppUpdateState(
           enabled: url.isNotEmpty && (platform ?? UpdatePlatform()).supported,
         ),
       );

  static const notifyKey = 'update.notify';
  static const dismissedKey = 'update.dismissed';

  /// Coming back to the app checks again after this long.
  static const checkEvery = Duration(minutes: 15);

  static const installPatience = Duration(seconds: 30);

  final Uri? _url;
  final Dio _dio;
  final UpdatePlatform _platform;
  final int? _versionCode;
  final Future<Directory> Function() _cacheDirectory;
  Future<void>? _started;
  Future<void>? _checking;
  DateTime? _checkedAt;
  CancelToken? _cancel;
  Timer? _installWait;

  int get _installed => _versionCode ?? int.tryParse(appInfo.buildNumber) ?? 0;

  /// Reads the settings, starts the background check and looks for a new
  /// version. [onLaunch] gets what a tapped notification asks for.
  Future<void> start({required void Function(UpdateLaunch) onLaunch}) async {
    if (!state.enabled) return;
    Future<void> takeLaunch() async {
      final launch = await _platform.takeLaunch();
      if (launch != null) onLaunch(launch);
    }

    _platform.listen(
      onLaunched: () => unawaited(takeLaunch()),
      onAnnounced: () => unawaited(check()),
      onInstallFailed: _installFailed,
    );
    await (_started ??= _readSettings());
    await takeLaunch();
    await check();
  }

  Future<void> _readSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    state = state.copyWith(
      notify: prefs.getBool(notifyKey) ?? true,
      dismissed: prefs.getString(dismissedKey),
    );
    await _platform.schedule(state.notify && !_paused ? _url : null);
    if (state.notify) await _platform.askPermission();
  }

  bool _paused = false;

  /// Everything but the server is cut off: Android's own check stops too.
  Future<void> pause({required bool paused}) async {
    if (!state.enabled || paused == _paused) return;
    _paused = paused;
    await _started;
    await _platform.schedule(state.notify && !paused ? _url : null);
  }

  Future<void> setNotify({required bool notify}) async {
    state = state.copyWith(notify: notify);
    await (await SharedPreferences.getInstance()).setBool(notifyKey, notify);
    await _platform.schedule(notify && !_paused ? _url : null);
    if (notify) await _platform.askPermission(again: true);
  }

  /// The app is in front again.
  Future<void> resumed() async {
    if (state.phase == UpdatePhase.installing) {
      // Back from Android's dialog. A finished update closes the app; if it
      // is still here after a while, offer the button again.
      _installWait?.cancel();
      _installWait = Timer(installPatience, () {
        if (state.phase == UpdatePhase.installing) _failed(null);
      });
      return;
    }
    final last = _checkedAt;
    if (last == null || DateTime.now().difference(last) < checkEvery) return;
    await check();
  }

  /// Looks for a newer version. A running check is joined, a running
  /// download left alone.
  Future<void> check() {
    if (!state.enabled || state.busy || _paused) return Future.value();
    return _checking ??= _check().whenComplete(() => _checking = null);
  }

  Future<void> _check() async {
    final known = state.release;
    if (known == null) state = state.copyWith(phase: UpdatePhase.checking);
    state = state.copyWith(error: () => null);
    try {
      final response = await _dio.getUri<String>(
        _url!,
        options: Options(
          responseType: ResponseType.plain,
          headers: {
            'User-Agent': rondoUserAgent(),
            'Cache-Control': 'no-cache',
          },
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          // 404: nothing is announced.
          validateStatus: (status) => status == 200 || status == 404,
        ),
      );
      _checkedAt = DateTime.now();
      final release = response.statusCode == 404
          ? null
          : AppRelease.fromJson(
              jsonDecode(response.data!) as Map<String, dynamic>,
              source: _url,
            );
      if (!mounted || state.busy) return;
      final newer = release != null && release.versionCode > _installed;
      state = state.copyWith(
        phase: newer ? UpdatePhase.available : UpdatePhase.upToDate,
        release: () => newer ? release : null,
      );
      if (!newer) await _cleanUp();
    } on Object catch (error) {
      debugPrint('[Update] check failed: $error');
      if (!mounted || state.busy) return;
      state = state.copyWith(
        phase: known == null ? UpdatePhase.idle : UpdatePhase.available,
        error: () => 'Could not check for updates. Try again later.',
      );
    }
  }

  /// Closes the banner until the next announcement.
  Future<void> dismiss() async {
    final id = state.release?.id;
    if (id == null) return;
    state = state.copyWith(dismissed: id);
    await _platform.seen(id);
    await (await SharedPreferences.getInstance()).setString(dismissedKey, id);
  }

  /// The user opened the update sheet: no notification about it any more.
  Future<void> seen() async {
    final id = state.release?.id;
    if (id != null) await _platform.seen(id);
  }

  /// Downloads the new version and hands it to Android.
  Future<void> install() async {
    final release = state.release;
    if (release == null || state.busy) return;
    state = state.copyWith(
      phase: UpdatePhase.downloading,
      progress: 0,
      error: () => null,
    );
    unawaited(_platform.seen(release.id));
    final cancel = _cancel = CancelToken();
    try {
      final apk = await _download(release, cancel);
      if (!mounted) return;
      state = state.copyWith(phase: UpdatePhase.installing, progress: 1);
      await _platform.install(apk.path);
    } on Object catch (error) {
      if (error is DioException && error.type == DioExceptionType.cancel) {
        _failed(null);
        return;
      }
      debugPrint('[Update] failed: $error');
      _failed(switch (error) {
        DioException() =>
          'The download stopped. Check the connection and try again.',
        _DamagedDownload() => 'The download was damaged. Try again.',
        FileSystemException() =>
          'The update could not be saved. Check the free space on the phone.',
        PlatformException(:final message?) => message,
        _ => 'The update could not be installed.',
      });
    } finally {
      _cancel = null;
    }
  }

  void cancelDownload() => _cancel?.cancel();

  void _installFailed(String message, {required bool cancelled}) =>
      _failed(cancelled ? null : message);

  void _failed(String? error) {
    _installWait?.cancel();
    if (!mounted) return;
    state = state.copyWith(
      phase: state.release == null ? UpdatePhase.idle : UpdatePhase.available,
      progress: 0,
      error: () => error,
    );
  }

  Future<Directory> _directory() async =>
      Directory(path.join((await _cacheDirectory()).path, 'app_update'));

  Future<File> _download(AppRelease release, CancelToken cancel) async {
    final directory = await _directory();
    final apk = File(
      path.join(directory.path, 'rondo-${release.versionCode}.apk'),
    );
    // Downloaded before, but not installed.
    if (apk.existsSync() && await _matches(apk, release)) return apk;
    await _cleanUp();
    await directory.create(recursive: true);
    final part = File('${apk.path}.part');
    var shown = 0;
    await _dio.downloadUri(
      release.url,
      part.path,
      cancelToken: cancel,
      options: Options(
        headers: {'User-Agent': rondoUserAgent()},
        receiveTimeout: const Duration(seconds: 30),
      ),
      onReceiveProgress: (received, _) {
        final percent = (received * 100 / release.size).floor().clamp(0, 100);
        if (percent == shown || !mounted) return;
        shown = percent;
        state = state.copyWith(progress: percent / 100);
      },
    );
    if (!await _matches(part, release)) {
      await part.delete();
      throw const _DamagedDownload();
    }
    return part.rename(apk.path);
  }

  Future<bool> _matches(File file, AppRelease release) async {
    if (await file.length() != release.size) return false;
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString() == release.sha256;
  }

  /// Removes downloaded APKs.
  Future<void> _cleanUp() async {
    try {
      final directory = await _directory();
      if (directory.existsSync()) await directory.delete(recursive: true);
    } on Object catch (error) {
      debugPrint('[Update] clean-up failed: $error');
    }
  }

  @override
  void dispose() {
    _cancel?.cancel();
    _installWait?.cancel();
    super.dispose();
  }
}

class _DamagedDownload implements Exception {
  const _DamagedDownload();
}

final appUpdateProvider =
    StateNotifierProvider<AppUpdateNotifier, AppUpdateState>(
      (ref) => AppUpdateNotifier(),
    );
