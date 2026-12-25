import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PendingKind { like, rating, addToPlaylist, removeFromPlaylist }

/// One change made while the server was away, to be sent when it is back.
@immutable
class PendingChange {
  const PendingChange._({
    required this.kind,
    required this.id,
    this.liked = false,
    this.rating = 0,
    this.songIds = const [],
    this.position = 0,
    this.maybeSent = false,
    this.failures = 0,
  });

  const PendingChange.like(String id, {required bool liked})
    : this._(kind: PendingKind.like, id: id, liked: liked);

  const PendingChange.rating(String id, int rating)
    : this._(kind: PendingKind.rating, id: id, rating: rating);

  const PendingChange.addToPlaylist(String id, List<String> songIds)
    : this._(kind: PendingKind.addToPlaylist, id: id, songIds: songIds);

  /// [position] is where the song stood when it was removed, to pick the
  /// right one when a playlist holds it twice.
  PendingChange.removeFromPlaylist(
    String id, {
    required String songId,
    required int position,
  }) : this._(
         kind: PendingKind.removeFromPlaylist,
         id: id,
         songIds: [songId],
         position: position,
       );

  static PendingChange? fromJson(Map<String, dynamic> json) {
    final kind = PendingKind.values.asNameMap()[json['kind']];
    final id = json['id'];
    if (kind == null || id is! String) return null;
    return PendingChange._(
      kind: kind,
      id: id,
      liked: json['liked'] == true,
      rating: json['rating'] as int? ?? 0,
      songIds: (json['songs'] as List<dynamic>? ?? const []).cast<String>(),
      position: json['position'] as int? ?? 0,
      maybeSent: json['maybeSent'] == true,
      failures: json['failures'] as int? ?? 0,
    );
  }

  final PendingKind kind;

  /// The song, album or artist, or the playlist that changes.
  final String id;
  final bool liked;
  final int rating;
  final List<String> songIds;
  final int position;

  /// The server may have carried it out without its answer arriving.
  final bool maybeSent;

  /// How often the server refused it.
  final int failures;

  bool get isPlaylistEdit =>
      kind == PendingKind.addToPlaylist ||
      kind == PendingKind.removeFromPlaylist;

  /// Whether [other] must be sent in order with this one.
  bool sameTarget(PendingChange other) =>
      id == other.id &&
      (isPlaylistEdit ? other.isPlaylistEdit : kind == other.kind);

  PendingChange copyWith({
    List<String>? songIds,
    bool? maybeSent,
    int? failures,
  }) => PendingChange._(
    kind: kind,
    id: id,
    liked: liked,
    rating: rating,
    songIds: songIds ?? this.songIds,
    position: position,
    maybeSent: maybeSent ?? this.maybeSent,
    failures: failures ?? this.failures,
  );

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'id': id,
    if (kind == PendingKind.like) 'liked': liked,
    if (kind == PendingKind.rating) 'rating': rating,
    if (songIds.isNotEmpty) 'songs': songIds,
    if (kind == PendingKind.removeFromPlaylist) 'position': position,
    if (maybeSent) 'maybeSent': true,
    if (failures > 0) 'failures': failures,
  };
}

/// The changes waiting for the server, in the order they were made. Kept
/// across restarts, per account.
class PendingChanges extends StateNotifier<List<PendingChange>> {
  PendingChanges(
    this._storageKey, {
    Future<SharedPreferences> Function()? preferences,
  }) : _preferences = preferences ?? SharedPreferences.getInstance,
       super(const []) {
    loaded = _load();
  }

  static String storageKeyFor(String serverId, String userId) =>
      'pending_changes.$serverId.$userId';

  /// Null when nobody is signed in; nothing is stored then.
  final String? _storageKey;
  final Future<SharedPreferences> Function() _preferences;
  late final Future<void> loaded;
  Future<void> _writing = Future<void>.value();

  /// The change on its way to the server right now.
  PendingChange? sending;

  /// Whether a run is sending the changes, so a second one stays out.
  var flushing = false;

  /// The waiting changes, oldest first.
  List<PendingChange> get pending => state;

  bool? likeOf(String id) => _last(PendingKind.like, id)?.liked;

  int? ratingOf(String id) => _last(PendingKind.rating, id)?.rating;

  PendingChange? _last(PendingKind kind, String id) {
    for (final change in state.reversed) {
      if (change.kind == kind && change.id == id) return change;
    }
    return null;
  }

  bool hasFor(PendingChange change) => state.any(change.sameTarget);

  bool hasPlaylistEdits(String playlistId) => state.any(
    (change) => change.isPlaylistEdit && change.id == playlistId,
  );

  Future<void> add(PendingChange change) async {
    await loaded;
    if (!mounted) return;
    switch (change.kind) {
      case PendingKind.like || PendingKind.rating:
        // Only the last word on a song counts.
        state = [
          for (final other in state)
            if (!change.sameTarget(other)) other,
          change,
        ];
      case PendingKind.addToPlaylist:
        state = [...state, change];
      case PendingKind.removeFromPlaylist:
        final withdrawn = _withdrawAdded(change);
        state = withdrawn ?? [...state, change];
    }
    await _save();
  }

  /// Taking out a song that was itself only added here: the two cancel out.
  List<PendingChange>? _withdrawAdded(PendingChange removal) {
    final songId = removal.songIds.single;
    final index = state.lastIndexWhere(
      (change) =>
          change.kind == PendingKind.addToPlaylist &&
          change.id == removal.id &&
          !change.maybeSent &&
          !identical(change, sending) &&
          change.songIds.contains(songId),
    );
    if (index < 0) return null;
    final songIds = [...state[index].songIds];
    songIds.removeAt(songIds.lastIndexOf(songId));
    return [
      ...state.take(index),
      if (songIds.isNotEmpty) state[index].copyWith(songIds: songIds),
      ...state.skip(index + 1),
    ];
  }

  Future<void> remove(PendingChange change) => _replace(change, null);

  Future<void> update(PendingChange change, PendingChange next) =>
      _replace(change, next);

  /// Does nothing when [change] is no longer waiting: a newer one took its
  /// place while it was being sent.
  Future<void> _replace(PendingChange change, PendingChange? next) async {
    if (!mounted) return;
    final index = state.indexWhere((other) => identical(other, change));
    if (index < 0) return;
    state = [...state.take(index), ?next, ...state.skip(index + 1)];
    await _save();
  }

  /// [item] with the like and rating given to it here.
  LibraryItem overlay(LibraryItem item) {
    if (state.isEmpty) return item;
    final liked = likeOf(item.id);
    final rating = ratingOf(item.id);
    if (liked == null && rating == null) return item;
    return item.copyWith(
      userData: item.userData.copyWith(
        isFavorite: liked ?? item.userData.isFavorite,
        rating: rating ?? item.userData.rating,
      ),
    );
  }

  Future<void> _load() async {
    final key = _storageKey;
    if (key == null) return;
    try {
      final stored = (await _preferences()).getString(key);
      if (stored == null || !mounted) return;
      state = [
        for (final entry in jsonDecode(stored) as List<dynamic>)
          if (entry is Map) ?PendingChange.fromJson(entry.cast()),
      ];
    } on Object catch (error) {
      debugPrint('[Offline] waiting changes unreadable: $error');
    }
  }

  Future<void> _save() {
    final key = _storageKey;
    if (key == null) return Future.value();
    final changes = state;
    return _writing = _writing.then((_) async {
      try {
        final prefs = await _preferences();
        if (changes.isEmpty) {
          await prefs.remove(key);
        } else {
          await prefs.setString(
            key,
            jsonEncode([for (final change in changes) change.toJson()]),
          );
        }
      } on Object catch (error) {
        debugPrint('[Offline] saving waiting changes failed: $error');
      }
    });
  }
}
