import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Dates are English like the rest of the copy; this also avoids intl's date
/// data, which the app does not load.
String journalDate(String pattern, DateTime date) =>
    DateFormat(pattern, 'en_US').format(date);

/// What was played between two moments; null while the history loads.
final AutoDisposeProviderFamily<ListeningJournal?, (DateTime, DateTime)>
journalProvider = Provider.autoDispose
    .family<ListeningJournal?, (DateTime, DateTime)>((ref, span) {
      final (from, to) = span;
      return ref
          .watch(journalHistoryProvider(from.year))
          .valueOrNull
          ?.journal(from, to);
    });

/// "4 h 42" or "38 min"; whole hours from ten on when [whole].
String listeningLabel(S s, Duration length, {bool whole = false}) {
  final minutes = (length.inSeconds / Duration.secondsPerMinute).round();
  final hours = minutes ~/ Duration.minutesPerHour;
  if (hours == 0) return s.minutesOnly(minutes);
  if (whole && hours >= 10) {
    return s.hoursOnly(NumberFormat.decimalPattern().format(hours));
  }
  return s.hoursPadded(
    hours,
    (minutes % Duration.minutesPerHour).toString().padLeft(2, '0'),
  );
}

/// The cover colour of the album played most in [journal].
Color? topColour(
  BuildContext context,
  WidgetRef ref,
  ListeningJournal journal,
) => albumColour(context, ref, journal.topAlbums.firstOrNull?.album);

/// The colour of an album's cover, as far as the library has one.
Color? albumColour(BuildContext context, WidgetRef ref, LibraryItem? album) {
  if (album == null || isStandIn(album)) return null;
  return ref
      .watch(coverColorProvider((album, Theme.of(context).brightness)))
      .valueOrNull;
}

/// Known only by name, from ListenBrainz: there is nothing to open or show.
bool isStandIn(LibraryItem item) =>
    item.id.isEmpty || item.id.startsWith('listen:');

/// A row of the journal: a time or number, a cover, two lines and a count.
class JournalRow extends ConsumerWidget {
  const JournalRow({
    required this.leading,
    required this.leadingWidth,
    required this.item,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.opens = true,
    this.coverSize = 42,
    this.height = 56,
    super.key,
  });

  final String leading;
  final double leadingWidth;

  /// Shown by its cover and opened on click; null when it isn't in the
  /// library.
  final LibraryItem? item;
  final String title;
  final String subtitle;
  final String? trailing;
  final bool opens;
  final double coverSize;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final item = this.item;
    final known = item != null && !isStandIn(item);
    final soft = DeskText.time.copyWith(fontSize: 14, color: palette.muted);
    Widget row(bool hovered) => Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: hovered ? hoverFill(palette) : Colors.transparent,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: Row(
        spacing: 14,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: leadingWidth),
            child: Text(leading, style: soft),
          ),
          DeskCover(
            size: coverSize,
            radius: 8,
            circle: item?.kind == ItemKind.artist,
            fallback: item?.kind == ItemKind.artist
                ? DeskIcons.user
                : DeskIcons.disc,
            image: known
                ? ref.watch(imageServiceProvider).itemImage(item)
                : null,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.body.copyWith(color: palette.text),
                ),
                if (subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) Text(trailing!, style: soft),
        ],
      ),
    );
    // The rows reach 10 px past the text above them on both sides, so that
    // their words line up with it.
    return LayoutBuilder(
      builder: (context, constraints) => OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        minWidth: constraints.maxWidth + 20,
        maxWidth: constraints.maxWidth + 20,
        child: known && opens
            ? DeskPressable(
                onPressed: () => openItem(context, item),
                onSecondaryTap: (position) => unawaited(
                  showItemMenu(context, ref, item, position: position),
                ),
                builder: (context, hovered) => row(hovered),
              )
            : MergeSemantics(child: row(false)),
      ),
    );
  }
}

/// An album with how often it came back (board `Year`).
class AlbumCountRow extends StatelessWidget {
  const AlbumCountRow({required this.number, required this.count, super.key});

  final int number;
  final AlbumCount count;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final (:album, :listens, :songs, :alwaysEvening) = count;
    return JournalRow(
      leading: '$number',
      leadingWidth: 14,
      item: album,
      title: album.name,
      subtitle: listens == 0
          ? s.songCount(songs)
          : alwaysEvening
          ? s.alwaysInTheEvening
          : s.playedThroughTimes(listens),
      trailing: listens == 0 ? null : '$listens',
    );
  }
}

/// An artist with the time spent on them and their song played most.
class ArtistCountRow extends ConsumerWidget {
  const ArtistCountRow({required this.number, required this.count, super.key});

  final int number;
  final ArtistCount count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return JournalRow(
      leading: '$number',
      leadingWidth: 14,
      item:
          ref.watch(statsArtistMatchProvider(count.name)).valueOrNull ??
          LibraryItem(id: '', name: count.name, kind: ItemKind.artist),
      title: count.name,
      subtitle: s.playsOfSong(count.topSongPlays, count.topSong.name),
      trailing: listeningLabel(s, count.length, whole: true),
    );
  }
}

/// A song with how often it was played.
class SongCountRow extends StatelessWidget {
  const SongCountRow({
    required this.number,
    required this.count,
    required this.album,
    super.key,
  });

  final int number;
  final SongCount count;

  /// Opened on click; null when it isn't in the library.
  final LibraryItem? album;

  @override
  Widget build(BuildContext context) => JournalRow(
    leading: '$number',
    leadingWidth: 14,
    item: album,
    title: count.song.name,
    subtitle: count.song.artistLabel,
    trailing: S.of(context).playsShort(count.plays),
  );
}

/// Songs started per weekday and hour, brighter where more were.
class HoursGrid extends StatelessWidget {
  const HoursGrid({required this.hours, super.key});

  final List<List<int>> hours;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final most = hours.expand((row) => row).fold(0, (a, b) => a > b ? a : b);
    final shades = [
      palette.surface,
      palette.raised,
      Color.lerp(palette.raised, palette.muted, 0.2)!,
      Color.lerp(palette.raised, palette.muted, 0.55)!,
      palette.muted,
      palette.text,
    ];
    Color shade(int value) => value == 0
        ? shades.first
        : shades[(value * (shades.length - 1) / most).ceil()];
    final label = DeskText.small.copyWith(
      fontWeight: FontWeight.w400,
      color: palette.muted,
    );
    return Semantics(
      label: S.of(context).heatmapLabel,
      child: ExcludeSemantics(
        child: Column(
          spacing: 5,
          children: [
            for (final (day, row) in hours.indexed)
              SizedBox(
                height: 16,
                child: Row(
                  spacing: 5,
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        _days[day],
                        style: label,
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                    for (final (hour, value) in row.indexed)
                      Expanded(
                        child: Tooltip(
                          message:
                              '${_days[day]} $hour:00, '
                              '${S.of(context).playsShort(value)}',
                          excludeFromSemantics: true,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: shade(value),
                              borderRadius: BorderRadius.circular(
                                heatRadius,
                              ),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(left: 39, top: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final hour in const [0, 6, 12, 18, 24])
                    Text('$hour:00', style: label),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const heatRadius = 5.0;
}
