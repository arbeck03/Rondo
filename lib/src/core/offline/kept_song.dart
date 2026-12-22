import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// What a song is, apart from its ID on the server: enough to find it again
/// once its file was replaced and it got a new ID.
@immutable
class KeptSong {
  const KeptSong({
    required this.id,
    required this.title,
    required this.artists,
    this.album = '',
    this.albumId,
    this.disc,
    this.track = 0,
    this.duration = Duration.zero,
    this.recordingId,
    this.rating = 0,
    this.lostAt,
    this.triedAt,
  });

  factory KeptSong.of(LibraryItem song) => KeptSong(
    id: song.id,
    title: song.name,
    artists: _artistNames(song).toList(),
    album: song.albumName ?? '',
    albumId: song.albumId,
    disc: song.discNumber,
    // In a playlist the number is the place in the playlist.
    track: song.playlistItemId == null ? song.indexNumber : 0,
    duration: song.duration,
    recordingId: song.externalIds[ExternalIdProvider.musicBrainzRecording],
    rating: song.userData.rating,
  );

  factory KeptSong.fromJson(Map<String, dynamic> json) => KeptSong(
    id: json['id'] as String,
    title: json['t'] as String? ?? '',
    artists: (json['a'] as List<dynamic>? ?? const []).cast<String>(),
    album: json['al'] as String? ?? '',
    albumId: json['ai'] as String?,
    disc: json['d'] as int?,
    track: json['n'] as int? ?? 0,
    duration: Duration(seconds: json['s'] as int? ?? 0),
    recordingId: json['mb'] as String?,
    rating: json['r'] as int? ?? 0,
    lostAt: _date(json['lost']),
    triedAt: _date(json['tried']),
  );

  final String id;
  final String title;
  final List<String> artists;
  final String album;
  final String? albumId;
  final int? disc;
  final int track;
  final Duration duration;

  /// The MusicBrainz recording, when the file is tagged with it.
  final String? recordingId;
  final int rating;

  /// Since when the server no longer lists it.
  final DateTime? lostAt;

  /// When its new copy was last looked for.
  final DateTime? triedAt;

  static DateTime? _date(Object? value) =>
      value is int ? DateTime.fromMillisecondsSinceEpoch(value) : null;

  static Set<String> _artistNames(LibraryItem song) => {
    for (final artist in song.artists) artist.name,
    if (song.artists.isEmpty)
      for (final artist in song.albumArtists) artist.name,
    if (song.artists.isEmpty && song.albumArtists.isEmpty) ?song.albumArtist,
  };

  KeptSong lost({required DateTime at, DateTime? triedAt}) => KeptSong(
    id: id,
    title: title,
    artists: artists,
    album: album,
    albumId: albumId,
    disc: disc,
    track: track,
    duration: duration,
    recordingId: recordingId,
    rating: rating,
    lostAt: lostAt ?? at,
    triedAt: triedAt ?? this.triedAt,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    't': title,
    'a': artists,
    if (album.isNotEmpty) 'al': album,
    'ai': ?albumId,
    'd': ?disc,
    if (track > 0) 'n': track,
    if (duration > Duration.zero) 's': duration.inSeconds,
    'mb': ?recordingId,
    if (rating > 0) 'r': rating,
    'lost': ?lostAt?.millisecondsSinceEpoch,
    'tried': ?triedAt?.millisecondsSinceEpoch,
  };

  /// How far two encodings of one recording may differ in length.
  static const _lengthSlack = Duration(seconds: 4);

  /// The copy among [candidates] that took this song's place, or null when
  /// none surely did. A live version or a remix is another song; so is one
  /// of clearly different length.
  LibraryItem? replacementIn(Iterable<LibraryItem> candidates) {
    LibraryItem? best;
    var bestScore = 0;
    for (final candidate in candidates) {
      final score = _score(candidate);
      if (score > bestScore) {
        best = candidate;
        bestScore = score;
      }
    }
    return best;
  }

  /// 0 when [candidate] is not this song.
  int _score(LibraryItem candidate) {
    if (candidate.id == id ||
        candidate.octoExternal ||
        candidate.kind != ItemKind.song) {
      return 0;
    }
    final otherId =
        candidate.externalIds[ExternalIdProvider.musicBrainzRecording];
    final sameRecording = recordingId != null && recordingId == otherId;
    final sameAlbum =
        album.isNotEmpty && _key(album) == _key(candidate.albumName ?? '');
    final sameTrack =
        track > 0 &&
        track == candidate.indexNumber &&
        (disc ?? 1) == (candidate.discNumber ?? 1);

    if (!sameRecording) {
      final artistKeys = _artistKeys(artists);
      if (!_artistKeys(
        _artistNames(candidate),
      ).any(artistKeys.contains)) {
        return 0;
      }
      final sameTitle = _key(title) == _key(candidate.name);
      // "Song" retagged as "Song (Remastered)" in the same place.
      final retagged =
          sameAlbum &&
          sameTrack &&
          _titleKey(title).isNotEmpty &&
          _titleKey(title) == _titleKey(candidate.name);
      if (_key(title).isEmpty || (!sameTitle && !retagged)) return 0;

      final bothTimed =
          duration > Duration.zero && candidate.duration > Duration.zero;
      if (bothTimed) {
        if ((duration - candidate.duration).abs() > _lengthSlack) return 0;
      } else if (!sameAlbum) {
        return 0;
      }
    }
    return 1 +
        (sameRecording ? 8 : 0) +
        (sameAlbum ? 4 : 0) +
        (sameTrack ? 1 : 0);
  }

  /// "ё" is often written "е".
  static String _plain(String name) =>
      name.replaceAll('ё', 'е').replaceAll('Ё', 'Е');

  static String _key(String name) => nameKey(_plain(name));

  static String _titleKey(String title) => titleKey(_plain(title));

  static Set<String> _artistKeys(Iterable<String> names) => {
    for (final name in names) ...[_key(name), _key(firstCredit(name))],
  }..remove('');
}
