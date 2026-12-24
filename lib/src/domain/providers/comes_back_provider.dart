import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/clock_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Countries where winter is in July.
const _southern = {
  'AR', 'AU', 'BO', 'BW', 'CL', 'LS', 'MG', 'MU', 'MZ', 'NA', 'NZ', 'PE', //
  'PY', 'SZ', 'UY', 'ZA', 'ZM', 'ZW',
};

/// The albums due another listen, worked out once a day and then kept.
class ComesBackNotifier extends AsyncNotifier<List<ComeBack>> {
  static const _dueKey = 'due';
  static const _withKey = 'with';

  /// How many albums that go with today's listening join the list.
  static const _withLimit = 2;

  @override
  Future<List<ComeBack>> build() async {
    final day = ref.watch(currentDayProvider);
    final userId = ref.watch(currentUserProvider.select((u) => u?.userId));
    if (userId == null) return const [];
    final key = 'comes_back.${ref.watch(currentServerIdProvider)}.$userId';
    final prefs = await ref.watch(sharedPreferencesProvider.future);

    var due = <ComeBack>[];
    var goes = <ComeBack>[];
    var known = false;
    try {
      if (jsonDecode(prefs.getString(key) ?? '{}')
          case final Map<String, dynamic> stored when stored['day'] == day) {
        due = _read(stored[_dueKey]);
        goes = _read(stored[_withKey]);
        known = true;
      }
    } on Object catch (error) {
      debugPrint('[ComesBack] stored list unreadable: $error');
    }
    if (known && goes.isNotEmpty) return _merge(due, goes);

    final history = await ref.watch(listeningHistoryProvider.future);
    if (history.plays.isEmpty) return _merge(due, goes);
    final now = ref.read(clockProvider)();
    final country = PlatformDispatcher.instance.locale;
    final rules = ComesBackRules(
      albums: history.albums,
      plays: history.plays,
      now: now,
      southern: _southern.contains(country.countryCode),
    );
    if (!known) due = arrangeComeBacks(rules.due());
    final today = DateTime(now.year, now.month, now.day);
    goes = rules
        .goesWith([
          for (final play in history.plays)
            if (!play.at.isBefore(today)) play.song,
        ])
        .take(_withLimit)
        .toList();
    // Without the library nothing can be due: look again next time.
    if (history.albums.isNotEmpty) {
      await prefs.setString(
        key,
        jsonEncode({
          'day': day,
          _dueKey: [for (final entry in due) entry.toJson()],
          _withKey: [for (final entry in goes) entry.toJson()],
        }),
      );
    }
    return _merge(due, goes);
  }

  static List<ComeBack> _read(Object? stored) => [
    for (final entry in stored! as List)
      ComeBack.fromJson((entry as Map).cast<String, dynamic>()),
  ];

  static List<ComeBack> _merge(List<ComeBack> due, List<ComeBack> goes) {
    final shown = {for (final entry in due) entry.album.id};
    return [
      ...due,
      for (final entry in goes)
        if (shown.add(entry.album.id)) entry,
    ];
  }
}

final allComeBacksProvider =
    AsyncNotifierProvider<ComesBackNotifier, List<ComeBack>>(
      ComesBackNotifier.new,
    );
