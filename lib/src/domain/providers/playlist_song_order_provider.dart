import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PlaylistSongSort { playlistOrder, title, artist, album, rating }

@immutable
class PlaylistSongOrder {
  const PlaylistSongOrder({
    this.sort = PlaylistSongSort.playlistOrder,
    this.descending = false,
  });

  /// Reads an order stored by [encode].
  factory PlaylistSongOrder.decode(String? raw) {
    final parts = raw?.split(':') ?? const <String>[];
    final sort = PlaylistSongSort.values.asNameMap()[parts.firstOrNull];
    if (sort == null) return const PlaylistSongOrder();
    return PlaylistSongOrder(
      sort: sort,
      descending: parts.length > 1 && parts[1] == 'desc',
    );
  }

  final PlaylistSongSort sort;
  final bool descending;

  bool get isDefault => sort == PlaylistSongSort.playlistOrder && !descending;

  PlaylistSongOrder select(PlaylistSongSort next) => next == sort
      ? PlaylistSongOrder(sort: sort, descending: !descending)
      : PlaylistSongOrder(
          sort: next,
          descending: next == PlaylistSongSort.rating,
        );

  List<LibraryItem> apply(List<LibraryItem> songs) {
    if (isDefault) return songs;
    final sorted = [...songs];
    final compare = _comparator;
    if (compare != null) mergeSort(sorted, compare: compare);
    return descending ? sorted.reversed.toList() : sorted;
  }

  Comparator<LibraryItem>? get _comparator => switch (sort) {
    PlaylistSongSort.playlistOrder => null,
    PlaylistSongSort.title => (a, b) => _compareText(a.name, b.name),
    PlaylistSongSort.artist => (a, b) => _compareText(
      a.artistLabel,
      b.artistLabel,
    ),
    PlaylistSongSort.album => (a, b) {
      final byAlbum = _compareText(a.albumName ?? '', b.albumName ?? '');
      return byAlbum != 0 ? byAlbum : LibraryItem.compareAlbumOrder(a, b);
    },
    PlaylistSongSort.rating => (a, b) => a.userData.rating.compareTo(
      b.userData.rating,
    ),
  };

  static int _compareText(String a, String b) =>
      a.toLowerCase().compareTo(b.toLowerCase());

  /// How the order is stored, e.g. `title:asc`.
  String encode() => '${sort.name}:${descending ? 'desc' : 'asc'}';

  @override
  bool operator ==(Object other) =>
      other is PlaylistSongOrder &&
      other.sort == sort &&
      other.descending == descending;

  @override
  int get hashCode => Object.hash(sort, descending);
}

/// Remembers each playlist's sort between visits, one entry per playlist.
class PlaylistSongOrderNotifier extends StateNotifier<PlaylistSongOrder> {
  PlaylistSongOrderNotifier(this._prefs, this._key)
    : super(PlaylistSongOrder.decode(_prefs?.getString(_key)));

  final SharedPreferences? _prefs;
  final String _key;

  @override
  set state(PlaylistSongOrder value) {
    super.state = value;
    final prefs = _prefs;
    if (prefs == null) return;
    unawaited(
      value.isDefault
          ? prefs.remove(_key)
          : prefs.setString(_key, value.encode()),
    );
  }
}

String playlistSortKey(String? serverId, String playlistId) =>
    'playlist_sort.${serverId ?? ''}.$playlistId';

final StateNotifierProviderFamily<
  PlaylistSongOrderNotifier,
  PlaylistSongOrder,
  String
>
playlistSongOrderProvider =
    StateNotifierProvider.family<
      PlaylistSongOrderNotifier,
      PlaylistSongOrder,
      String
    >(
      (ref, id) => PlaylistSongOrderNotifier(
        ref.watch(sharedPreferencesProvider).valueOrNull,
        playlistSortKey(ref.watch(currentServerIdProvider), id),
      ),
    );
