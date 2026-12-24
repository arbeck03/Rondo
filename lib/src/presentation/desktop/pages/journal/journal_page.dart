import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/domain/providers/clock_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/journal_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/listening_rings.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/year_view.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/listenbrainz_connect_form.dart';

/// What the journal shows: a day, week, month or year.
enum JournalView {
  day(JournalSpan.day),
  week(JournalSpan.week),
  month(JournalSpan.month),
  year(null);

  const JournalView(this.span);

  /// Null for the year, which has its own page.
  final JournalSpan? span;

  String label(S s) => switch (this) {
    day => s.spanDay,
    week => s.spanWeek,
    month => s.spanMonth,
    year => s.spanYear,
  };
}

/// Kept while the app runs, so going back finds the journal as it was left.
final journalViewProvider = StateProvider<JournalView>((_) => JournalView.day);

/// The day looked at; null is today.
final journalDayProvider = StateProvider<DateTime?>((_) => null);

/// The chips over the journal, the same on every page of it.
class JournalViews extends ConsumerWidget {
  const JournalViews({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DeskChips<JournalView>(
    options: {
      for (final view in JournalView.values) view: view.label(S.of(context)),
    },
    value: ref.watch(journalViewProvider),
    onChanged: (view) => ref.read(journalViewProvider.notifier).state = view,
  );
}

/// The journal (boards `Journal` and `Year`): what was played, from the
/// history on this computer and ListenBrainz.
class DeskJournalPage extends ConsumerWidget {
  const DeskJournalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(journalViewProvider);
    final day = ref.watch(journalDayProvider) ?? ref.watch(clockProvider)();
    return SingleChildScrollView(
      key: ValueKey(view),
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
        DeskMetrics.contentBottom,
      ),
      child: switch (view.span) {
        final span? => _SpanView(span: span, day: day),
        null => YearView(year: day.year),
      },
    );
  }
}

class _SpanView extends ConsumerWidget {
  const _SpanView({required this.span, required this.day});

  final JournalSpan span;
  final DateTime day;

  static DateTime _moved(JournalSpan span, DateTime day, int by) =>
      switch (span) {
        JournalSpan.day => DateTime(day.year, day.month, day.day + by),
        JournalSpan.week => DateTime(day.year, day.month, day.day + 7 * by),
        JournalSpan.month => DateTime(day.year, day.month + by),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final (from, to) = span.around(day);
    final journal = ref.watch(journalProvider((from, to)));
    final last = DateTime(to.year, to.month, to.day - 1);
    final now = ref.watch(clockProvider)();
    final (title, subtitle) = switch (span) {
      JournalSpan.day => (
        journalDate('EEEE', from),
        journalDate(from.year == now.year ? 'd MMMM' : 'd MMMM y', from),
      ),
      JournalSpan.week => (
        '${journalDate(from.month == last.month ? 'd' : 'd MMMM', from)} – '
            '${journalDate('d MMMM', last)}',
        journalDate('y', last),
      ),
      JournalSpan.month => (journalDate('MMMM', from), journalDate('y', from)),
    };
    void move(int by) => ref.read(journalDayProvider.notifier).state = _moved(
      span,
      day,
      by,
    );
    final (before, after) = switch (span) {
      JournalSpan.day => (s.dayBefore, s.dayAfter),
      JournalSpan.week => (s.weekBefore, s.weekAfter),
      JournalSpan.month => (s.monthBefore, s.monthAfter),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final left = SizedBox(
          width: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ring(context, ref, journal),
              if (span == JournalSpan.day) ...[
                const SizedBox(height: 26),
                _LastDays(day: from),
              ],
            ],
          ),
        );
        final right = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (journal != null && journal.plays.isEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: DeskEmptyState(
                  icon: DeskIcons.journal,
                  title: s.nothingPlayedThen,
                  message: s.nothingPlayedThenText,
                ),
              )
            else if (journal != null && span == JournalSpan.day)
              ..._sittings(ref, s, journal)
            else if (journal != null) ...[
              if (journal.topAlbums.isNotEmpty) ...[
                DeskSectionHeader(title: s.albums),
                for (final (i, count) in journal.topAlbums.take(8).indexed)
                  AlbumCountRow(number: i + 1, count: count),
                const SizedBox(height: 18),
              ],
              DeskSectionHeader(title: s.artists),
              for (final (i, count) in journal.topArtists.take(5).indexed)
                ArtistCountRow(number: i + 1, count: count),
            ],
            const SizedBox(height: 20),
            const _JournalNote(),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: DeskText.pageTitle.copyWith(
                          color: palette.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: DeskText.body.copyWith(
                        fontWeight: FontWeight.w400,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DeskIconButton(
                      icon: DeskIcons.back,
                      label: before,
                      size: 40,
                      onPressed: () => move(-1),
                    ),
                    const SizedBox(width: 12),
                    DeskIconButton(
                      icon: DeskIcons.forward,
                      label: after,
                      size: 40,
                      onPressed: to.isAfter(now) ? null : () => move(1),
                    ),
                    const SizedBox(width: 12),
                    const JournalViews(),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 26),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 56,
                children: [
                  left,
                  Expanded(child: right),
                ],
              )
            else ...[
              Center(child: left),
              const SizedBox(height: 26),
              right,
            ],
          ],
        );
      },
    );
  }

  Widget _ring(BuildContext context, WidgetRef ref, ListeningJournal? journal) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final now = ref.watch(clockProvider)();
    final isDay = span == JournalSpan.day;
    final time = journal == null ? '' : listeningLabel(s, journal.length);
    final centre = SizedBox(
      width: isDay ? 200 : 150,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              style: DeskText.hero.copyWith(
                fontSize: isDay ? 52 : 36,
                height: 1,
                color: palette.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              journal == null
                  ? ''
                  : s.albumsAndSongs(
                      s.albumCount(journal.albumCount),
                      s.songCount(journal.plays.length),
                    ),
              style: DeskText.menu.copyWith(
                fontWeight: FontWeight.w400,
                color: palette.muted,
              ),
            ),
          ],
        ),
      ),
    );
    if (isDay) {
      double hourOf(DateTime at) => at.hour + at.minute / 60;
      final today =
          journal != null &&
          !now.isBefore(journal.from) &&
          now.isBefore(journal.to);
      return Semantics(
        label: s.dayRingLabel(time),
        child: DayRing(
          now: today ? hourOf(now) : null,
          arcs: [
            for (final part in journal?.parts ?? const <RingPart>[])
              (
                from: hourOf(part.start),
                to: (hourOf(part.start) + part.length.inSeconds / 3600).clamp(
                  0,
                  24,
                ),
                color:
                    albumColour(context, ref, albumOfSong(part.song)) ??
                    palette.muted,
              ),
          ],
          child: centre,
        ),
      );
    }
    return Semantics(
      label: s.spanRingLabel(time),
      child: WedgeRing(
        size: 360,
        wedges: [
          for (final day in journal?.days ?? const <ListeningJournal>[])
            (
              value: day.length.inSeconds.toDouble(),
              color: topColour(context, ref, day),
              label: span == JournalSpan.week
                  ? journalDate('E', day.from)
                  : day.from.day % 7 == 1
                  ? '${day.from.day}'
                  : '',
            ),
        ],
        child: centre,
      ),
    );
  }

  List<Widget> _sittings(WidgetRef ref, S s, ListeningJournal journal) {
    final playing = ref.watch(
      playbackProvider.select(
        (state) => switch (state.currentMediaIndex) {
          final index? when state.status.isPlaying =>
            state.songs.elementAtOrNull(index)?.albumId,
          _ => null,
        },
      ),
    );
    final now = ref.watch(clockProvider)();
    final sittings = journal.sittings.reversed.toList();
    return [
      for (final (i, sitting) in sittings.indexed)
        _sittingRow(
          s,
          sitting,
          onNow:
              i == 0 &&
              playing != null &&
              playing == sitting.plays.first.song.albumId &&
              now.difference(sitting.end) < sittingBreak,
          first: i == sittings.length - 1,
        ),
    ];
  }

  Widget _sittingRow(
    S s,
    Sitting sitting, {
    required bool onNow,
    required bool first,
  }) {
    final album = sitting.album;
    final song = sitting.plays.first.song;
    final item = album?.item ?? albumOfSong(song);
    return JournalRow(
      leading: journalDate('HH:mm', sitting.start),
      leadingWidth: 46,
      height: 66,
      coverSize: 48,
      item: item,
      title: item.name.isEmpty ? song.name : item.name,
      subtitle: onNow
          ? s.onNow
          : first
          ? s.firstThingPlayed
          : sitting.isElsewhere
          ? s.fromListenBrainz
          : sitting.isWhole
          ? s.startToFinish
          : album != null
          ? s.someOfSongs(sitting.different, album.length)
          : song.artistLabel,
      opens: album != null,
    );
  }
}

/// The seven days up to [day] as bars, on the weekday they were; a click
/// opens the day.
class _LastDays extends ConsumerWidget {
  const _LastDays({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final days = [
      for (var back = 0; back < 7; back++)
        DateTime(day.year, day.month, day.day - back),
    ]..sort((a, b) => a.weekday.compareTo(b.weekday));
    final journals = [
      for (final day in days)
        ref.watch(journalProvider(JournalSpan.day.around(day))),
    ];
    final most = [
      for (final journal in journals) journal?.length.inSeconds ?? 0,
    ].fold(1, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.lastSevenDays,
          style: DeskText.body.copyWith(color: palette.text),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [
            for (final (i, date) in days.indexed)
              Expanded(
                child: DeskPressable(
                  onPressed: () =>
                      ref.read(journalDayProvider.notifier).state = date,
                  label: s.dayBarLabel(
                    journalDate('EEEE d MMMM', date),
                    listeningLabel(s, journals[i]?.length ?? Duration.zero),
                  ),
                  selected: date == day,
                  radius: 10,
                  builder: (context, hovered) => SizedBox(
                    height: 156,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height:
                              6 +
                              114 * (journals[i]?.length.inSeconds ?? 0) / most,
                          decoration: BoxDecoration(
                            color: (journals[i]?.plays.isEmpty ?? true)
                                ? palette.surface
                                : topColour(context, ref, journals[i]!) ??
                                      palette.muted,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          journalDate('E', date),
                          maxLines: 1,
                          style: DeskText.small.copyWith(
                            fontWeight: FontWeight.w400,
                            color: date == day || hovered
                                ? palette.text
                                : palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Where the journal comes from, and the way to connect ListenBrainz.
class _JournalNote extends ConsumerWidget {
  const _JournalNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final account = ref.watch(listenBrainzAccountProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          s.journalNote,
          style: DeskText.menu.copyWith(
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: AppPalette.from(context).muted,
          ),
        ),
        if (account.status != ListenBrainzStatus.loading &&
            account.userName == null)
          PillButton(
            label: s.connectListenBrainz,
            onPressed: () => unawaited(
              showDeskForm<void>(
                context,
                builder: (_) => const ListenBrainzConnectForm(),
              ),
            ),
          ),
      ],
    );
  }
}
