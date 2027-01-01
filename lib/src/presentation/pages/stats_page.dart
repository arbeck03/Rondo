import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_stats.dart';
import 'package:jplayer/src/core/listenbrainz/listening_time.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_stats_provider.dart';
import 'package:jplayer/src/domain/providers/listening_time_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/listenbrainz_connect_form.dart';
import 'package:jplayer/src/presentation/widgets/scrollable_page_scaffold.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// ListenBrainz listening statistics (`X-Stats` in the design canvas).
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  static const _collapsed = 5;

  var _allArtists = false;
  var _allSongs = false;

  final _numbers = NumberFormat.decimalPattern();

  String _n(int value) => _numbers.format(value);

  void _refresh() {
    final range = ref.read(statsRangeProvider);
    ref
      ..invalidate(listenBrainzStatsProvider(range))
      ..invalidate(artistListeningTimeProvider(range));
  }

  void _connect() => unawaited(
    ServiceSheet.show(context, const ListenBrainzSheet()),
  );

  Uri? _siteUrl(ListenBrainzAccount account, StatsRange range) {
    final user = account.userName;
    if (user == null || account.apiUrl != ListenBrainzClient.defaultApiUrl) {
      return null;
    }
    return Uri.https(
      'listenbrainz.org',
      '/user/$user/stats/',
      {'range': range.apiValue},
    );
  }

  void _share(ListenBrainzStats stats, Uri? site) {
    final chart = activityChart(stats.range, stats.activity);
    final period = stats.range.label.toLowerCase();
    final lines = [
      'My listening, $period: ${_n(chart.total)} listens',
      if (stats.artists.isNotEmpty)
        'Top artists: ${stats.artists.take(3).map((a) => a.name).join(', ')}',
      if (stats.songs.isNotEmpty)
        'Top song: ${stats.songs.first.title} by ${stats.songs.first.artistName}',
      ?site?.toString(),
    ];
    unawaited(
      SharePlus.instance.share(
        ShareParams(text: lines.join('\n'), subject: 'My ListenBrainz stats'),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Navigation.

  void _openArtist(StatsArtist artist, LibraryItem? owned) {
    if (owned != null) {
      unawaited(
        context.pushNamed(
          branchAwareName(context, Routes.artist),
          extra: {'artist': owned},
        ),
      );
      return;
    }
    final mbid = artist.mbid;
    if (mbid == null) return;
    unawaited(
      context.pushNamed(
        branchAwareName(context, Routes.catalogArtist),
        extra: {
          'artist': CatalogArtist(
            source: MusicBrainzCatalogSource.sourceId,
            id: mbid,
            name: artist.name,
          ),
        },
      ),
    );
  }

  void _openAlbum(StatsAlbum album, LibraryItem? owned) {
    if (owned != null) {
      unawaited(
        context.pushNamed(
          branchAwareName(context, Routes.album),
          extra: {'album': owned},
        ),
      );
      return;
    }
    final mbid = album.releaseGroupMbid;
    if (mbid == null) return;
    unawaited(
      context.pushNamed(
        branchAwareName(context, Routes.catalogAlbum),
        extra: {
          'album': CatalogAlbum(
            source: MusicBrainzCatalogSource.sourceId,
            id: mbid,
            title: album.name,
            releaseType: CatalogReleaseType.album,
            artistName: album.artistName,
            coverUrl: album.coverUrl,
          ),
        },
      ),
    );
  }

  bool get _catalogOpen =>
      ref.watch(catalogSourceProvider(MusicBrainzCatalogSource.sourceId)) !=
      null;

  /// Plays the top songs found in the library, from [first] if given.
  Future<void> _playSongs(ListenBrainzStats stats, {LibraryItem? first}) async {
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
    if (!mounted) return;
    if (songs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('None of these songs are in your library'),
        ),
      );
      return;
    }
    final start = first == null ? 0 : songs.indexWhere((s) => s.id == first.id);
    final ordered = start <= 0
        ? songs
        : [...songs.sublist(start), ...songs.sublist(0, start)];
    final set = LibraryItem(
      id: 'stats:${stats.range.apiValue}',
      name: 'Top songs · ${stats.range.label}',
      kind: ItemKind.playlist,
      readOnly: true,
    );
    await ref.read(setPlaybackProvider.notifier).playSongs(set, ordered);
  }

  void _showMenu(LibraryItem item, {String? subtitle}) => unawaited(
    showContextMenuSheet(
      context,
      actions: contextMenuActions(
        context,
        ref,
        item,
        scope: ContextMenuScope.browse,
      ),
      header: ContextMenuHeader(
        title: item.name,
        subtitle: subtitle ?? item.artistLabel,
        image: ref.read(imageServiceProvider).itemImage(item),
      ),
    ),
  );

  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final range = ref.watch(statsRangeProvider);
    final account = ref.watch(listenBrainzAccountProvider);
    final stats = ref.watch(listenBrainzStatsProvider(range));
    final site = _siteUrl(account, range);
    final loaded = stats.valueOrNull;

    return ScrollablePageScaffold(
      backgroundColor: p.background,
      navigationBar: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              _barButton(
                RondoIcons.back,
                MaterialLocalizations.of(context).backButtonTooltip,
                () => context.pop(),
              ),
              const Spacer(),
              _barButton(
                RondoIcons.refresh,
                'Refresh stats',
                stats.isLoading || loaded == null && !stats.hasError
                    ? null
                    : _refresh,
              ),
              _barButton(
                RondoIcons.share,
                'Share',
                loaded == null || loaded.isEmpty
                    ? null
                    : () => _share(loaded, site),
              ),
            ],
          ),
        ),
      ),
      contentPadding: const EdgeInsets.only(bottom: 30),
      slivers: [
        SliverToBoxAdapter(child: _header(account, loaded)),
        SliverToBoxAdapter(
          child: SegmentedTabs<StatsRange>(
            values: StatsRange.values,
            selected: range,
            labelOf: (r) => r.label,
            spacing: 8,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            onSelected: (r) => ref.read(statsRangeProvider.notifier).state = r,
          ),
        ),
        ..._body(account, stats, site),
      ],
    );
  }

  Widget _barButton(RondoIcons icon, String tooltip, VoidCallback? onTap) {
    final p = AppPalette.from(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      icon: RondoIcon(
        icon,
        size: 22,
        color: onTap == null ? p.muted : p.text,
      ),
    );
  }

  Widget _header(ListenBrainzAccount account, ListenBrainzStats? stats) {
    final p = AppPalette.from(context);
    final updated = stats?.lastUpdated;
    final line = [
      'ListenBrainz',
      ?account.userName,
      if (updated != null) 'updated ${_ago(updated)}',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Stats',
              style: RondoText.screenTitle.copyWith(
                fontSize: 28,
                letterSpacing: -0.56,
                color: p.text,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: account.isConnected ? p.accent : p.muted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.caption.copyWith(
                    fontSize: 13,
                    color: p.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _ago(DateTime time) {
    final age = DateTime.now().difference(time.toLocal());
    if (age.inMinutes < 1) return 'just now';
    if (age.inHours < 1) return '${age.inMinutes} min ago';
    if (age.inDays < 1) return '${age.inHours} h ago';
    if (age.inDays == 1) return 'yesterday';
    return '${age.inDays} days ago';
  }

  List<Widget> _body(
    ListenBrainzAccount account,
    AsyncValue<ListenBrainzStats?> stats,
    Uri? site,
  ) {
    Widget fill(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);

    if (account.status == ListenBrainzStatus.loading) {
      return [fill(const SizedBox.shrink())];
    }
    if (account.userName == null) {
      return [
        fill(
          StateMessage(
            icon: RondoIcons.chart,
            title: 'Connect ListenBrainz to see your stats',
            message:
                'Rondo sends what you play to ListenBrainz, which counts '
                'your top artists, albums and songs.',
            actionLabel: 'Connect',
            onAction: _connect,
          ),
        ),
      ];
    }
    return stats.when(
      skipLoadingOnRefresh: false,
      loading: () => [
        fill(
          Align(
            alignment: Alignment.topCenter,
            child: SongRowsShimmer(
              device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
              count: 6,
              edgePadding: 20,
            ),
          ),
        ),
      ],
      error: (error, _) => [
        fill(
          StateMessage(
            icon: RondoIcons.cloudOff,
            isError: true,
            title: ref.watch(isOfflineProvider)
                ? "You're offline"
                : 'Could not load your stats',
            message: 'ListenBrainz could not be reached. Try again later.',
            actionLabel: 'Retry',
            onAction: _refresh,
          ),
        ),
      ],
      data: (data) {
        if (data == null || data.isEmpty) {
          return [
            fill(
              const StateMessage(
                icon: RondoIcons.clock,
                title: 'No stats for this period yet',
                message:
                    'ListenBrainz calculates stats about once a day. '
                    'Check back tomorrow, or pick a longer period.',
              ),
            ),
          ];
        }
        return [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 28,
                children: [
                  _summary(data),
                  if (activityChart(data.range, data.activity).bars.isNotEmpty)
                    _activity(data),
                  if (data.hourly case final hourly?
                      when hourly.any((row) => row.any((v) => v > 0)))
                    _heatmap(hourly),
                  if (data.artists.isNotEmpty) _topArtists(data),
                  if (data.albums.isNotEmpty) _topAlbums(data),
                  if (data.songs.isNotEmpty) _topSongs(data),
                  if (data.countries.isNotEmpty) _countries(data),
                  _footer(account, site),
                ],
              ),
            ),
          ),
        ];
      },
    );
  }

  // -------------------------------------------------------------------------
  // Sections.

  Widget _summary(ListenBrainzStats stats) {
    final chart = activityChart(stats.range, stats.activity);
    final change = chart.changePercent;
    final previous = _previousLabel(stats);
    final countries = stats.countryCount ?? 0;
    final cards = [
      _StatCard(
        label: 'Listens',
        value: _n(chart.total),
        note: change == null || previous == null
            ? null
            : '${change >= 0 ? '+' : '−'}${change.abs()}% vs $previous',
      ),
      _StatCard(
        label: 'Artists',
        value: stats.totalArtists == null ? '–' : _n(stats.totalArtists!),
        note: switch (countries) {
          0 => null,
          1 => 'from 1 country',
          _ => 'from $countries countries',
        },
      ),
      _StatCard(
        label: 'Albums',
        value: stats.totalAlbums == null ? '–' : _n(stats.totalAlbums!),
      ),
      _StatCard(
        label: 'Songs',
        value: stats.totalSongs == null ? '–' : _n(stats.totalSongs!),
      ),
    ];
    Widget row(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        spacing: 12,
        children: [row(cards[0], cards[1]), row(cards[2], cards[3])],
      ),
    );
  }

  /// "last week", "Nov", "2025": the period the listens are compared with.
  String? _previousLabel(ListenBrainzStats stats) {
    final slots = stats.activity;
    if (slots.isEmpty) return null;
    final first = slots.first.start;
    return switch (stats.range) {
      StatsRange.thisWeek => 'last week',
      StatsRange.thisMonth => _months[first.month - 1].substring(0, 3),
      StatsRange.thisYear => '${first.year}',
      StatsRange.allTime => null,
    };
  }

  Widget _activity(ListenBrainzStats stats) {
    final p = AppPalette.from(context);
    final chart = activityChart(stats.range, stats.activity);
    final busiest = chart.busiest;
    final unit = switch (stats.range) {
      StatsRange.thisWeek || StatsRange.thisMonth => 'day',
      StatsRange.thisYear => 'month',
      StatsRange.allTime => 'year',
    };
    final period = switch (stats.range) {
      StatsRange.thisWeek => 'this week',
      StatsRange.thisMonth => _months[chart.bars.first.start.month - 1],
      StatsRange.thisYear => '${chart.bars.first.start.year}',
      StatsRange.allTime => null,
    };
    final busiestLabel = busiest == null
        ? null
        : switch (stats.range) {
            StatsRange.thisWeek => _days[busiest.start.weekday - 1],
            StatsRange.thisMonth =>
              '${_months[busiest.start.month - 1].substring(0, 3)} ${busiest.start.day}',
            StatsRange.thisYear => _months[busiest.start.month - 1],
            StatsRange.allTime => '${busiest.start.year}',
          };
    final caption = [
      'Listens per $unit${period == null ? '' : ', $period'}',
      if (busiest != null)
        'busiest: $busiestLabel, ${_n(busiest.listens!)} listens',
    ].join(' · ');
    final max = math.max(chart.maxListens, 1);
    final dim = Color.lerp(p.background, p.accent, 0.42)!;

    return _Section(
      title: 'Listening activity',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Caption(caption),
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.divider)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: chart.bars.length > 40 ? 1 : 3,
                  children: [
                    for (final bar in chart.bars)
                      Expanded(
                        child: Container(
                          height: bar.listens == null || bar.listens == 0
                              ? 2
                              : math.max(3, bar.listens! / max * 115),
                          decoration: BoxDecoration(
                            color: bar.listens == null || bar.listens == 0
                                ? p.raised
                                : identical(bar, busiest)
                                ? p.accent
                                : dim,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(2),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final label in _axisLabels(stats.range, chart.bars))
                    _Tiny(label),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _axisLabels(StatsRange range, List<ChartBar> bars) {
    if (bars.isEmpty) return const [];
    switch (range) {
      case StatsRange.thisWeek:
        return [
          for (final b in bars) _days[b.start.weekday - 1].substring(0, 3),
        ];
      case StatsRange.thisMonth:
        return ['1', '8', '15', '22', '${bars.length}'];
      case StatsRange.thisYear:
        return [
          for (final b in bars) _months[b.start.month - 1].substring(0, 1),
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

  Widget _heatmap(List<List<int>> hourlyUtc) {
    final p = AppPalette.from(context);
    final grid = localHeatmap(hourlyUtc, DateTime.now().timeZoneOffset);
    final max = grid.expand((row) => row).fold(0, math.max);
    final shades = [
      p.surface,
      for (final t in const [0.18, 0.36, 0.62, 1.0])
        Color.lerp(p.surface, p.accent, t)!,
    ];
    var peakDay = 0;
    var peakSlot = 0;
    for (var d = 0; d < 7; d++) {
      for (var s = 0; s < grid[d].length; s++) {
        if (grid[d][s] > grid[peakDay][peakSlot]) {
          peakDay = d;
          peakSlot = s;
        }
      }
    }
    final days = [
      for (var d = 0; d < 7; d++) _days[d].substring(0, 3),
    ];
    final peakName = _days[peakDay];

    Widget cell(Color color) => Container(
      height: 22,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );

    return _Section(
      title: 'When you listen',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Caption(
              'By weekday and hour · peak: $peakName '
              '${peakSlot * 3}–${peakSlot * 3 + 3}',
            ),
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: Column(
                spacing: 4,
                children: [
                  for (var d = 0; d < 7; d++)
                    Row(
                      spacing: 4,
                      children: [
                        SizedBox(width: 36, child: _Tiny(days[d])),
                        for (final value in grid[d])
                          Expanded(child: cell(shades[heatLevel(value, max)])),
                      ],
                    ),
                  Row(
                    spacing: 4,
                    children: [
                      const SizedBox(width: 36),
                      for (var s = 0; s < 8; s++)
                        Expanded(child: _Tiny('${s * 3}', size: 10)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 6,
                children: [
                  const _Tiny('Less'),
                  for (final shade in shades)
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: shade,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  const _Tiny('More'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ranked by time listened, added up from the listens; by play count
  /// (ListenBrainz's own statistic) only if the listens cannot be loaded.
  Widget _topArtists(ListenBrainzStats stats) {
    final timed = ref.watch(artistListeningTimeProvider(stats.range));
    final time = timed.valueOrNull;
    if (time == null && timed.isLoading) {
      return const _Section(
        title: 'Top artists',
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              Expanded(child: _Caption('Adding up your listening time…')),
            ],
          ),
        ),
      );
    }
    final List<({StatsArtist artist, double amount, String label})> rows;
    if (time != null && time.artists.isNotEmpty) {
      rows = [
        for (final a in time.artists.take(statsListLength))
          (
            artist: StatsArtist(name: a.name, mbid: a.mbid, listens: a.listens),
            amount: a.time.inSeconds.toDouble(),
            label: formatListeningTime(a.time),
          ),
      ];
    } else {
      rows = [
        for (final a in stats.artists)
          (
            artist: a,
            amount: a.listens.toDouble(),
            label: '${_n(a.listens)} listens',
          ),
      ];
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    final shown = _allArtists ? rows : rows.take(_collapsed).toList();
    final top = math.max(rows.first.amount, 1);
    final estimated = time?.estimatedListens ?? 0;
    return _Section(
      title: 'Top artists',
      actionLabel: rows.length > _collapsed
          ? (_allArtists ? 'Show less' : 'See all')
          : null,
      onAction: () => setState(() => _allArtists = !_allArtists),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in shown.indexed)
            _ArtistRow(
              rank: i + 1,
              artist: row.artist,
              share: row.amount / top,
              listens: row.label,
              catalogOpen: _catalogOpen,
              onOpen: _openArtist,
              onMenu: (item) => _showMenu(item, subtitle: 'Artist'),
            ),
          if (time != null && estimated > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: _Caption(
                '${_n(estimated)} of ${_n(time.listens)} listens had no '
                'track length; each counts as a typical song.',
              ),
            ),
        ],
      ),
    );
  }

  Widget _topAlbums(ListenBrainzStats stats) => _Section(
    title: 'Top albums',
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          for (final (i, album) in stats.albums.indexed)
            _AlbumCard(
              rank: i + 1,
              album: album,
              subtitle: [
                if (album.artistName.isNotEmpty) album.artistName,
                '${_n(album.listens)} listens',
              ].join(' · '),
              catalogOpen: _catalogOpen,
              onOpen: _openAlbum,
              onMenu: _showMenu,
            ),
        ],
      ),
    ),
  );

  Widget _topSongs(ListenBrainzStats stats) {
    final p = AppPalette.from(context);
    final shown = _allSongs
        ? stats.songs
        : stats.songs.take(_collapsed).toList();
    return _Section(
      title: 'Top songs',
      actionLabel: ref.watch(isOfflineProvider) ? null : 'Play all',
      onAction: () => unawaited(_playSongs(stats)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, song) in shown.indexed)
            _SongRow(
              rank: i + 1,
              song: song,
              count: '${_n(song.listens)}×',
              onPlay: (item) => unawaited(_playSongs(stats, first: item)),
              onMenu: _showMenu,
            ),
          if (stats.songs.length > _collapsed)
            Align(
              child: TextButton(
                onPressed: () => setState(() => _allSongs = !_allSongs),
                style: TextButton.styleFrom(
                  foregroundColor: p.accent,
                  minimumSize: const Size(44, 44),
                  textStyle: RondoText.label.copyWith(
                    fontSize: 13,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.labelLarge?.fontFamily,
                  ),
                ),
                child: Text(
                  _allSongs ? 'Show less' : 'Show all ${stats.songs.length}',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _countries(ListenBrainzStats stats) {
    final p = AppPalette.from(context);
    final total = stats.countries.fold(0, (n, c) => n + c.artistCount);
    final top = stats.countries.fold(0, (n, c) => math.max(n, c.artistCount));
    return _Section(
      title: 'Where your artists are from',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          spacing: 12,
          children: [
            for (final country in stats.countries)
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            country.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RondoText.input.copyWith(color: p.text),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_n(country.artistCount)} '
                          '${country.artistCount == 1 ? 'artist' : 'artists'}'
                          ' · ${total == 0 ? 0 : (country.artistCount * 100 / total).round()}%',
                          style: RondoText.input.copyWith(color: p.muted),
                        ),
                      ],
                    ),
                    _Meter(
                      value: top == 0 ? 0 : country.artistCount / top,
                      height: 8,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _footer(ListenBrainzAccount account, Uri? site) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        decoration: BoxDecoration(
          border: Border.all(color: p.divider),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  account.isConnected
                      ? 'ListenBrainz updates these stats about once a day. '
                            'Scrobbling is on in Settings › Integrations.'
                      : 'ListenBrainz updates these stats about once a day. '
                            'Reconnect in Settings › Integrations to keep '
                            'scrobbling.',
                  style: RondoText.caption.copyWith(
                    fontSize: 13,
                    height: 1.45,
                    color: p.muted,
                  ),
                ),
              ),
            ),
            if (site != null)
              TextButton(
                onPressed: () => unawaited(
                  launchUrl(site, mode: LaunchMode.externalApplication),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: p.accent,
                  minimumSize: const Size(44, 44),
                  textStyle: RondoText.label.copyWith(
                    fontSize: 13,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.labelLarge?.fontFamily,
                  ),
                ),
                child: const Text('Open site'),
              ),
          ],
        ),
      ),
    );
  }
}

// The page's copy is English, so dates are too; this also avoids intl's
// date data, which the app does not load.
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

// ---------------------------------------------------------------------------
// Pieces.

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(title, actionLabel: actionLabel, onAction: onAction),
      child,
    ],
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: RondoText.caption.copyWith(
      fontSize: 13,
      color: AppPalette.from(context).muted,
    ),
  );
}

class _Tiny extends StatelessWidget {
  const _Tiny(this.text, {this.size = 11});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.clip,
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: AppPalette.from(context).muted,
    ),
  );
}

class _Meter extends StatelessWidget {
  const _Meter({required this.value, this.height = 4});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: p.raised),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0, 1),
              child: ColoredBox(color: p.accent),
            ),
          ],
        ),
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
    final p = AppPalette.from(context);
    const small = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: p.divider),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(label, style: small.copyWith(color: p.muted)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.52,
                  color: p.text,
                ),
              ),
            ),
            if (note case final note?)
              Text(note, style: small.copyWith(color: p.accent)),
          ],
        ),
      ),
    );
  }
}

class _Rank extends StatelessWidget {
  const _Rank(this.rank);

  final int rank;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 18,
    child: Text(
      '$rank',
      textAlign: TextAlign.right,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppPalette.from(context).muted,
      ),
    ),
  );
}

class _ArtistRow extends ConsumerWidget {
  const _ArtistRow({
    required this.rank,
    required this.artist,
    required this.share,
    required this.listens,
    required this.catalogOpen,
    required this.onOpen,
    required this.onMenu,
  });

  final int rank;
  final StatsArtist artist;
  final double share;
  final String listens;
  final bool catalogOpen;
  final void Function(StatsArtist artist, LibraryItem? owned) onOpen;
  final ValueChanged<LibraryItem> onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final owned = ref.watch(statsArtistMatchProvider(artist.name)).valueOrNull;
    final canOpen = owned != null || (catalogOpen && artist.mbid != null);
    return InkWell(
      onTap: canOpen ? () => onOpen(artist, owned) : null,
      onLongPress: owned == null ? null : () => onMenu(owned),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
          child: Row(
            spacing: 12,
            children: [
              _Rank(rank),
              ClipOval(
                child: CoverArt(
                  size: 44,
                  radius: 22,
                  placeholderIcon: Icons.person_outline_rounded,
                  image: owned == null
                      ? null
                      : ref.read(imageServiceProvider).itemImage(owned),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            artist.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RondoText.rowTitle.copyWith(
                              color: p.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          listens,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: p.muted,
                          ),
                        ),
                      ],
                    ),
                    _Meter(value: share),
                  ],
                ),
              ),
              // Same slot with or without the menu, so meters and counts
              // line up for items that are not in the library.
              SizedBox(
                width: 48,
                child: owned == null
                    ? null
                    : MoreButton(
                        itemName: artist.name,
                        onTap: () => onMenu(owned),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlbumCard extends ConsumerWidget {
  const _AlbumCard({
    required this.rank,
    required this.album,
    required this.subtitle,
    required this.catalogOpen,
    required this.onOpen,
    required this.onMenu,
  });

  final int rank;
  final StatsAlbum album;
  final String subtitle;
  final bool catalogOpen;
  final void Function(StatsAlbum album, LibraryItem? owned) onOpen;
  final ValueChanged<LibraryItem> onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final owned = ref
        .watch(
          statsAlbumMatchProvider((name: album.name, artist: album.artistName)),
        )
        .valueOrNull;
    final url = album.coverUrl;
    final image = owned != null
        ? ref.read(imageServiceProvider).itemImage(owned)
        : url == null
        ? null
        : ArtworkCache.imageProvider(url, maxPixels: 500);
    final canOpen =
        owned != null || (catalogOpen && album.releaseGroupMbid != null);
    return SizedBox(
      width: 140,
      child: InkWell(
        onTap: canOpen ? () => onOpen(album, owned) : null,
        onLongPress: owned == null ? null : () => onMenu(owned),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CoverArt(size: 140, image: image),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 24),
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$rank',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TitleLines(
              title: album.name,
              subtitle: subtitle,
              titleStyle: RondoText.chip.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _SongRow extends ConsumerWidget {
  const _SongRow({
    required this.rank,
    required this.song,
    required this.count,
    required this.onPlay,
    required this.onMenu,
  });

  final int rank;
  final StatsSong song;
  final String count;
  final ValueChanged<LibraryItem> onPlay;
  final ValueChanged<LibraryItem> onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final owned = ref
        .watch(
          statsSongMatchProvider((name: song.title, artist: song.artistName)),
        )
        .valueOrNull;
    final url = song.coverUrl;
    final image = owned != null
        ? ref.read(imageServiceProvider).itemImage(owned)
        : url == null
        ? null
        : ArtworkCache.imageProvider(url, maxPixels: 250);
    return InkWell(
      onTap: owned == null ? null : () => onPlay(owned),
      onLongPress: owned == null ? null : () => onMenu(owned),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
          child: Row(
            spacing: 12,
            children: [
              _Rank(rank),
              CoverArt(size: 44, image: image),
              Expanded(
                child: TitleLines(
                  title: song.title,
                  subtitle: song.artistName,
                  titleStyle: RondoText.rowTitle,
                ),
              ),
              Text(
                count,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              // Same slot with or without the menu, so meters and counts
              // line up for items that are not in the library.
              SizedBox(
                width: 48,
                child: owned == null
                    ? null
                    : MoreButton(
                        itemName: song.title,
                        onTap: () => onMenu(owned),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
