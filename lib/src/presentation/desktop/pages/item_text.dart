import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';

/// The lines under an item's name, as the boards write them.
abstract final class ItemText {
  static String kind(S s, LibraryItem item) => switch (item.kind) {
    ItemKind.artist => s.pinnedArtist,
    ItemKind.playlist => s.pinnedPlaylist,
    ItemKind.genre => s.pinnedGenre,
    _ => s.pinnedAlbum,
  };

  static String artist(LibraryItem item) {
    final label = item.artistLabel;
    return label.isNotEmpty ? label : (item.albumArtist ?? '');
  }

  /// A card's second line: the artist of an album, the kind otherwise.
  static String cardSubtitle(S s, LibraryItem item) =>
      item.kind == ItemKind.album && artist(item).isNotEmpty
      ? artist(item)
      : isOnRepeatId(item.id)
      ? s.last30Days
      : kind(s, item);

  /// A row's second line: "Album · Marlow Vance".
  static String rowSubtitle(S s, LibraryItem item) => [
    kind(s, item),
    if (item.kind == ItemKind.album && artist(item).isNotEmpty) artist(item),
  ].join(' · ');

  /// How often a song was played, as the server counts; nothing for never.
  static String plays(LibraryItem song) => switch (song.userData.playCount) {
    final count when count > 0 => '$count',
    _ => '',
  };

  /// Whether the plays column has anything to say.
  static bool anyPlays(Iterable<LibraryItem> songs) =>
      songs.any((song) => song.userData.playCount > 0);

  /// "FLAC 1011", or as much of it as the server says.
  static String format(LibraryItem song) {
    final source = song.audioSources.firstOrNull;
    final codec = (source?.codec ?? source?.container)?.toUpperCase() ?? '';
    final rate = source?.bitRate;
    if (rate == null || rate <= 0) return codec;
    // Servers give bits a second.
    return '$codec ${(rate >= 10000 ? rate / 1000 : rate).round()}'.trim();
  }

  /// "2 h 51 min", or "47 min" under an hour.
  static String length(S s, Duration time) => time.inHours > 0
      ? s.hoursMinutes(time.inHours, time.inMinutes % 60)
      : s.minutesOnly(time.inMinutes);

  /// "12 December", with the year when it is not this one; the year alone
  /// when the day is unknown.
  static String? releaseDay(LibraryItem item) {
    final date = item.originalReleaseDate;
    if (date == null) return item.productionYear?.toString();
    final thisYear = date.year == DateTime.now().year;
    return DateFormat(thisYear ? 'd MMMM' : 'd MMMM y', 'en_US').format(date);
  }

  /// "14 November 2026", or the year alone when the day is unknown.
  static String? releaseDate(LibraryItem item) {
    final date = item.originalReleaseDate;
    if (date != null) return DateFormat('d MMMM y', 'en_US').format(date);
    return item.productionYear?.toString();
  }
}

/// The server software as a reader writes it: "navidrome" becomes
/// "Navidrome"; names with their own capitals stay as they are.
String? productLabel(String? product) {
  final name = product?.trim();
  if (name == null || name.isEmpty) return null;
  if (name != name.toLowerCase()) return name;
  return '${name[0].toUpperCase()}${name.substring(1)}';
}
