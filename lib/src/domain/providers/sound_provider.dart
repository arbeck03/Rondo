import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/drift/sound_data.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/data/sound/sound_client.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

/// Asks this server for the songs' sound; null when it can't have any. Tests
/// put their own in its place.
final soundClientProvider = Provider<SoundClient?>((ref) {
  final baseUrl = ref.watch(baseUrlProvider);
  final user = ref.watch(currentUserProvider);
  if (ref.watch(currentServerTypeProvider) != ServerType.subsonic ||
      baseUrl == null ||
      user == null) {
    return null;
  }
  final account = SubsonicCredentials.decode(
    username: user.userId,
    encodedToken: user.token,
  );
  if (account == null) return null;
  final plain = account.password;
  return SoundClient(
    ref.watch(dioProvider),
    baseUrl: baseUrl,
    credentials: plain == null
        ? account
        : SubsonicCredentials.fromPassword(
            username: account.username,
            password: plain,
          ),
  );
});

/// The sound of the library's songs, from the copy on this phone; null while
/// there is none. The server is asked for a newer one at most once a day.
class SoundNotifier extends StateNotifier<SoundData?> {
  SoundNotifier(this._ref, {required String serverId})
    : _name = 'sound-${serverId.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_')}',
      super(null) {
    ready = serverId.isEmpty ? Future.value() : _load();
  }

  static const checkEvery = Duration(days: 1);
  static const _retryAfter = Duration(hours: 1);

  /// Without Wi-Fi for this long, mobile data does.
  static const _patience = Duration(days: 3);

  final Ref _ref;
  final String _name;
  String? _etag;
  DateTime? _nextCheck;
  DateTime? _waitingSince;
  Future<void>? _checking;

  /// Once the stored copy is read.
  late final Future<void> ready;

  Future<File> _file(String extension) async {
    final folder = await _ref.read(recommendationsDirectoryProvider);
    return File('${folder.path}/$_name.$extension');
  }

  Future<void> _load() async {
    try {
      final about = await _file('json');
      if (about.existsSync()) {
        final json = jsonDecode(await about.readAsString()) as Map;
        _etag = json['etag'] as String?;
        _nextCheck = DateTime.tryParse(json['next'] as String? ?? '');
        _waitingSince = DateTime.tryParse(json['waiting'] as String? ?? '');
      }
      final file = await _file('bin');
      if (!file.existsSync()) {
        _etag = null;
        return;
      }
      final data = await compute(
        SoundData.parse,
        await file.readAsBytes(),
        debugLabel: 'sound',
      );
      if (mounted) state = data;
    } on Object catch (error) {
      debugPrint('[Sound] stored copy unreadable: ${error.runtimeType}');
      _etag = null;
      _nextCheck = null;
    }
  }

  /// Asks the server when a day has passed since the last time.
  Future<void> checkIfDue() =>
      _checking ??= _check().whenComplete(() => _checking = null);

  Future<void> _check() async {
    await ready;
    if (!mounted || _ref.read(isOfflineProvider)) return;
    final client = _ref.read(soundClientProvider);
    if (client == null) return;
    final now = _ref.read(clockProvider)();
    if (_nextCheck?.isAfter(now) ?? false) return;
    if (_ref.read(networkTypeProvider) == NetworkType.cellular) {
      final since = _waitingSince;
      if (since == null) {
        _waitingSince = now;
        return _remember();
      }
      if (now.difference(since) < _patience) return;
    }
    final answer = await client.fetch(etag: state == null ? null : _etag);
    if (!mounted) return;
    var next = checkEvery;
    switch (answer) {
      case SoundNotInstalled():
        await _forget();
      case SoundRefused():
      case SoundUnchanged():
        break;
      case SoundUnavailable(:final retryAfter):
        next = retryAfter ?? _retryAfter;
      case SoundFile(:final bytes, :final etag):
        try {
          final data = await compute(SoundData.parse, bytes);
          // Written beside the old one and then put in its place: vectors,
          // moods and what is worked out from them change together.
          final file = await _file('bin');
          final fresh = File('${file.path}.new');
          await fresh.writeAsBytes(bytes, flush: true);
          await fresh.rename(file.path);
          _etag = etag;
          if (mounted) state = data;
          debugPrint('[Sound] ${data.length} songs');
        } on SoundDataException catch (error) {
          // Yesterday's stays; tomorrow's may be whole again.
          debugPrint('[Sound] file refused: ${error.message}');
        } on FileSystemException catch (error) {
          debugPrint('[Sound] file not saved: ${error.runtimeType}');
          next = _retryAfter;
        }
    }
    _waitingSince = null;
    _nextCheck = now.add(next);
    await _remember();
  }

  Future<void> _forget() async {
    _etag = null;
    if (mounted) state = null;
    try {
      final file = await _file('bin');
      if (file.existsSync()) await file.delete();
    } on FileSystemException catch (error) {
      debugPrint('[Sound] file not removed: ${error.runtimeType}');
    }
  }

  Future<void> _remember() async {
    try {
      await (await _file('json')).writeAsString(
        jsonEncode({
          'etag': _etag,
          'next': _nextCheck?.toIso8601String(),
          'waiting': _waitingSince?.toIso8601String(),
        }),
      );
    } on Object catch (error) {
      debugPrint('[Sound] state not saved: ${error.runtimeType}');
    }
  }
}

final soundProvider = StateNotifierProvider<SoundNotifier, SoundData?>(
  (ref) => SoundNotifier(
    ref,
    serverId: ref.watch(currentServerIdProvider) ?? '',
  ),
);

/// Keeps [soundProvider] up to date while the app runs: looks when it starts,
/// when Wi-Fi or the server comes back, and now and then.
final soundUpdatesProvider = Provider<void>((ref) {
  final sound = ref.watch(soundProvider.notifier);
  void look() => unawaited(sound.checkIfDue());
  ref
    ..listen(networkTypeProvider, (_, _) => look())
    ..listen(isOfflineProvider, (_, _) => look())
    ..listen(soundClientProvider, (_, _) => look());
  final timer = Timer.periodic(const Duration(hours: 1), (_) => look());
  ref.onDispose(timer.cancel);
  look();
});
