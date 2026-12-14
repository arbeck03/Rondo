import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/offline_banner.dart';
import 'package:jplayer/src/presentation/desktop/pages/update_banner.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/refresh_home_sections.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

const _gap = 24.0;
const _card = 168.0;

/// The rows of Home and the settings that hide them.
enum _Row {
  recentlyAdded(AppSetting.recentlyAddedHidden),
  recentReleases(AppSetting.recentReleasesHidden),
  mixes(AppSetting.generatedPlaylistsDisabled),
  recentlyPlayed(AppSetting.recentlyPlayedHidden),
  frequentlyPlayed(AppSetting.frequentlyPlayedHidden),
  favourites(AppSetting.favouritesHidden),
  playlists(AppSetting.homePlaylistsHidden);

  const _Row(this.hiddenBy);

  final AppSetting hiddenBy;

  String label(S s) => switch (this) {
    recentlyAdded => s.recentlyAdded,
    recentReleases => s.recentReleases,
    mixes => s.madeForYou,
    recentlyPlayed => s.recentlyPlayed,
    frequentlyPlayed => s.frequentlyPlayed,
    favourites => s.favourites,
    playlists => s.playlists,
  };
}

class DeskHomePage extends ConsumerStatefulWidget {
  const DeskHomePage({super.key});

  @override
  ConsumerState<DeskHomePage> createState() => _DeskHomePageState();
}

class _DeskHomePageState extends ConsumerState<DeskHomePage> {
  Timer? _updates;

  @override
  void initState() {
    super.initState();
    ref.listenManual(contentUpdateIntervalProvider, (_, interval) {
      _updates?.cancel();
      final every = interval.duration;
      if (every == null) return;
      _updates = Timer.periodic(every, (_) {
        if (!ref.read(isOfflineProvider)) ref.refreshHomeSections();
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _updates?.cancel();
    super.dispose();
  }

  bool _shown(_Row row) => !ref.watch(settingProvider(row.hiddenBy));

  void _open(LibraryItem item) => openItem(context, item);

  Future<void> _play(LibraryItem item) async {
    final playback = ref.read(setPlaybackProvider.notifier);
    if (isInstantMixId(item.id)) {
      final mix = ref.read(instantMixesProvider.notifier).byId(item.id);
      if (mix != null) await playback.playInstantMix(mix);
      return;
    }
    await switch (item.kind) {
      ItemKind.playlist when isLikedSongsId(item.id) =>
        playback.playFavouriteSongs(item),
      ItemKind.playlist => playback.playPlaylist(item),
      ItemKind.artist => playback.playArtist(item),
      _ => playback.playAlbum(item),
    };
  }

  void _itemMenu(LibraryItem item, Offset position) {
    final s = S.of(context);
    unawaited(
      showDeskMenu(
        context,
        position: position,
        entries: [
          DeskMenuItem(
            label: s.play,
            icon: DeskIcons.play,
            onSelected: () => unawaited(_play(item)),
          ),
          DeskMenuItem(
            label: s.openItem,
            icon: DeskIcons.forward,
            onSelected: () => _open(item),
          ),
        ],
      ),
    );
  }

  void _editRows(BuildContext anchor) {
    final s = S.of(context);
    final settings = ref.read(appSettingsProvider.notifier);
    unawaited(
      showDeskMenu(
        anchor,
        position: menuAnchorBelowEnd(anchor, width: 240),
        width: 240,
        entries: [
          DeskMenuHeader(s.showOnHome),
          for (final row in _Row.values)
            DeskMenuItem(
              label: row.label(s),
              checked: !ref.read(settingProvider(row.hiddenBy)),
              onSelected: () => settings.setEnabled(
                row.hiddenBy,
                value: !ref.read(settingProvider(row.hiddenBy)),
              ),
            ),
        ],
      ),
    );
  }

  void _refresh() {
    ref.refreshHomeSections();
    showDeskToast(context, S.of(context).homeRefreshed);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final manualOffline = ref.watch(manualOfflineProvider);
    final hasDownloadedPlaylists =
        ref.watch(downloadedPlaylistsProvider).valueOrNull?.isNotEmpty ?? false;
    // With offline mode on, Home shows only what is on this computer.
    final offline = ref.watch(isOfflineProvider) || manualOffline;
    final library = ref.watch(currentLibraryProvider).valueOrNull;
    final serverId = ref.watch(currentServerIdProvider);
    final account = ref
        .watch(accountsProvider)
        .where((a) => a.serverId == serverId)
        .firstOrNull;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - 2 * DeskMetrics.contentSide;
        final columns = math.max(3, ((width + _gap) / (_card + _gap)).floor());
        final card = (width - _gap * (columns - 1)) / columns;

        Widget section(Widget child, {double top = 28}) => SliverPadding(
          padding: EdgeInsets.only(top: top),
          sliver: SliverToBoxAdapter(child: child),
        );

        Widget cards(
          _Row row,
          AsyncValue<List<LibraryItem>> items, {
          VoidCallback? onSeeAll,
          bool dates = false,
        }) => section(
          _CardRow(
            title: row.label(s),
            items: items,
            columns: columns,
            width: card,
            dates: dates,
            onSeeAll: onSeeAll,
            onOpen: _open,
            onMenu: _itemMenu,
            onRetry: () => ref.refreshHomeSections(),
          ),
        );

        // On Repeat has its tile at the top, so it isn't repeated here.
        final server = ref.watch(homePlaylistsProvider);
        final playlists =
            (server.isLoading && server.hasValue
                    ? AsyncValue.data(server.requireValue)
                    : server)
                .whenData(
                  (list) => [
                    ?ref.watch(likedSongsPlaylistProvider),
                    ...ref.watch(smartPlaylistItemsProvider),
                    ...list,
                  ],
                );

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                DeskMetrics.contentTop,
                DeskMetrics.contentSide,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  if (manualOffline) ...[
                    const DeskOfflineBanner(),
                    const SizedBox(height: 24),
                  ],
                  if (!offline) const DeskUpdateBanner(),
                  DeskPageHeader(
                    title: s.tabHome,
                    subtitle: offline
                        ? s.showingDownloads
                        : [?library?.name, ?account?.displayName].join(' · '),
                    actions: [
                      if (!offline) ...[
                        Builder(
                          builder: (anchor) => PillButton(
                            label: s.editRows,
                            icon: DeskIcons.settings,
                            onPressed: () => _editRows(anchor),
                          ),
                        ),
                        DeskIconButton(
                          icon: DeskIcons.refresh,
                          label: s.refreshHome,
                          iconSize: 18,
                          background: AppPalette.from(context).raised,
                          onPressed: _refresh,
                        ),
                      ],
                    ],
                  ),
                  if (offline && !manualOffline) ...[
                    const SizedBox(height: 20),
                    DeskNotice(
                      icon: DeskIcons.offline,
                      message: s.homeOffline,
                      actionLabel: s.tabDownloads,
                      onAction: () => context.go(DeskSection.downloads.path),
                    ),
                  ],
                ],
              ),
            ),
            if (offline)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  DeskMetrics.contentSide,
                  0,
                  DeskMetrics.contentSide,
                  DeskMetrics.contentBottom,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    section(
                      _CardRow(
                        title: s.downloadedPlaylists,
                        items: ref
                            .watch(downloadedPlaylistsProvider)
                            .whenData((list) => [for (final p in list) p.item]),
                        columns: columns,
                        width: card,
                        onOpen: _open,
                        onMenu: _itemMenu,
                        onRetry: () =>
                            ref.invalidate(downloadedPlaylistsProvider),
                      ),
                      // An empty row leaves no gap.
                      top: hasDownloadedPlaylists ? 28 : 0,
                    ),
                    section(
                      _CardRow(
                        title: s.downloadedAlbums,
                        items: ref
                            .watch(downloadedAlbumsProvider)
                            .whenData((list) => [for (final a in list) a.item]),
                        columns: columns,
                        width: card,
                        onOpen: _open,
                        onMenu: _itemMenu,
                        onRetry: () => ref.invalidate(downloadedAlbumsProvider),
                      ),
                    ),
                  ],
                ),
              ),
            if (!offline)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  DeskMetrics.contentSide,
                  0,
                  DeskMetrics.contentSide,
                  DeskMetrics.contentBottom,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 20),
                      sliver: SliverToBoxAdapter(
                        child: _TopRow(
                          tile: card,
                          columns: columns,
                          showMixes: _shown(_Row.mixes),
                          onOpen: _open,
                        ),
                      ),
                    ),
                    if (_shown(_Row.recentlyAdded))
                      cards(
                        _Row.recentlyAdded,
                        ref.watch(recentlyAddedAlbumsProvider),
                        onSeeAll: () => context.go(DeskBrowse.albums.path),
                      ),
                    if (_shown(_Row.recentReleases))
                      cards(
                        _Row.recentReleases,
                        ref.watch(recentReleasesProvider),
                        dates: true,
                      ),
                    if (_shown(_Row.recentlyPlayed) ||
                        _shown(_Row.frequentlyPlayed))
                      section(
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: _gap,
                          children: [
                            if (_shown(_Row.recentlyPlayed))
                              Expanded(
                                child: _ListColumn(
                                  title: _Row.recentlyPlayed.label(s),
                                  items: ref.watch(recentlyPlayedItemsProvider),
                                  onOpen: _open,
                                  onMenu: _itemMenu,
                                  onRetry: () => ref.invalidate(
                                    recentlyPlayedAlbumsProvider,
                                  ),
                                ),
                              ),
                            if (_shown(_Row.frequentlyPlayed))
                              Expanded(
                                child: _ListColumn(
                                  title: _Row.frequentlyPlayed.label(s),
                                  items: ref.watch(
                                    frequentlyPlayedAlbumsProvider,
                                  ),
                                  onOpen: _open,
                                  onMenu: _itemMenu,
                                  onRetry: () => ref.invalidate(
                                    frequentlyPlayedAlbumsProvider,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (_shown(_Row.favourites))
                      cards(
                        _Row.favourites,
                        ref.watch(homeFavouritesProvider),
                        onSeeAll: () => context.go(DeskSection.favourites.path),
                      ),
                    if (_shown(_Row.playlists))
                      cards(
                        _Row.playlists,
                        playlists,
                        onSeeAll: () => context.go(DeskBrowse.playlists.path),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Jump back in, then the day's mixes and On Repeat as coloured tiles.
class _TopRow extends ConsumerWidget {
  const _TopRow({
    required this.tile,
    required this.columns,
    required this.showMixes,
    required this.onOpen,
  });

  final double tile;
  final int columns;
  final bool showMixes;
  final ValueChanged<LibraryItem> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final resume = ref.watch(jumpBackInProvider).firstOrNull;
    final mixes = showMixes
        ? ref.watch(todaysPlaylistsProvider).valueOrNull ?? const []
        : const <GeneratedPlaylist>[];
    final onRepeat = ref.watch(onRepeatCardProvider).valueOrNull;

    final tiles = <Widget>[
      for (final mix in mixes)
        _Tile(
          index: mixes.indexOf(mix),
          icon: DeskIcons.mix,
          title: mix.item.name,
          subtitle: _mixArtists(s, mix),
          onPressed: () => onOpen(mix.item),
        ),
      if (onRepeat != null)
        _Tile(
          index: 2,
          icon: DeskIcons.repeat,
          title: onRepeat.name,
          subtitle: s.last30Days,
          onPressed: () => onOpen(onRepeat),
        ),
    ];
    // Jump back in takes the room of three cards and their gaps.
    final room = resume == null ? columns : columns - 3;
    final shown = tiles.take(math.max(0, room)).toList();
    if (resume == null && shown.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 180,
      child: Row(
        spacing: _gap,
        children: [
          if (resume != null) Expanded(child: _JumpBackIn(point: resume)),
          for (final tile in shown) SizedBox(width: this.tile, child: tile),
          if (resume == null) const Spacer(),
        ],
      ),
    );
  }

  static String _mixArtists(S s, GeneratedPlaylist mix) {
    final names = <String>{
      for (final song in mix.coverSongs)
        if (ItemText.artist(song).isNotEmpty) ItemText.artist(song),
    };
    if (names.isEmpty) return '';
    return names.length == 1 ? names.first : s.artistAndMore(names.first);
  }
}

class _JumpBackIn extends ConsumerWidget {
  const _JumpBackIn({required this.point});

  final ResumePoint point;

  static String _time(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final images = ref.watch(imageServiceProvider);
    final item = point.item;
    final progress = point.songCount == 0
        ? 0.0
        : (point.songIndex / point.songCount).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.card),
        border: Border.all(color: palette.divider),
      ),
      child: Row(
        spacing: 18,
        children: [
          DeskPressable(
            onPressed: () => openItem(context, item),
            label: item.name,
            radius: DeskRadius.cover,
            builder: (context, hovered) => DeskCover(
              size: 140,
              image: images.itemImageOrNull(
                item,
                size: (140 * MediaQuery.devicePixelRatioOf(context)).round(),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.jumpBackIn.toUpperCase(),
                  style: DeskText.overline.copyWith(
                    fontSize: 12,
                    color: palette.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  point.songName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.sectionTitle.copyWith(
                    fontSize: 22,
                    color: palette.text,
                  ),
                ),
                Text(
                  [
                    item.name,
                    if (ItemText.artist(item).isNotEmpty) ItemText.artist(item),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.menu.copyWith(color: palette.muted),
                ),
                const Spacer(),
                Row(
                  spacing: 12,
                  children: [
                    PillButton(
                      label: s.resumeAt(_time(point.position)),
                      style: PillStyle.primary,
                      height: 38,
                      onPressed: () => unawaited(
                        ref.read(setPlaybackProvider.notifier).resume(point),
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        label: s.songOfSongs(
                          point.songIndex + 1,
                          point.songCount,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4,
                            color: palette.accent,
                            backgroundColor: palette.raised,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A coloured tile for a mix. The colours are the accents of the palettes, so
/// each tile has its own readable ink.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.index,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final int index;
  final DeskIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  static const List<AppPalette> _palettes = [
    AppPalette.paperCobalt,
    AppPalette.graphiteAmber,
    AppPalette.inkLilac,
    AppPalette.deepSeaCoral,
    AppPalette.oliveChartreuse,
  ];

  @override
  Widget build(BuildContext context) {
    final tone = _palettes[index % _palettes.length];
    return DeskPressable(
      onPressed: onPressed,
      radius: DeskRadius.card,
      builder: (context, hovered) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: hovered
              ? Color.alphaBlend(
                  tone.onAccent.withValues(alpha: 0.08),
                  tone.accent,
                )
              : tone.accent,
          borderRadius: BorderRadius.circular(DeskRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            DeskIcon(icon, size: 28, color: tone.onAccent),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.emptyTitle.copyWith(color: tone.onAccent),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: tone.onAccent.withValues(alpha: 0.8),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardRow extends ConsumerWidget {
  const _CardRow({
    required this.title,
    required this.items,
    required this.columns,
    required this.width,
    required this.onOpen,
    required this.onMenu,
    required this.onRetry,
    this.onSeeAll,
    this.dates = false,
  });

  final String title;
  final AsyncValue<List<LibraryItem>> items;
  final int columns;
  final double width;
  final bool dates;
  final VoidCallback? onSeeAll;
  final ValueChanged<LibraryItem> onOpen;
  final void Function(LibraryItem item, Offset position) onMenu;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final pixels = (width * MediaQuery.devicePixelRatioOf(context)).round();
    final list = items.valueOrNull;
    if (list != null && list.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSectionHeader(
          title: title,
          actionLabel: onSeeAll == null ? null : s.seeAll,
          onAction: onSeeAll,
        ),
        const SizedBox(height: 12),
        if (list != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: [
              for (final item in list.take(columns))
                SizedBox(
                  width: width,
                  child: DeskMediaCard(
                    title: item.name,
                    subtitle: ItemText.cardSubtitle(s, item),
                    detail: dates ? ItemText.releaseDate(item) : null,
                    image: images.itemImageOrNull(item, size: pixels),
                    circle: item.kind == ItemKind.artist,
                    onPressed: () => onOpen(item),
                    onSecondaryTap: (position) => onMenu(item, position),
                  ),
                ),
            ],
          )
        else if (items.hasError)
          DeskSectionError(onRetry: onRetry)
        else
          Row(
            spacing: _gap,
            children: [
              for (var i = 0; i < columns; i++)
                Container(
                  width: width,
                  height: width,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(DeskRadius.cover),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _ListColumn extends ConsumerWidget {
  const _ListColumn({
    required this.title,
    required this.items,
    required this.onOpen,
    required this.onMenu,
    required this.onRetry,
  });

  final String title;
  final AsyncValue<List<LibraryItem>> items;
  final ValueChanged<LibraryItem> onOpen;
  final void Function(LibraryItem item, Offset position) onMenu;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final pixels = (44 * MediaQuery.devicePixelRatioOf(context)).round();
    // An empty row is left out, as on the phone.
    if (items.valueOrNull?.isEmpty ?? false) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSectionHeader(title: title),
        const SizedBox(height: 12),
        ...items.when(
          loading: () => const [SizedBox(height: 300)],
          error: (_, _) => [DeskSectionError(onRetry: onRetry)],
          data: (list) => [
            for (final item in list.take(5))
              Stack(
                children: [
                  DeskPressable(
                    onPressed: () => onOpen(item),
                    onSecondaryTap: (position) => onMenu(item, position),
                    radius: DeskRadius.cover,
                    builder: (context, hovered) => Container(
                      height: 60,
                      padding: const EdgeInsets.only(left: 10, right: 52),
                      decoration: BoxDecoration(
                        color: hovered ? hoverFill(palette) : null,
                        borderRadius: BorderRadius.circular(DeskRadius.cover),
                      ),
                      child: Row(
                        spacing: 12,
                        children: [
                          DeskCover(
                            size: 44,
                            radius: DeskRadius.smallCover,
                            circle: item.kind == ItemKind.artist,
                            image: images.itemImageOrNull(item, size: pixels),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DeskText.body.copyWith(
                                    color: palette.text,
                                  ),
                                ),
                                Text(
                                  ItemText.rowSubtitle(s, item),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DeskText.caption.copyWith(
                                    color: palette.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 14,
                    child: Builder(
                      builder: (anchor) => DeskIconButton(
                        icon: DeskIcons.more,
                        label: s.optionsFor(item.name),
                        size: 32,
                        iconSize: 18,
                        color: palette.muted,
                        onPressed: () => onMenu(item, menuAnchorBelow(anchor)),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
