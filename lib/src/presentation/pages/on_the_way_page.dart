import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/lidarr_import_watcher.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/when_label.dart';
import 'package:jplayer/src/presentation/widgets/catalog_actions.dart';
import 'package:optional_features/lidarr.dart';

/// Albums Lidarr is getting and albums to get later (board `OnTheWay`).
class OnTheWayPage extends ConsumerStatefulWidget {
  const OnTheWayPage({super.key});

  @override
  ConsumerState<OnTheWayPage> createState() => _OnTheWayPageState();
}

class _OnTheWayPageState extends ConsumerState<OnTheWayPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Quicker than the watcher's own minute while someone is looking.
    void ask() {
      if (ref.read(onTheWayProvider).requests.isEmpty) return;
      unawaited(ref.read(lidarrImportWatcherProvider).poll());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ask();
    });
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => ask());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final list = ref.watch(onTheWayProvider);
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackHeader(
              actions: [
                RondoIconButton(
                  icon: RondoIcons.sliders,
                  label: s.lidarrSettings,
                  color: p.text,
                  onPressed: () => unawaited(
                    context.pushNamed(
                      Routes.settingsSection.name,
                      pathParameters: {
                        'section': SettingsSection.connections.name,
                      },
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: PageTitle(
                      s.onTheWay,
                      subtitle: list.isEmpty ? null : s.onTheWayNote,
                    ),
                  ),
                  if (list.isEmpty)
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 280,
                        child: StateMessage(
                          horizontalPadding: 20,
                          icon: RondoIcons.clock,
                          title: s.nothingOnTheWay,
                          message: s.nothingOnTheWayNote,
                        ),
                      ),
                    ),
                  for (final artist in list.artists)
                    SliverToBoxAdapter(child: _ListingRow(name: artist.name)),
                  SliverList.builder(
                    itemCount: list.requests.length,
                    itemBuilder: (_, index) =>
                        RequestRow(album: list.requests[index]),
                  ),
                  if (list.remembered.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: SectionHeader(s.rememberedForLater),
                    ),
                    SliverList.builder(
                      itemCount: list.remembered.length,
                      itemBuilder: (_, index) =>
                          _RememberedRow(album: list.remembered[index]),
                    ),
                  ],
                  const SliverBarInset(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

ImageProvider? wantedCover(WantedAlbum album) => switch (album.catalog?.coverUrl) {
  final url? => ArtworkCache.imageProvider(url, maxPixels: 250),
  null => null,
};

void openWanted(BuildContext context, WantedAlbum album) {
  final catalog = album.catalog;
  if (catalog == null) return;
  unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.catalogAlbum),
      extra: {'album': catalog},
    ),
  );
}

/// Before Lidarr has listed what an artist released.
class _ListingRow extends StatelessWidget {
  const _ListingRow({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: Row(
      children: [
        const WaitingRing(size: 34),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            S.of(context).wayListing(name),
            style: RondoText.menuRow.copyWith(
              color: AppPalette.from(context).text,
            ),
          ),
        ),
      ],
    ),
  );
}

/// One album asked for: what is happening to it, over the four steps it goes
/// through.
/// How far [album] is, in words.
String wayState(S s, WantedAlbum album, LidarrQueueItem? queued) {
    if (album.stage != WayStage.arrived && (queued?.hasProblem ?? false)) {
      return s.wayProblem;
    }
    return switch (album.stage) {
      WayStage.asked => _isNew(album) ? s.wayAskedNow : s.wayNothingYet,
      WayStage.found => s.wayWaiting,
      WayStage.downloading => [
        s.wayPercent('${((queued?.progress ?? 0) * 100).round()}'),
        if (queued?.timeLeft case final left?)
          left.inMinutes >= 90
              ? s.wayHoursLeft((left.inMinutes / 60).round())
              : s.wayMinutesLeft(left.inMinutes < 1 ? 1 : left.inMinutes),
      ].join(', '),
      WayStage.arrived => s.wayArrived(
        whenLabel(s, album.arrivedAt ?? DateTime.now()),
      ),
    };
  }

/// Lidarr's first search takes a minute or two.
bool _isNew(WantedAlbum album) =>
    DateTime.now().difference(album.since) < const Duration(minutes: 3);

/// An album on its way, with its steps.
class RequestRow extends ConsumerStatefulWidget {
  const RequestRow({required this.album, super.key});

  final WantedAlbum album;

  @override
  ConsumerState<RequestRow> createState() => _RequestRowState();
}

class _RequestRowState extends ConsumerState<RequestRow> {
  var _busy = false;

  WantedAlbum get _album => widget.album;

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on LidarrException catch (error) {
      if (mounted) _say(error.message);
    } on Object {
      if (mounted) _say(S.of(context).checkConnection);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _tryAgain() => _run(
    () => ref.read(lidarrAdderProvider).searchAlbum(_album.lidarrId!),
  );

  Future<void> _play() => _run(() async {
    final playback = ref.read(setPlaybackProvider.notifier);
    final item = await findArrivedAlbum(ref, _album);
    if (item != null) {
      await playback.playAlbum(item);
    } else if (mounted) {
      _say(S.of(context).notOnServerYet(_album.title));
    }
  });

  void _options() {
    final s = S.of(context);
    unawaited(
      showActionSheet(
        context,
        header: SheetItemHeader(
          title: _album.title,
          subtitle: _album.artist,
          leading: CoverArt(size: 46, radius: 8, image: wantedCover(_album)),
        ),
        actions: [
          SheetAction(
            icon: RondoIcons.close,
            label: s.takeOffList,
            onTap: () =>
                ref.read(onTheWayProvider.notifier).gone(_album.lidarrId!),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final queued = ref.watch(
      onTheWayProgressProvider.select((all) => all[_album.lidarrId]),
    );
    final state = wayState(s, _album, queued);
    final waiting = _album.stage == WayStage.asked && !_isNew(_album);
    final trailing = switch (_album.stage) {
      WayStage.asked when waiting => SecondaryButton(
        label: s.tryAgain,
        height: 38,
        busy: _busy,
        onPressed: () => unawaited(_tryAgain()),
      ),
      WayStage.downloading => ProgressRing(
        value: queued?.progress ?? 0,
        size: 44,
        semanticLabel: s.onTheWayPercent(
          '${((queued?.progress ?? 0) * 100).round()}',
        ),
      ),
      WayStage.arrived when _busy => const SizedBox.square(
        dimension: 48,
        child: Center(child: WaitingRing(size: 24)),
      ),
      WayStage.arrived => RondoIconButton(
        icon: RondoIcons.play,
        label: s.playNamed(_album.title),
        color: p.text,
        onPressed: () => unawaited(_play()),
      ),
      _ => null,
    };
    return InkWell(
      onTap: _album.catalog == null ? null : () => openWanted(context, _album),
      onLongPress: _options,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 18),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.divider)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                CoverArt(size: 60, radius: 10, image: wantedCover(_album)),
                const SizedBox(width: 14),
                Expanded(
                  child: TitleLines(
                    title: _album.title,
                    subtitle: waiting
                        ? state
                        : [?_album.artist, state].join(', '),
                    titleStyle: RondoText.rowTitle,
                    titleLines: 2,
                    subtitleLines: 2,
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 12), trailing],
              ],
            ),
            const SizedBox(height: 14),
            _Steps(stage: _album.stage),
          ],
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.stage});

  final WayStage stage;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final labels = [
      s.stageAsked,
      s.stageFound,
      s.stageDownloading,
      s.stageArrived,
    ];
    return Semantics(
      label: labels[stage.index],
      excludeSemantics: true,
      child: Row(
        spacing: 5,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, label) in labels.indexed)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: index < stage.index
                          ? p.text
                          : index == stage.index
                          ? p.accent
                          : p.track,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textScaler: MediaQuery.textScalerOf(
                      context,
                    ).clamp(maxScaleFactor: 1.4),
                    style: RondoText.caption.copyWith(
                      fontSize: 12,
                      color: index == stage.index ? p.text : p.muted,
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

class _RememberedRow extends ConsumerWidget {
  const _RememberedRow({required this.album});

  final WantedAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = album.catalog!;
    return CatalogContextMenuRegion(
      target: LidarrAlbumTarget(catalog),
      child: ListRow(
        title: album.title,
        subtitle: [
          ?album.artist,
          if (album.year case final year?) '$year',
        ].join(', '),
        minHeight: 76,
        leading: CoverArt(size: 56, radius: 10, image: wantedCover(album)),
        trailing: ref.watch(lidarrAddVisibleProvider)
            ? GetAlbumTrailing(album: catalog)
            : null,
        onTap: () => openWanted(context, album),
      ),
    );
  }
}
