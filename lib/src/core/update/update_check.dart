import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/http/user_agent.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A release newer than the running app.
@immutable
class AvailableUpdate {
  const AvailableUpdate({required this.version, required this.url});

  final String version;

  /// The release page, where the downloads are.
  final Uri url;
}

enum UpdateCheckStatus { idle, checking, upToDate, available, failed }

@immutable
class UpdateCheckState {
  const UpdateCheckState({
    this.status = UpdateCheckStatus.idle,
    this.update,
    this.automatic = true,
    this.dismissed,
  });

  final UpdateCheckStatus status;
  final AvailableUpdate? update;

  /// Whether the app checks by itself once a day.
  final bool automatic;

  /// The version whose notice on Home was closed.
  final String? dismissed;

  /// Whether Home shows the notice (`D-States`, Home notices).
  bool get showNotice =>
      status == UpdateCheckStatus.available &&
      update != null &&
      update!.version != dismissed;

  UpdateCheckState copyWith({
    UpdateCheckStatus? status,
    AvailableUpdate? update,
    bool? automatic,
    String? dismissed,
  }) => UpdateCheckState(
    status: status ?? this.status,
    update: update ?? this.update,
    automatic: automatic ?? this.automatic,
    dismissed: dismissed ?? this.dismissed,
  );
}

/// Whether [latest] ("v1.2.0", "1.10.3+5") is a newer version than
/// [current]. Numbers are compared part by part; build numbers and
/// pre-release tags are ignored.
bool isNewerVersion(String latest, String current) {
  List<int> parts(String version) {
    final core = version
        .trim()
        .replaceFirst(RegExp('^[vV]'), '')
        .split(RegExp('[+-]'))
        .first;
    return [for (final part in core.split('.')) int.tryParse(part) ?? 0];
  }

  final a = parts(latest);
  final b = parts(current);
  for (var i = 0; i < a.length || i < b.length; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

/// Flatpak updates through its own store, so the app doesn't check there.
bool get updateCheckAvailable =>
    !kIsWeb &&
    (Platform.isLinux || Platform.isWindows || Platform.isMacOS) &&
    !Platform.environment.containsKey('FLATPAK_ID');

/// Asks GitHub for the latest release of Rondo: once a day while
/// automatic checks are on (Settings › Desktop), or when asked.
class UpdateCheckNotifier extends StateNotifier<UpdateCheckState> {
  UpdateCheckNotifier({Dio? dio, String? currentVersion})
    : _dio = dio ?? Dio(),
      _current = currentVersion,
      super(const UpdateCheckState()) {
    unawaited(_start());
  }

  static const automaticKey = 'desktop.updateCheck';
  static const checkedAtKey = 'desktop.updateCheckedAt';
  static const latestKey = 'desktop.updateLatest';
  static const latestUrlKey = 'desktop.updateLatestUrl';
  static const dismissedKey = 'desktop.updateDismissed';
  static final Uri latestReleaseUrl = Uri.parse(
    'https://api.github.com/repos/'
    '${AppIdentity.projectUrl.split('github.com/').last}/releases/latest',
  );

  final Dio _dio;
  final String? _current;

  String get _version => _current ?? appInfo.version;

  Future<void> _start() async {
    final prefs = await SharedPreferences.getInstance();
    final automatic = prefs.getBool(automaticKey) ?? true;
    if (!mounted) return;
    // A newer version found by an earlier check, until the next one.
    final latest = prefs.getString(latestKey);
    final url = prefs.getString(latestUrlKey);
    state = latest != null && url != null && isNewerVersion(latest, _version)
        ? UpdateCheckState(
            status: UpdateCheckStatus.available,
            update: AvailableUpdate(version: latest, url: Uri.parse(url)),
            automatic: automatic,
            dismissed: prefs.getString(dismissedKey),
          )
        : state.copyWith(
            automatic: automatic,
            dismissed: prefs.getString(dismissedKey),
          );
    if (!automatic || !updateCheckAvailable) return;
    final last = DateTime.fromMillisecondsSinceEpoch(
      prefs.getInt(checkedAtKey) ?? 0,
    );
    if (DateTime.now().difference(last) < const Duration(days: 1)) return;
    await check();
  }

  Future<void> setAutomatic({required bool automatic}) async {
    state = state.copyWith(automatic: automatic);
    await (await SharedPreferences.getInstance()).setBool(
      automaticKey,
      automatic,
    );
  }

  /// Hides Home's notice for this version; a newer one shows it again.
  Future<void> dismiss() async {
    final version = state.update?.version;
    if (version == null) return;
    state = state.copyWith(dismissed: version);
    await (await SharedPreferences.getInstance()).setString(
      dismissedKey,
      version,
    );
  }

  Future<void> check() async {
    if (state.status == UpdateCheckStatus.checking) return;
    state = state.copyWith(status: UpdateCheckStatus.checking);
    try {
      final response = await _dio.getUri<Map<String, dynamic>>(
        latestReleaseUrl,
        options: Options(
          headers: {
            'Accept': 'application/vnd.github+json',
            'User-Agent': rondoUserAgent(),
          },
          receiveTimeout: const Duration(seconds: 20),
          // 404: no release published yet, so nothing newer.
          validateStatus: (status) => status == 200 || status == 404,
        ),
      );
      final body = response.statusCode == 404
          ? const <String, dynamic>{}
          : response.data ?? const {};
      final tag = body['tag_name'] as String? ?? '';
      final page = body['html_url'] as String?;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(checkedAtKey, DateTime.now().millisecondsSinceEpoch);
      final newer = tag.isNotEmpty && isNewerVersion(tag, _version);
      final update = newer
          ? AvailableUpdate(
              version: tag.replaceFirst(RegExp('^[vV]'), ''),
              url: Uri.parse(page ?? '${AppIdentity.projectUrl}/releases'),
            )
          : null;
      if (update != null) {
        await prefs.setString(latestKey, update.version);
        await prefs.setString(latestUrlKey, update.url.toString());
      } else {
        await prefs.remove(latestKey);
        await prefs.remove(latestUrlKey);
      }
      if (!mounted) return;
      state = update != null
          ? UpdateCheckState(
              status: UpdateCheckStatus.available,
              automatic: state.automatic,
              update: update,
              dismissed: state.dismissed,
            )
          : UpdateCheckState(
              status: UpdateCheckStatus.upToDate,
              automatic: state.automatic,
              dismissed: state.dismissed,
            );
    } on Object catch (error) {
      debugPrint('[Update] check failed: $error');
      if (mounted) state = state.copyWith(status: UpdateCheckStatus.failed);
    }
  }
}

final updateCheckProvider =
    StateNotifierProvider<UpdateCheckNotifier, UpdateCheckState>(
      (ref) => UpdateCheckNotifier(),
    );
