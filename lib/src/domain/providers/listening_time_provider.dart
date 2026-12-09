import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_stats.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/core/scrobbling/scrobbler.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';

/// A user's ListenBrainz listens, downloaded once per app run and topped up
/// with new ones on each request. ListenBrainz's own statistics only count
/// plays, so listening time is added up here from the listens' lengths.
class ListenHistory {
  ListenHistory(
    this._client, {
    required this.userName,
    required this.apiUrl,
    this.token,
    @visibleForTesting Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  static const _pageSize = 1000;
  static const _maxAttempts = 5;

  final ListenBrainzClient _client;
  final String userName;
  final String apiUrl;
  final String? token;
  final Future<void> Function(Duration) _wait;

  /// Newest first.
  final List<HistoryListen> _listens = [];

  var _reachedStart = false;
  Future<void> _work = Future<void>.value();

  /// Every listen since [start] (UTC), or all of them when it is null.
  Future<List<HistoryListen>> since(DateTime? start) {
    final from = start == null ? null : start.millisecondsSinceEpoch ~/ 1000;
    final run = _work.then((_) => _load(from));
    _work = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<List<HistoryListen>> _load(int? from) async {
    await _fetchNewer();
    while (!_reachedStart &&
        (from == null || _listens.isEmpty || _listens.last.listenedAt > from)) {
      final page = await _page(
        _listens.isEmpty ? null : _listens.last.listenedAt,
      );
      _listens.addAll(page);
      if (page.length < _pageSize) _reachedStart = true;
    }
    return [
      for (final listen in _listens)
        if (from == null || listen.listenedAt >= from) listen,
    ];
  }

  /// Listens sent since the last download, newest first.
  Future<void> _fetchNewer() async {
    if (_listens.isEmpty) return;
    final newest = _listens.first.listenedAt;
    final fresh = <HistoryListen>[];
    int? before;
    while (true) {
      final page = await _page(before);
      final newer = [
        for (final listen in page)
          if (listen.listenedAt > newest) listen,
      ];
      fresh.addAll(newer);
      if (newer.length < page.length || page.length < _pageSize) break;
      before = page.last.listenedAt;
    }
    _listens.insertAll(0, fresh);
  }

  Future<List<HistoryListen>> _page(int? before) async {
    for (var attempt = 1; ; attempt++) {
      try {
        final json = await _client.userListens(
          userName,
          maxTs: before,
          token: token,
          apiUrl: apiUrl,
        );
        return [
          for (final entry in json) ?HistoryListen.fromJson(entry),
        ];
      } on ScrobbleException catch (error) {
        if (error.statusCode != 429 || attempt >= _maxAttempts) rethrow;
        await _wait(error.retryAfter ?? const Duration(seconds: 2));
      }
    }
  }
}

final listenHistoryProvider = Provider<ListenHistory?>((ref) {
  final account = ref.watch(listenBrainzAccountProvider);
  final userName = account.userName;
  if (userName == null || userName.isEmpty) return null;
  return ListenHistory(
    ref.watch(listenBrainzStatsClientProvider),
    userName: userName,
    apiUrl: account.apiUrl,
    token: account.isConnected ? account.token : null,
  );
});

/// Time listened per artist in a period, counted from the listens
/// themselves; null when no account is connected.
final AutoDisposeFutureProviderFamily<ListeningTime?, StatsRange>
artistListeningTimeProvider = FutureProvider.autoDispose
    .family<ListeningTime?, StatsRange>((ref, range) async {
      final history = ref.watch(listenHistoryProvider);
      if (history == null) return null;
      final start = range == StatsRange.allTime
          ? null
          : statsPeriodStart(range, DateTime.now().toUtc());
      final listens = await history.since(start);
      final link = ref.keepAlive();
      final timer = Timer(const Duration(minutes: 30), link.close);
      ref.onDispose(timer.cancel);
      return listeningTimeOf(listens);
    });
