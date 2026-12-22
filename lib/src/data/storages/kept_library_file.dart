import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/offline/kept_song.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

typedef KeptPlaylist = ({List<KeptSong> songs, DateTime checkedAt});

/// The liked songs and playlist contents as last seen on the server.
class KeptLibrary {
  /// Liked songs by ID, the oldest like first; null until first recorded.
  Map<String, KeptSong>? likes;
  Map<String, KeptPlaylist> playlists = {};
}

/// Stores a [KeptLibrary] per account, as a file: it can hold thousands of
/// songs, too much for the preferences.
class KeptLibraryFile {
  KeptLibraryFile({
    required this.serverId,
    required this.userId,
    Future<Directory> Function()? root,
  }) : _root = root ?? _defaultRoot;

  static Future<Directory> _defaultRoot() async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'kept_songs'),
  );

  final String serverId;
  final String userId;
  final Future<Directory> Function() _root;

  static String _safe(String name) =>
      sha1.convert(utf8.encode(name)).toString();

  Future<File> _file() async => File(
    p.join((await _root()).path, _safe(serverId), '${_safe(userId)}.json'),
  );

  Future<KeptLibrary> load() async {
    final library = KeptLibrary();
    try {
      final file = await _file();
      if (!file.existsSync()) return library;
      final json = jsonDecode(await file.readAsString()) as Map;
      List<KeptSong> songs(Object? list) => [
        for (final song in list! as List<dynamic>)
          KeptSong.fromJson((song as Map).cast()),
      ];
      final likes = json['likes'];
      if (likes != null) {
        library.likes = {for (final song in songs(likes)) song.id: song};
      }
      for (final entry in (json['playlists'] as Map? ?? const {}).entries) {
        final value = entry.value as Map;
        library.playlists[entry.key as String] = (
          songs: songs(value['songs']),
          checkedAt: DateTime.fromMillisecondsSinceEpoch(value['at'] as int),
        );
      }
      return library;
    } on Object catch (error) {
      debugPrint('[Keeper] kept songs unreadable, starting anew: $error');
      return KeptLibrary();
    }
  }

  Future<void> save(KeptLibrary library) async {
    try {
      final file = await _file();
      await file.parent.create(recursive: true);
      final part = File('${file.path}.part');
      await part.writeAsString(
        jsonEncode({
          if (library.likes case final likes?)
            'likes': [for (final song in likes.values) song.toJson()],
          'playlists': {
            for (final MapEntry(:key, :value) in library.playlists.entries)
              key: {
                'at': value.checkedAt.millisecondsSinceEpoch,
                'songs': [for (final song in value.songs) song.toJson()],
              },
          },
        }),
      );
      await part.rename(file.path);
    } on Object catch (error) {
      debugPrint('[Keeper] saving kept songs failed: $error');
    }
  }

  static Future<void> deleteServer(String serverId) async {
    final directory = Directory(
      p.join((await _defaultRoot()).path, _safe(serverId)),
    );
    if (directory.existsSync()) await directory.delete(recursive: true);
  }
}
