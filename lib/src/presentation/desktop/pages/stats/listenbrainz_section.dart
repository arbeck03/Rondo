import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_stats.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/listenbrainz_connect_form.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// The signed-in ListenBrainz user's statistics, the same data the phone's
/// Stats page shows, laid out in cards below the year.
class ListenBrainzSection extends ConsumerStatefulWidget {
  const ListenBrainzSection({super.key});

  @override
  ConsumerState<ListenBrainzSection> createState() => _ListenBrainzSectionState();
}

/// The gap between the page's cards.
const _gap = 20.0;

/// Rows in a top list before "See all".
const _collapsed = 5;

final _numbers = NumberFormat.decimalPattern();

String _n(int value) => _numbers.format(value);

// The page's dates are English like the rest of the copy; this also avoids
// intl's date data, which the app does not load.
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class _ListenBrainzSectionState extends ConsumerState<ListenBrainzSection> {
  var _allArtists = false;
  var _allAlbums = false;
  var _allSongs = false;

  void _refresh() {
    final range = ref.read(statsRangeProvider);
    ref
      ..invalidate(listenBrainzStatsProvider(range))
      ..invalidate(artistListeningTimeProvider(range));
  }

  /// ListenBrainz's own stats page, when the account is on listenbrainz.org.
  Uri? _siteUrl(ListenBrainzAccount account, StatsRange range) {
    final user = account.userName;
    if (user == null || account.apiUrl != ListenBrainzClient.defaultApiUrl) {
      return null;
    }
    return Uri.https('listenbrainz.org', '/user/$user/stats/', {
      'range': range.apiValue,
    });
  }

  String _ago(DateTime time) {
    final s = S.of(context);
    final age = DateTime.now().difference(time.toLocal());
    if (age.inMinutes < 1) return s.justNow;
    if (age.inHours < 1) return s.minutesAgo(age.inMinutes);
    if (age.inDays < 1) return s.hoursAgo(age.inHours);
    if (age.inDays == 1) return s.yesterday;
    return s.daysAgo(age.inDays);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final range = ref.watch(statsRangeProvider);
    final account = ref.watch(listenBrainzAccountProvider);
    final stats = ref.watch(listenBrainzStatsProvider(range));
    final loaded = stats.valueOrNull;
    final site = _siteUrl(account, range);
    final updated = loaded?.lastUpdated;
    final subtitle = [
      ?account.userName,
      if (updated != null) s.updatedAgo(_ago(updated)),
    ].join(' · ');
    final connected = account.userName != null;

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
                    s.fromListenBrainz,
                    style: DeskText.sectionTitle.copyWith(
                      color: AppPalette.from(context).text,
                    ),
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: DeskText.caption.copyWith(
                      color: AppPalette.from(context).muted,
                    ),
                  ),
              ],
            ),
            if (connected)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  DeskIconButton(
                    icon: DeskIcons.refresh,
                    label: s.refreshStats,
                    onPressed: stats.isLoading ? null : _refresh,
                  ),
                  DeskChips<StatsRange>(
                    options: {
                      StatsRange.thisWeek: s.thisWeek,
                      StatsRange.thisMonth: s.thisMonth,
                      StatsRange.thisYear: s.thisYear,
                      StatsRange.allTime: s.allTime,
                    },
                    value: range,
                    onChanged: (value) =>
                        ref.read(statsRangeProvider.notifier).state = value,
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 16),
        ..._body(account, stats, site),
      ],
    );
  }

  List<Widget> _body(
    ListenBrainzAccount account,
    AsyncValue<ListenBrainzStats?> stats,
    Uri? site,
  ) {
    final s = S.of(context);
    if (account.status == ListenBrainzStatus.loading) return const [];
    if (account.userName == null) {
      return [
        DeskEmptyState(
            icon: DeskIcons.stats,
            title: s.connectListenBrainzForStats,
            message: s.connectListenBrainzForStatsMessage,
            actionLabel: s.connect,
            onAction: () => unawaited(
              showDeskForm<void>(
                context,
                builder: (_) => const ListenBrainzConnectForm(),
              ),
            ),
          ),
      ];
    }
    return stats.when(
      skipLoadingOnRefresh: false,
      loading: () => [
        Center(
            child: SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppPalette.from(context).accent,
              ),
            ),
          ),
      ],
      error: (_, _) => [
        DeskEmptyState(
            icon: DeskIcons.offline,
            title: ref.watch(isOfflineProvider)
                ? s.youAreOffline
                : s.couldNotLoadStats,
            message: s.listenBrainzUnreachable,
            actionLabel: s.retry,
            onAction: _refresh,
          ),
      ],
      data: (data) {
        if (data == null || data.isEmpty) {
          return [
            DeskEmptyState(
                icon: DeskIcons.stats,
                title: s.noStatsYet,
                message: s.noStatsYetMessage,
              ),
          ];
        }
        final chart = activityChart(data.range, data.activity);
        final hourly = data.hourly;
        final hasHeatmap =
            hourly != null && hourly.any((row) => row.any((v) => v > 0));
        final hasChart = chart.bars.isNotEmpty;
        return [
          _Summary(stats: data, chart: chart),
          if (hasChart || hasHeatmap) ...[
            const SizedBox(height: _gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  if (hasChart)
                    Expanded(
                      flex: 588,
                      child: _Activity(stats: data, chart: chart),
                    ),
                  if (hasHeatmap)
                    Expanded(flex: 520, child: _Heatmap(hourlyUtc: hourly)),
                ],
              ),
            ),
          ],
          if (data.artists.isNotEmpty ||
              data.albums.isNotEmpty ||
              data.songs.isNotEmpty) ...[
            const SizedBox(height: _gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  Expanded(
                    child: _TopArtists(
                      stats: data,
                      all: _allArtists,
                      onToggle: () =>
                          setState(() => _allArtists = !_allArtists),
                    ),
                  ),
                  Expanded(
                    child: _TopAlbums(
                      stats: data,
                      all: _allAlbums,
                      onToggle: () => setState(() => _allAlbums = !_allAlbums),
                    ),
                  ),
                  Expanded(
                    child: _TopSongs(
                      stats: data,
                      all: _allSongs,
                      onToggle: () => setState(() => _allSongs = !_allSongs),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (data.countries.isNotEmpty) ...[
            const SizedBox(height: _gap),
            _Countries(stats: data),
          ],
          const SizedBox(height: 24),
          _Footer(connected: account.isConnected, site: site),
        ];
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Pieces.

/// A surface card with the board's border and padding.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = 20});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.panel),
        border: Border.all(color: palette.raised),
      ),
      child: child,
    );
  }
}

/// A card's title, an optional line under it and something on the right.
class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: DeskText.emptyTitle.copyWith(color: palette.text),
                ),
              ),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    subtitle!,
                    style: DeskText.menu.copyWith(
                      fontWeight: FontWeight.w500,
                      color: palette.muted,
                    ),
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// The accent note at the right of a card header.
class _HeaderNote extends StatelessWidget {
  const _HeaderNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text,
      style: DeskText.columnHeader.copyWith(
        color: AppPalette.from(context).accent,
      ),
    ),
  );
}

/// "See all" and "Play all" at the right of a list card.
class _CardAction extends StatelessWidget {
  const _CardAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      label: label,
      radius: 8,
      builder: (context, hovered) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: Text(
          label,
          style: DeskText.menu.copyWith(
            color: hovered ? palette.text : palette.muted,
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.stats, required this.chart});

  final ListenBrainzStats stats;
  final ActivityChart chart;

  /// "last week", "Nov", "2025": the period the listens are compared with.
  String? _previousLabel(S s) {
    final slots = stats.activity;
    if (slots.isEmpty) return null;
    final first = slots.first.start;
    return switch (stats.range) {
      StatsRange.thisWeek => s.lastWeek,
      StatsRange.thisMonth => _months[first.month - 1],
      StatsRange.thisYear => '${first.year}',
      StatsRange.allTime => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final change = chart.changePercent;
    final previous = _previousLabel(s);
    final countries = stats.countryCount ?? 0;
    String total(int? value) => value == null ? '–' : _n(value);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          _StatCard(
            label: s.listens,
            value: _n(chart.total),
            note: change == null || previous == null
                ? null
                : s.changeVs(
                    '${change >= 0 ? '+' : '−'}${change.abs()}%',
                    previous,
                  ),
          ),
          _StatCard(
            label: s.artists,
            value: total(stats.totalArtists),
            note: countries == 0 ? null : s.fromCountries(countries),
          ),
          _StatCard(label: s.albums, value: total(stats.totalAlbums)),
          _StatCard(label: s.songs, value: total(stats.totalSongs)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.note});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Expanded(
      child: MergeSemantics(
        child: _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: DeskText.menu.copyWith(color: palette.muted),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: DeskText.pageTitle.copyWith(
                  fontSize: 34,
                  color: palette.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                note ?? '',
                style: DeskText.menu.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({required this.stats, required this.chart});

  final ListenBrainzStats stats;
  final ActivityChart chart;

  List<String> _axisLabels() {
    final bars = chart.bars;
    switch (stats.range) {
      case StatsRange.thisWeek:
        return [
          for (final b in bars) _days[b.start.weekday - 1].substring(0, 3),
        ];
      case StatsRange.thisMonth:
        return ['1', '8', '15', '22', '${bars.length}'];
      case StatsRange.thisYear:
        return [
          for (final b in bars) _months[b.start.month - 1].substring(0, 3),
        ];
      case StatsRange.allTime:
        final first = bars.first.start.year;
        final last = bars.last.start.year;
        if (first == last) return ['$first'];
        final middle = bars[bars.length ~/ 2].start.year;
        return [
          '$first',
          if (bars.length > 4 && middle != first && middle != last) '$middle',
          '$last',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final busiest = chart.busiest;
    final first = chart.bars.first.start;
    final caption = switch (stats.range) {
      StatsRange.thisWeek => s.listensPerDayThisWeek,
      StatsRange.thisMonth => s.listensPerDayIn(_months[first.month - 1]),
      StatsRange.thisYear => s.listensPerMonthIn('${first.year}'),
      StatsRange.allTime => s.listensPerYear,
    };
    final busiestLabel = busiest == null
        ? null
        : switch (stats.range) {
            StatsRange.thisWeek => _days[busiest.start.weekday - 1],
            StatsRange.thisMonth =>
              '${_months[busiest.start.month - 1].substring(0, 3)} '
                  '${busiest.start.day}',
            StatsRange.thisYear => _months[busiest.start.month - 1],
            StatsRange.allTime => '${busiest.start.year}',
          };
    final max = math.max(chart.maxListens, 1);
    final dim = Color.lerp(palette.surface, palette.accent, 0.42)!;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            title: s.listeningActivity,
            subtitle: caption,
            trailing: busiest == null
                ? null
                : _HeaderNote(
                    s.busiest(busiestLabel!, _n(busiest.listens ?? 0)),
                  ),
          ),
          const SizedBox(height: 24),
          ExcludeSemantics(
            child: SizedBox(
              height: 176,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: chart.bars.length > 40 ? 2 : 5,
                children: [
                  for (final bar in chart.bars)
                    Expanded(
                      child: Tooltip(
                        message: '${bar.listens ?? 0}',
                        child: Container(
                          height: (bar.listens ?? 0) == 0
                              ? 2
                              : math.max(4, bar.listens! / max * 172),
                          decoration: BoxDecoration(
                            color: (bar.listens ?? 0) == 0
                                ? palette.raised
                                : identical(bar, busiest)
                                ? palette.accent
                                : dim,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final label in _axisLabels())
                  Text(
                    label,
                    style: DeskText.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: palette.muted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.hourlyUtc});

  final List<List<int>> hourlyUtc;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final offset = DateTime.now().timeZoneOffset;
    final grid = localHeatmap(hourlyUtc, offset, bucketHours: 1);
    final max = grid.expand((row) => row).fold(0, math.max);
    // The peak is named by three-hour window, like the phone's.
    final windows = localHeatmap(hourlyUtc, offset);
    var peakDay = 0;
    var peakSlot = 0;
    for (var d = 0; d < 7; d++) {
      for (var w = 0; w < windows[d].length; w++) {
        if (windows[d][w] > windows[peakDay][peakSlot]) {
          peakDay = d;
          peakSlot = w;
        }
      }
    }
    final shades = [
      palette.raised,
      for (final t in const [0.25, 0.45, 0.7, 1.0])
        Color.lerp(palette.raised, palette.accent, t)!,
    ];
    final label = DeskText.small.copyWith(
      fontWeight: FontWeight.w600,
      color: palette.muted,
    );
    Widget swatch(Color color) => Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            title: s.whenYouListen,
            subtitle: s.byWeekdayAndHour,
            trailing: _HeaderNote(
              s.peak(
                '${_days[peakDay]} ${peakSlot * 3}–${peakSlot * 3 + 3}',
              ),
            ),
          ),
          const SizedBox(height: 20),
          ExcludeSemantics(
            child: Column(
              spacing: 4,
              children: [
                for (var d = 0; d < 7; d++)
                  Row(
                    spacing: 4,
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(_days[d].substring(0, 3), style: label),
                      ),
                      for (final value in grid[d])
                        Expanded(
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: shades[heatLevel(value, max)],
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const SizedBox(width: 34),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final hour in const [0, 6, 12, 18, 23])
                            Text('$hour', style: label),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          ExcludeSemantics(
            child: Row(
              spacing: 5,
              children: [
                Text(s.less, style: label),
                for (final shade in shades) swatch(shade),
                Text(s.more, style: label),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A list card: title, action, ranked rows.
class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.title,
    required this.rows,
    this.action,
    this.footer,
  });

  final String title;
  final Widget? action;
  final List<Widget> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => _Card(
    padding: 0,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(title: title, trailing: action),
          const SizedBox(height: 10),
          ...rows,
          ?footer,
        ],
      ),
    ),
  );
}

/// A ranked row: number, picture, one or two lines and a count.
class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.picture,
    required this.title,
    required this.count,
    this.subtitle,
    this.onPressed,
    this.onMenu,
  });

  final int rank;
  final Widget picture;
  final String title;
  final String? subtitle;
  final String count;
  final VoidCallback? onPressed;
  final void Function(Offset position)? onMenu;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    Widget row(bool hovered) => Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      color: hovered && onPressed != null ? palette.raised : Colors.transparent,
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              style: DeskText.menu.copyWith(color: palette.muted),
            ),
          ),
          picture,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.bodyStrong.copyWith(color: palette.text),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.caption.copyWith(
                      fontSize: 13,
                      color: palette.muted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            count,
            style: DeskText.caption.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: palette.muted,
            ),
          ),
        ],
      ),
    );
    if (onPressed == null) return MergeSemantics(child: row(false));
    return DeskPressable(
      onPressed: onPressed,
      onSecondaryTap: onMenu,
      builder: (context, hovered) => row(hovered),
    );
  }
}

/// The picture of a list row: the library's, else ListenBrainz's.
ImageProvider? _picture(WidgetRef ref, LibraryItem? owned, String? url) {
  if (owned != null) return ref.read(imageServiceProvider).itemImage(owned);
  if (url != null) return CachedNetworkImageProvider(url);
  return null;
}

bool _catalogueOpen(WidgetRef ref) =>
    ref.watch(catalogSourceProvider(MusicBrainzCatalogSource.sourceId)) != null;

class _TopArtists extends ConsumerWidget {
  const _TopArtists({
    required this.stats,
    required this.all,
    required this.onToggle,
  });

  final ListenBrainzStats stats;
  final bool all;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    // Ranked by time listened when the listens are loaded, else by play
    // count (ListenBrainz's own statistic), as on the phone.
    final time = ref
        .watch(artistListeningTimeProvider(stats.range))
        .valueOrNull;
    final rows = time != null && time.artists.isNotEmpty
        ? [
            for (final a in time.artists.take(statsListLength))
              (
                artist: StatsArtist(
                  name: a.name,
                  mbid: a.mbid,
                  listens: a.listens,
                ),
                label: formatListeningTime(a.time),
              ),
          ]
        : [
            for (final a in stats.artists)
              (artist: a, label: s.listensCount(a.listens)),
          ];
    final shown = all ? rows : rows.take(_collapsed).toList();
    final estimated = time?.estimatedListens ?? 0;
    return _ListCard(
      title: s.topArtists,
      action: rows.length > _collapsed
          ? _CardAction(label: all ? s.showLess : s.seeAll, onPressed: onToggle)
          : null,
      rows: [
        for (final (i, row) in shown.indexed)
          _ArtistRow(rank: i + 1, artist: row.artist, count: row.label),
      ],
      footer: time != null && estimated > 0
          ? Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                s.estimatedListens(_n(estimated), _n(time.listens)),
                style: DeskText.caption.copyWith(
                  color: AppPalette.from(context).muted,
                ),
              ),
            )
          : null,
    );
  }
}

class _ArtistRow extends ConsumerWidget {
  const _ArtistRow({
    required this.rank,
    required this.artist,
    required this.count,
  });

  final int rank;
  final StatsArtist artist;
  final String count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = ref.watch(statsArtistMatchProvider(artist.name)).valueOrNull;
    final mbid = artist.mbid;
    final catalogue = mbid != null && _catalogueOpen(ref);
    return _RankRow(
      rank: rank,
      picture: DeskCover(
        size: 40,
        circle: true,
        image: _picture(ref, owned, null),
      ),
      title: artist.name,
      count: count,
      onPressed: owned != null
          ? () => openItem(context, owned)
          : catalogue
          ? () => openCatalogueArtist(
              context,
              CatalogArtist(
                source: MusicBrainzCatalogSource.sourceId,
                id: mbid,
                name: artist.name,
              ),
            )
          : null,
      onMenu: owned == null
          ? null
          : (position) => unawaited(
              showItemMenu(context, ref, owned, position: position),
            ),
    );
  }
}

class _TopAlbums extends StatelessWidget {
  const _TopAlbums({
    required this.stats,
    required this.all,
    required this.onToggle,
  });

  final ListenBrainzStats stats;
  final bool all;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final albums = stats.albums;
    final shown = all ? albums : albums.take(_collapsed).toList();
    return _ListCard(
      title: s.topAlbums,
      action: albums.length > _collapsed
          ? _CardAction(label: all ? s.showLess : s.seeAll, onPressed: onToggle)
          : null,
      rows: [
        for (final (i, album) in shown.indexed)
          _AlbumRow(rank: i + 1, album: album),
      ],
    );
  }
}

class _AlbumRow extends ConsumerWidget {
  const _AlbumRow({required this.rank, required this.album});

  final int rank;
  final StatsAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final owned = ref
        .watch(
          statsAlbumMatchProvider((name: album.name, artist: album.artistName)),
        )
        .valueOrNull;
    final mbid = album.releaseGroupMbid;
    final catalogue = mbid != null && _catalogueOpen(ref);
    return _RankRow(
      rank: rank,
      picture: DeskCover(
        size: 40,
        radius: 8,
        fallback: DeskIcons.disc,
        image: _picture(ref, owned, album.coverUrl),
      ),
      title: album.name,
      subtitle: album.artistName,
      count: s.listensCount(album.listens),
      onPressed: owned != null
          ? () => openItem(context, owned)
          : catalogue
          ? () => openCatalogueAlbum(
              context,
              CatalogAlbum(
                source: MusicBrainzCatalogSource.sourceId,
                id: mbid,
                title: album.name,
                releaseType: CatalogReleaseType.album,
                artistName: album.artistName,
                coverUrl: album.coverUrl,
              ),
            )
          : null,
      onMenu: owned == null
          ? null
          : (position) => unawaited(
              showItemMenu(context, ref, owned, position: position),
            ),
    );
  }
}

class _TopSongs extends ConsumerWidget {
  const _TopSongs({
    required this.stats,
    required this.all,
    required this.onToggle,
  });

  final ListenBrainzStats stats;
  final bool all;
  final VoidCallback onToggle;

  /// Plays the top songs found in the library, from [first] if given.
  static Future<void> play(
    BuildContext context,
    WidgetRef ref,
    ListenBrainzStats stats, {
    LibraryItem? first,
  }) async {
    final s = S.of(context);
    final found = await Future.wait([
      for (final song in stats.songs)
        ref.read(
          statsSongMatchProvider((
            name: song.title,
            artist: song.artistName,
          )).future,
        ),
    ]);
    final seen = <String>{};
    final songs = [
      for (final song in found.nonNulls)
        if (seen.add(song.id)) song,
    ];
    if (songs.isEmpty) {
      if (context.mounted) showDeskToast(context, s.noTopSongsInLibrary);
      return;
    }
    final start = first == null
        ? 0
        : songs.indexWhere((song) => song.id == first.id);
    final ordered = start <= 0
        ? songs
        : [...songs.sublist(start), ...songs.sublist(0, start)];
    final set = LibraryItem(
      id: 'stats:${stats.range.apiValue}',
      name: '${s.topSongs} · ${stats.range.label}',
      kind: ItemKind.playlist,
      readOnly: true,
    );
    await ref.read(setPlaybackProvider.notifier).playSongs(set, ordered);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final songs = stats.songs;
    final shown = all ? songs : songs.take(_collapsed).toList();
    final offline = ref.watch(isOfflineProvider);
    return _ListCard(
      title: s.topSongs,
      action: offline
          ? null
          : _CardAction(
              label: s.playAll,
              onPressed: () => unawaited(play(context, ref, stats)),
            ),
      rows: [
        for (final (i, song) in shown.indexed)
          _SongRow(rank: i + 1, song: song, stats: stats),
      ],
      footer: songs.length > _collapsed
          ? Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _CardAction(
                  label: all ? s.showLess : s.showAllCount(songs.length),
                  onPressed: onToggle,
                ),
              ),
            )
          : null,
    );
  }
}

class _SongRow extends ConsumerWidget {
  const _SongRow({required this.rank, required this.song, required this.stats});

  final int rank;
  final StatsSong song;
  final ListenBrainzStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = ref
        .watch(
          statsSongMatchProvider((name: song.title, artist: song.artistName)),
        )
        .valueOrNull;
    return _RankRow(
      rank: rank,
      picture: DeskCover(
        size: 40,
        radius: 8,
        fallback: DeskIcons.disc,
        image: _picture(ref, owned, song.coverUrl),
      ),
      title: song.title,
      subtitle: song.artistName,
      count: '${_n(song.listens)}×',
      onPressed: owned == null
          ? null
          : () => unawaited(_TopSongs.play(context, ref, stats, first: owned)),
      onMenu: owned == null
          ? null
          : (position) => unawaited(
              showItemMenu(
                context,
                ref,
                owned,
                position: position,
              ),
            ),
    );
  }
}

class _Countries extends StatelessWidget {
  const _Countries({required this.stats});

  final ListenBrainzStats stats;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final total = stats.countries.fold(0, (n, c) => n + c.artistCount);
    final top = stats.countries.fold(0, (n, c) => math.max(n, c.artistCount));
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(title: s.whereArtistsAreFrom),
          const SizedBox(height: 14),
          for (final country in stats.countries)
            MergeSemantics(
              child: SizedBox(
                height: 36,
                child: Row(
                  children: [
                    SizedBox(
                      width: 154,
                      child: Text(
                        country.code.isEmpty ? s.other : country.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.bodyStrong.copyWith(
                          color: palette.text,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ExcludeSemantics(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: top == 0 ? 0 : country.artistCount / top,
                            minHeight: 8,
                            color: palette.accent,
                            backgroundColor: palette.raised,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 96,
                      child: Text(
                        s.artistsCount(country.artistCount),
                        style: DeskText.menu.copyWith(
                          fontWeight: FontWeight.w500,
                          color: palette.muted,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${total == 0 ? 0 : (country.artistCount * 100 / total).round()}%',
                        textAlign: TextAlign.right,
                        style: DeskText.menu.copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.connected, required this.site});

  final bool connected;
  final Uri? site;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            connected ? s.statsFooterConnected : s.statsFooterReconnect,
            style: DeskText.menu.copyWith(
              fontWeight: FontWeight.w500,
              color: palette.muted,
            ),
          ),
        ),
        if (site != null)
          DeskPressable(
            label: s.openListenBrainz,
            radius: 8,
            onPressed: () => unawaited(
              launchUrl(site!, mode: LaunchMode.externalApplication),
            ),
            builder: (context, hovered) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  DeskIcon(DeskIcons.openOut, size: 16, color: palette.text),
                  Text(
                    s.openListenBrainz,
                    style: DeskText.menu.copyWith(
                      fontWeight: FontWeight.w700,
                      color: palette.text,
                      decoration: hovered ? TextDecoration.underline : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
