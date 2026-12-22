import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/offline/pending_changes.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The likes, ratings and playlist edits of the signed-in account that wait
/// for the server.
final pendingChangesProvider =
    StateNotifierProvider<PendingChanges, List<PendingChange>>((ref) {
      final serverId = ref.watch(currentServerIdProvider);
      final userId = ref.watch(
        currentUserProvider.select((user) => user?.userId),
      );
      return PendingChanges(
        serverId == null || serverId.isEmpty || userId == null
            ? null
            : PendingChanges.storageKeyFor(serverId, userId),
      );
    });

/// The playlists last listed by the server that songs can be added to, for
/// "Add to playlist" while it is away.
class KnownPlaylists extends StateNotifier<List<LibraryItem>> {
  KnownPlaylists(this._prefs, this._key) : super(_read(_prefs, _key));

  static const _prefix = 'known_playlists';

  static String keyFor(String serverId, String userId) =>
      '$_prefix.$serverId.$userId';

  final SharedPreferences? _prefs;
  final String? _key;

  static List<LibraryItem> _read(SharedPreferences? prefs, String? key) {
    final stored = key == null ? null : prefs?.getString(key);
    if (stored == null) return const [];
    try {
      return [
        for (final entry in jsonDecode(stored) as List<dynamic>)
          LibraryItem.fromJson(entry as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('[Offline] known playlists unreadable: $error');
      return const [];
    }
  }

  void remember(List<LibraryItem> playlists) {
    if (!mounted) return;
    final own = [
      for (final playlist in playlists)
        if (!playlist.readOnly) playlist,
    ];
    if (listEquals(own, state)) return;
    state = own;
    final key = _key;
    if (key == null) return;
    unawaited(
      _prefs?.setString(
        key,
        jsonEncode([for (final playlist in own) playlist.toJson()]),
      ),
    );
  }
}

final knownPlaylistsProvider =
    StateNotifierProvider<KnownPlaylists, List<LibraryItem>>((ref) {
      final serverId = ref.watch(currentServerIdProvider);
      final userId = ref.watch(
        currentUserProvider.select((user) => user?.userId),
      );
      return KnownPlaylists(
        ref.watch(sharedPreferencesProvider).valueOrNull,
        serverId == null || serverId.isEmpty || userId == null
            ? null
            : KnownPlaylists.keyFor(serverId, userId),
      );
    });
