import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';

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
      : kind(s, item);

  /// A row's second line: "Album · Marlow Vance".
  static String rowSubtitle(S s, LibraryItem item) => [
    kind(s, item),
    if (item.kind == ItemKind.album && artist(item).isNotEmpty) artist(item),
  ].join(' · ');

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
