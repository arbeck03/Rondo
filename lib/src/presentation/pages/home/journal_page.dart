import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_row.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/widgets/listening_rings.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

String _format(String pattern, DateTime date) =>
    DateFormat(pattern, 'en_US').format(date);

/// The cover colour of the album played most in [journal].
Color? topColour(
  WidgetRef ref,
  BuildContext context,
  ListeningJournal journal,
) {
  final top = journal.topAlbums.firstOrNull;
  if (top == null) return null;
  final brightness = Theme.of(context).brightness;
  return ref.watch(coverColorProvider((top.album, brightness))).valueOrNull;
}

/// What was played on a day, in a week or in a month (board `Journal`), from
/// the history on this phone.
class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key});

  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  DateTime? _picked;
  var _span = JournalSpan.day;

  DateTime get _day => _picked ?? ref.read(clockProvider)();

  Future<void> _pickDay(DateTime? since) async {
    final now = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: since ?? now,
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _picked = picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final history = ref.watch(listeningHistoryProvider);
    final value = history.valueOrNull;
    final weekStart = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final (from, to) = _span.around(
      _day,
      firstWeekday: weekStart == 0 ? 7 : weekStart,
    );
    final journal = value?.journal(from, to);
    final last = to.subtract(const Duration(hours: 12));
    final (title, date) = switch (_span) {
      JournalSpan.day => (_format('EEEE', from), _format('d MMMM', from)),
      JournalSpan.week => (
        s.spanWeek,
        '${_format('d MMMM', from)} – ${_format('d MMMM', last)}',
      ),
      JournalSpan.month => (_format('MMMM', from), _format('y', from)),
    };
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackHeader(
              actions: [
                RondoIconButton(
                  icon: RondoIcons.sort,
                  label: s.pickADay,
                  onPressed: () => unawaited(_pickDay(value?.since)),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 12,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  title,
                                  style: RondoText.heroTitle.copyWith(
                                    fontSize: 32,
                                    color: p.text,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  date,
                                  style: RondoText.body.copyWith(
                                    fontSize: 15,
                                    color: p.soft,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                          child: Center(child: _ring(journal)),
                        ),
                      ),
                      SliverToBoxAdapter(child: _spans(s)),
                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      if (journal == null)
                        const SliverToBoxAdapter(child: _Waiting())
                      else if (journal.plays.isEmpty)
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 220,
                            child: StateMessage(
                              horizontalPadding: 20,
                              icon: RondoIcons.journal,
                              title: s.nothingPlayedThen,
                              message: s.nothingPlayedThenText,
                            ),
                          ),
                        )
                      else if (_span == JournalSpan.day)
                        _daySlivers(journal)
                      else
                        SliverList.builder(
                          itemCount: journal.topAlbums.length.clamp(0, 20),
                          itemBuilder: (_, index) => AlbumCountRow(
                            number: index + 1,
                            count: journal.topAlbums[index],
                          ),
                        ),
                      if (ref.watch(listenBrainzAccountProvider).isConnected)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: SettingsTile(
                              icon: RondoIcons.bars,
                              title: s.listenBrainzStatistics,
                              subtitle: s.listenBrainzStatisticsNote,
                              onTap: () => unawaited(
                                context.pushNamed(
                                  branchAwareName(context, Routes.stats),
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SliverBarInset(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _spans(S s) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      spacing: 8,
      children: [
        for (final (span, label) in [
          (JournalSpan.day, s.spanDay),
          (JournalSpan.week, s.spanWeek),
          (JournalSpan.month, s.spanMonth),
        ])
          RondoChip(
            label: label,
            selected: span == _span,
            onTap: () => setState(() => _span = span),
          ),
        RondoChip(
          label: s.spanYear,
          selected: false,
          onTap: () => unawaited(
            context.pushNamed(branchAwareName(context, Routes.year)),
          ),
        ),
      ],
    ),
  );

  Widget _ring(ListeningJournal? journal) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final now = ref.watch(clockProvider)();
    final time = journal == null
        ? null
        : lengthLabel(s, journal.length) ?? s.minutesOnly(0);
    final centre = Padding(
      padding: const EdgeInsets.all(62),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time ?? '',
              style: RondoText.heroTitle.copyWith(
                fontSize: _span == JournalSpan.day ? 44 : 32,
                height: 1,
                color: p.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              journal == null
                  ? ''
                  : s.albumsAndSongs(
                      s.albumCount(journal.albumCount),
                      s.songCount(journal.plays.length),
                    ),
              style: RondoText.caption.copyWith(fontSize: 14, color: p.soft),
            ),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_span == JournalSpan.day) {
          final today =
              journal != null &&
              !now.isBefore(journal.from) &&
              now.isBefore(journal.to);
          final brightness = Theme.of(context).brightness;
          return Semantics(
            label: time == null ? null : s.dayRingLabel(time),
            child: DayRing(
              size: constraints.maxWidth.clamp(200, 304),
              now: today ? now.hour + now.minute / 60 : null,
              arcs: [
                for (final part in journal?.parts ?? const <RingPart>[])
                  (
                    from: part.start.hour + part.start.minute / 60,
                    to:
                        (part.start.hour +
                                part.start.minute / 60 +
                                part.length.inSeconds / 3600)
                            .clamp(0, 24),
                    color:
                        ref
                            .watch(
                              coverColorProvider((
                                albumOfSong(part.song),
                                brightness,
                              )),
                            )
                            .valueOrNull ??
                        p.muted,
                  ),
              ],
              child: centre,
            ),
          );
        }
        final days = journal?.days ?? const <ListeningJournal>[];
        return Semantics(
          label: time == null ? null : s.spanRingLabel(time),
          child: WedgeRing(
            size: constraints.maxWidth.clamp(200, 340),
            wedges: [
              for (final day in days)
                (
                  value: day.length.inSeconds.toDouble(),
                  color: topColour(ref, context, day),
                  label: _span == JournalSpan.week
                      ? _format('EEEEE', day.from)
                      : day.from.day % 7 == 1
                      ? '${day.from.day}'
                      : '',
                ),
            ],
            child: centre,
          ),
        );
      },
    );
  }

  Widget _daySlivers(ListeningJournal journal) {
    final s = S.of(context);
    final sittings = journal.sittings.reversed.toList();
    final playing = ref.watch(
      playbackProvider.select(
        (state) => state.status.isPlaying
            ? state.songs
                  .elementAtOrNull(state.currentMediaIndex ?? -1)
                  ?.albumId
            : null,
      ),
    );
    final now = ref.watch(clockProvider)();
    return SliverList.builder(
      itemCount: sittings.length,
      itemBuilder: (_, index) {
        final sitting = sittings[index];
        final album = sitting.album;
        final song = sitting.plays.first.song;
        final onNow =
            index == 0 &&
            playing != null &&
            playing == song.albumId &&
            now.difference(sitting.end) < sittingBreak;
        final note = onNow
            ? s.onNow
            : index == sittings.length - 1
            ? s.firstThingPlayed
            : sitting.isWhole
            ? s.startToFinish
            : album != null
            ? s.someOfSongs(sitting.different, '${album.length}')
            : song.artistLabel;
        final item = album?.item ?? albumOfSong(song);
        return _SittingRow(
          time: _format('HH:mm', sitting.start),
          item: item,
          title: item.name.isEmpty ? song.name : item.name,
          note: note,
          onTap: album == null ? null : () => openAlbum(context, item),
        );
      },
    );
  }
}

class _SittingRow extends ConsumerWidget {
  const _SittingRow({
    required this.time,
    required this.item,
    required this.title,
    required this.note,
    required this.onTap,
  });

  final String time;
  final LibraryItem item;
  final String title;
  final String note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 42),
                  child: Text(
                    time,
                    style: RondoText.caption.copyWith(
                      fontSize: 14,
                      color: p.soft,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                CoverArt(
                  size: 46,
                  radius: 8,
                  image: ref.watch(imageServiceProvider).itemImage(item),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TitleLines(
                    title: title,
                    subtitle: note,
                    titleStyle: RondoText.rowTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An album with how often it was played, numbered (board `Year`).
class AlbumCountRow extends ConsumerWidget {
  const AlbumCountRow({required this.number, required this.count, super.key});

  final int number;
  final AlbumCount count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final (:album, :listens, :songs, :alwaysEvening) = count;
    final soft = RondoText.caption.copyWith(fontSize: 14, color: p.soft);
    final inLibrary =
        ref.watch(libraryAlbumsProvider).valueOrNull?.containsKey(album.id) ??
        false;
    return InkWell(
      onTap: inLibrary ? () => openAlbum(context, album) : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 18),
                child: Text('$number', style: soft.copyWith(fontSize: 15)),
              ),
              const SizedBox(width: 14),
              CoverArt(
                size: 46,
                radius: 8,
                image: ref.watch(imageServiceProvider).itemImage(album),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TitleLines(
                  title: album.name,
                  subtitle: listens == 0
                      ? s.songCount(songs)
                      : alwaysEvening
                      ? s.timesInTheEvening(listens)
                      : s.playedThroughTimes(listens),
                  titleStyle: RondoText.rowTitle,
                  subtitleLines: 2,
                ),
              ),
              if (listens > 0) ...[
                const SizedBox(width: 12),
                ExcludeSemantics(child: Text('$listens', style: soft)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 5; i++)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            spacing: 14,
            children: [
              ShimmerBox(width: 42, height: 14),
              ShimmerBox(width: 46, height: 46, radius: 8),
              Expanded(child: ShimmerBox(height: 28, radius: 6)),
            ],
          ),
        ),
    ],
  );
}
