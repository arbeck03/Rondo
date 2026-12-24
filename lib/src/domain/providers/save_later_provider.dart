import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

/// Albums to save as soon as the server can be reached again
/// (`NotSaved`: "Save when I'm home"), by id with their names.
class SaveLater extends StateNotifier<Map<String, String>> {
  SaveLater(this._ref, this._serverId) : super(const {}) {
    ready = _restore();
    _ref
      ..listen<bool>(isOfflineProvider, (_, offline) {
        if (!offline) unawaited(save());
      })
      ..listen<NetworkType>(networkTypeProvider, (_, _) => unawaited(save()));
  }

  static String keyOf(String serverId) => 'save_later.$serverId';

  final Ref _ref;
  final String? _serverId;
  late final Future<void> ready;
  bool _saving = false;

  Future<void> _restore() async {
    final serverId = _serverId;
    if (serverId == null) return;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    final stored = prefs.getString(keyOf(serverId));
    if (stored == null || !mounted) return;
    try {
      state = {
        ...(jsonDecode(stored) as Map).cast<String, String>(),
        ...state,
      };
    } on Object catch (error) {
      debugPrint('[SaveLater] the list is unreadable: $error');
      return;
    }
    await save();
  }

  Future<void> add(LibraryItem album) =>
      _keep({...state, album.id: album.name});

  Future<void> remove(String albumId) => _keep({...state}..remove(albumId));

  Future<void> _keep(Map<String, String> albums) async {
    final serverId = _serverId;
    if (serverId == null || !mounted) return;
    state = albums;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    await (albums.isEmpty
        ? prefs.remove(keyOf(serverId))
        : prefs.setString(keyOf(serverId), jsonEncode(albums)));
  }

  Future<bool> _isHome() async {
    if (!mounted ||
        _ref.read(isOfflineProvider) ||
        _ref.read(manualOfflineProvider)) {
      return false;
    }
    // The same rule as for saved playlists: no mobile data unless allowed.
    if (_ref.read(settingProvider(AppSetting.downloadSyncOnCellular))) {
      return true;
    }
    await _ref.read(networkTypeProvider.notifier).ready;
    return mounted && _ref.read(networkTypeProvider) == NetworkType.wifi;
  }

  /// Saves what waits, if the server can be reached now.
  Future<void> save() async {
    if (_saving || state.isEmpty) return;
    _saving = true;
    try {
      for (final albumId in [...state.keys]) {
        if (!await _isHome()) return;
        final client = _ref.read(mediaServerClientProvider);
        try {
          final album = await client.getItem(albumId, kind: ItemKind.album);
          final songs = await client.getSongs(albumId);
          if (!mounted) return;
          await _ref
              .read(downloadManagerProvider)
              .downloadAlbum(album, songs.items);
          if (!mounted) return;
          // The connection went away on the way: it keeps waiting.
          if (songs.items.isNotEmpty &&
              !await _ref
                  .read(downloadDatabaseProvider)
                  .isAlbumDownloaded(albumId)) {
            continue;
          }
        } on Object catch (error) {
          // Tried again with the next connection.
          debugPrint('[SaveLater] $albumId not saved yet: $error');
          continue;
        }
        await remove(albumId);
      }
    } finally {
      _saving = false;
    }
  }
}

final saveLaterProvider = StateNotifierProvider<SaveLater, Map<String, String>>(
  (ref) => SaveLater(ref, ref.watch(currentServerIdProvider)),
);
