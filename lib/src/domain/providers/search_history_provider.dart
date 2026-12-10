import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What search remembers for one server: the words searched for and the
/// albums, artists, playlists and songs opened from results, newest first.
@immutable
class SearchHistory {
  const SearchHistory({
    this.queries = const [],
    this.opened = const [],
  });

  factory SearchHistory.fromJson(Map<String, dynamic> json) => SearchHistory(
    queries: [
      for (final query in json['queries'] as List? ?? const [])
        if (query is String) query,
    ],
    opened: [
      for (final item in json['opened'] as List? ?? const [])
        if (item is Map<String, dynamic>) LibraryItem.fromJson(item),
    ],
  );

  final List<String> queries;
  final List<LibraryItem> opened;

  bool get isEmpty => queries.isEmpty && opened.isEmpty;

  Map<String, dynamic> toJson() => {
    'queries': queries,
    'opened': [for (final item in opened) item.toJson()],
  };
}

class SearchHistoryNotifier extends Notifier<SearchHistory> {
  static const maxQueries = 8;
  static const maxOpened = 8;

  SharedPreferences? _prefs;
  late String _key;

  @override
  SearchHistory build() {
    _prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
    _key = 'search_history.${ref.watch(currentServerIdProvider) ?? ''}';
    final stored = _prefs?.getString(_key);
    if (stored == null) return const SearchHistory();
    try {
      return SearchHistory.fromJson(
        jsonDecode(stored) as Map<String, dynamic>,
      );
    } on Object {
      return const SearchHistory();
    }
  }

  void _save(SearchHistory next) {
    state = next;
    _prefs?.setString(_key, jsonEncode(next.toJson())).ignore();
  }

  /// Remembers [query]; the same words in another letter case count once.
  void addQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final lower = trimmed.toLowerCase();
    _save(
      SearchHistory(
        queries: [
          trimmed,
          ...state.queries.where((q) => q.toLowerCase() != lower),
        ].take(maxQueries).toList(),
        opened: state.opened,
      ),
    );
  }

  void removeQuery(String query) => _save(
    SearchHistory(
      queries: [...state.queries.where((q) => q != query)],
      opened: state.opened,
    ),
  );

  void clearQueries() => _save(SearchHistory(opened: state.opened));

  void addOpened(LibraryItem item) => _save(
    SearchHistory(
      queries: state.queries,
      opened: [
        item,
        ...state.opened.where((o) => o.id != item.id),
      ].take(maxOpened).toList(),
    ),
  );

  void removeOpened(LibraryItem item) => _save(
    SearchHistory(
      queries: state.queries,
      opened: [...state.opened.where((o) => o.id != item.id)],
    ),
  );

  void clearOpened() => _save(SearchHistory(queries: state.queries));
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, SearchHistory>(
      SearchHistoryNotifier.new,
    );
