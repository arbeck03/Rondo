import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// What the check-up looks for (board `Health`).
enum CheckUpKind { cover, quality, gaps, twice, tags }

/// An album with something wrong. What the numbers mean depends on the kind.
@immutable
class CheckUpFinding {
  const CheckUpFinding(
    this.album, {
    this.count = 0,
    this.rate = 0,
    this.missing = const [],
    this.formats = const {},
    this.noYear = false,
    this.noGenre = false,
  });

  final HistoryAlbum album;

  /// Songs under [lowBitRate], and the lowest rate among them in kbps.
  final int count;
  final int rate;

  /// Track numbers that aren't there, "2-5" on a second disc.
  final List<String> missing;

  /// What the files are: FLAC, MP3.
  final Set<String> formats;
  final bool noYear;
  final bool noGenre;
}

/// Under this a file counts as low quality, in bits per second.
const lowBitRate = 192000;

const _lossless = {'flac', 'alac', 'wav', 'aiff', 'ape', 'wv', 'dsf', 'dff'};

/// The findings about [albums] that the song list alone tells.
Map<CheckUpKind, List<CheckUpFinding>> checkUp(Iterable<HistoryAlbum> albums) {
  final quality = <CheckUpFinding>[];
  final gaps = <CheckUpFinding>[];
  final tags = <CheckUpFinding>[];
  final byName = <String, List<HistoryAlbum>>{};
  for (final album in albums) {
    final low = [
      for (final song in album.songs)
        if (_lowRateOf(song) case final rate?) rate,
    ];
    if (low.isNotEmpty) {
      quality.add(
        CheckUpFinding(
          album,
          count: low.length,
          rate: (low.reduce((a, b) => a < b ? a : b) / 1000).round(),
        ),
      );
    }
    final missing = missingNumbers(album.songs);
    if (missing.isNotEmpty) gaps.add(CheckUpFinding(album, missing: missing));
    final noYear = album.songs.every((song) => (song.productionYear ?? 0) == 0);
    final noGenre = album.songs.every((song) => song.genres.isEmpty);
    if (noYear || noGenre) {
      tags.add(CheckUpFinding(album, noYear: noYear, noGenre: noGenre));
    }
    if (album.item.name.trim().isNotEmpty) {
      // Edition notes are part of the name: a deluxe edition isn't a double.
      final key = '${album.artistKey}|${album.item.name.trim().toLowerCase()}';
      (byName[key] ??= []).add(album);
    }
  }
  return {
    CheckUpKind.quality: quality..sort((a, b) => a.rate.compareTo(b.rate)),
    CheckUpKind.gaps: gaps,
    CheckUpKind.twice: [
      for (final same in byName.values)
        if (same.length > 1)
          for (final album in same)
            if (same.any((other) => other != album && _alike(album, other)))
              CheckUpFinding(album, formats: formatsOf(album)),
    ],
    CheckUpKind.tags: tags,
  };
}

int? _lowRateOf(LibraryItem song) {
  final source = song.audioSources.firstOrNull;
  final rate = source?.bitRate;
  if (rate == null || rate <= 0 || rate >= lowBitRate) return null;
  final format = (source?.container ?? source?.codec ?? '').toLowerCase();
  // A quiet mono FLAC can be small and still be all there is.
  return _lossless.contains(format) ? null : rate;
}

Set<String> formatsOf(HistoryAlbum album) => {
  for (final song in album.songs)
    if (song.audioSources.firstOrNull case final source?)
      ?(source.container ?? source.codec)?.toUpperCase(),
};

/// The numbers missing below the highest one of each disc. An album of one or
/// two songs is a choice, not a gap.
List<String> missingNumbers(List<LibraryItem> songs) {
  if (songs.length < 3) return const [];
  final discs = <int, Set<int>>{};
  for (final song in songs) {
    if (song.indexNumber > 0) {
      (discs[song.discNumber ?? 1] ??= {}).add(song.indexNumber);
    }
  }
  final result = <String>[];
  for (final disc in discs.keys.toList()..sort()) {
    final numbers = discs[disc]!;
    final last = numbers.reduce((a, b) => a > b ? a : b);
    // Numbers like 101 and 201 are a way of naming discs, not a gap.
    if (last > songs.length * 3 + 10) continue;
    for (var i = 1; i < last; i++) {
      if (!numbers.contains(i)) {
        result.add(discs.length > 1 ? '$disc-$i' : '$i');
      }
    }
  }
  return result;
}

/// The list as a text file.
String checkUpText(
  Map<CheckUpKind, List<CheckUpFinding>> findings, {
  required String Function(CheckUpKind kind) title,
  required String Function(CheckUpKind kind, CheckUpFinding finding) detail,
}) {
  final text = StringBuffer();
  for (final kind in CheckUpKind.values) {
    final list = findings[kind] ?? const [];
    if (list.isEmpty) continue;
    if (text.isNotEmpty) text.writeln();
    text.writeln('${title(kind)} (${list.length})');
    for (final finding in list) {
      final note = detail(kind, finding);
      text.writeln(
        '- ${finding.album.artist}: ${finding.album.item.name}'
        '${note.isEmpty ? '' : ' ($note)'}',
      );
    }
  }
  return text.toString();
}

/// Whether two albums of one name can be copies: a single named like its
/// album has far fewer songs.
bool _alike(HistoryAlbum a, HistoryAlbum b) =>
    a.length * 3 >= b.length * 2 && b.length * 3 >= a.length * 2;
