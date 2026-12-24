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
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/continue_card.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/home_top.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/offline_banner.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/update_banner.dart';
import 'package:jplayer/src/presentation/desktop/system/home_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/refresh_home_sections.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

const _gap = 20.0;
const _card = 160.0;

/// Above each row of Home.
const _sectionTop = 26.0;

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

  void _open(LibraryItem item) => openItem(context, item);

  void _play(LibraryItem item) => unawaited(playItem(context, ref, item));

  void _itemMenu(LibraryItem item, Offset position) =>
      unawaited(showItemMenu(context, ref, item, position: position));

  void _refresh() {
    ref.refreshHomeSections();
    showDeskToast(context, S.of(context).homeRefreshed);
  }

  /// One row of Home, or null when it is off or has nothing to show.
  Widget? _row(HomeRow row, {required int columns, required double card}) {
    if (ref.watch(settingProvider(row.hiddenBy))) return null;
    final s = S.of(context);
    Widget cards(
      AsyncValue<List<LibraryItem>> items, {
      VoidCallback? onSeeAll,
      Map<String, List<LibraryItem>> songs = const {},
    }) => _CardRow(
      title: row.label(s),
      items: items,
      mixSongs: songs,
      columns: columns,
      width: card,
      onSeeAll: onSeeAll,
      onOpen: _open,
      onPlay: _play,
      onMenu: _itemMenu,
      onRetry: () => ref.refreshHomeSections(),
    );

    switch (row) {
      case HomeRow.recentlyAdded:
        return cards(
          ref.watch(recentlyAddedAlbumsProvider),
          onSeeAll: () => context.go(DeskBrowse.albums.path),
        );
      case HomeRow.madeForYou:
        final mixes =
            ref.watch(todaysPlaylistsProvider).valueOrNull ?? const [];
        return cards(
          AsyncData([for (final mix in mixes) mix.item]),
          songs: {for (final mix in mixes) mix.item.id: mix.coverSongs},
        );
      case HomeRow.recentReleases:
        return _ReleaseRow(
          title: row.label(s),
          items: ref.watch(recentReleasesProvider),
          onOpen: _open,
          onMenu: _itemMenu,
          onRetry: () => ref.invalidate(recentReleasesProvider),
        );
      case HomeRow.recentlyPlayed:
        return cards(ref.watch(recentlyPlayedItemsProvider));
      case HomeRow.frequentlyPlayed:
        return cards(ref.watch(frequentlyPlayedAlbumsProvider));
      case HomeRow.favourites:
        return cards(
          ref.watch(homeFavouritesProvider),
          onSeeAll: () => context.go(DeskSection.favourites.path),
        );
      case HomeRow.playlists:
        final server = ref.watch(homePlaylistsProvider);
        final list = server.isLoading && server.hasValue
            ? AsyncValue.data(server.requireValue)
            : server;
        return cards(
          list.whenData(
            (list) => [
              ?ref.watch(likedSongsPlaylistProvider),
              ?ref.watch(onRepeatCardProvider).valueOrNull,
              ...ref.watch(smartPlaylistItemsProvider),
              ...list,
            ],
          ),
          onSeeAll: () => context.go(DeskBrowse.playlists.path),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final manualOffline = ref.watch(manualOfflineProvider);
    // With offline mode on, Home shows only what is on this computer.
    final offline = ref.watch(isOfflineProvider) || manualOffline;
    final layout = ref.watch(homeLayoutProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth -
            2 * DeskMetrics.contentSide -
            DeskMetrics.contentEndExtra;
        final columns = math.max(2, ((width + _gap) / (_card + _gap)).floor());
        final card = (width - _gap * (columns - 1)) / columns;

        Widget saved(String title, AsyncValue<List<LibraryItem>> items) =>
            _CardRow(
              title: title,
              items: items,
              columns: columns,
              width: card,
              onOpen: _open,
              onPlay: _play,
              onMenu: _itemMenu,
              onRetry: () => ref
                ..invalidate(downloadedPlaylistsProvider)
                ..invalidate(downloadedAlbumsProvider),
            );

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            DeskMetrics.contentSide,
            DeskMetrics.contentTop,
            DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
            DeskMetrics.contentBottom,
          ),
          children: [
            if (manualOffline) ...[
              const DeskOfflineBanner(),
              const SizedBox(height: 24),
            ],
            if (offline) ...[
              DeskPageHeader(title: s.tabHome, subtitle: s.showingDownloads),
              if (!manualOffline) ...[
                const SizedBox(height: 20),
                DeskNotice(
                  icon: DeskIcons.offline,
                  message: s.homeOffline,
                  actionLabel: s.onThisComputer,
                  onAction: () => context.go(DeskSection.downloads.path),
                ),
              ],
              saved(
                s.downloadedPlaylists,
                ref
                    .watch(downloadedPlaylistsProvider)
                    .whenData((list) => [for (final p in list) p.item]),
              ),
              saved(
                s.downloadedAlbums,
                ref
                    .watch(downloadedAlbumsProvider)
                    .whenData((list) => [for (final a in list) a.item]),
              ),
            ] else ...[
              const DeskUpdateBanner(),
              const DeskContinueCard(),
              HomeTop(drift: layout.drift, leftOff: layout.leftOff),
              for (final row in layout.rows)
                ?_row(row, columns: columns, card: card),
              const SizedBox(height: 34),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  PillButton(
                    label: s.arrangeHome,
                    icon: DeskIcons.edit,
                    height: 40,
                    onPressed: () => context.go(DeskSettingsSection.home.path),
                  ),
                  DeskIconButton(
                    icon: DeskIcons.refresh,
                    label: s.refreshHome,
                    size: 40,
                    iconSize: 18,
                    background: AppPalette.from(context).raised,
                    onPressed: _refresh,
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A row of covers that fills the width; an empty one is left out.
class _CardRow extends ConsumerWidget {
  const _CardRow({
    required this.title,
    required this.items,
    required this.columns,
    required this.width,
    required this.onOpen,
    required this.onPlay,
    required this.onMenu,
    required this.onRetry,
    this.mixSongs = const {},
    this.onSeeAll,
  });

  final String title;
  final AsyncValue<List<LibraryItem>> items;

  /// The songs a mix takes its four covers from, by the mix's ID.
  final Map<String, List<LibraryItem>> mixSongs;
  final int columns;
  final double width;
  final VoidCallback? onSeeAll;
  final ValueChanged<LibraryItem> onOpen;
  final ValueChanged<LibraryItem> onPlay;
  final void Function(LibraryItem item, Offset position) onMenu;
  final VoidCallback onRetry;

  /// Up to two artists of a mix: "Vesper Unit and more".
  static String _mixArtists(S s, List<LibraryItem> songs) {
    final names = {
      for (final song in songs)
        if (ItemText.artist(song).isNotEmpty) ItemText.artist(song),
    };
    if (names.isEmpty) return '';
    return names.length == 1 ? names.first : s.artistAndMore(names.first);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final pixels = (width * MediaQuery.devicePixelRatioOf(context)).round();
    final list = items.valueOrNull;
    if (list != null && list.isEmpty) return const SizedBox.shrink();

    Widget? cover(LibraryItem item) {
      final own = images.itemImageOrNull(item, size: pixels);
      final songs = mixSongs[item.id];
      if (own != null || songs == null) return drawnCover(ref, item);
      final covers = <String, ImageProvider>{};
      for (final song in songs) {
        final image = images.itemImageOrNull(song, size: pixels ~/ 2);
        if (image != null) covers[song.albumId ?? song.id] ??= image;
      }
      return DeskMosaic(images: covers.values.take(4).toList());
    }

    return Padding(
      padding: const EdgeInsets.only(top: _sectionTop),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskSectionHeader(
            title: title,
            actionLabel: onSeeAll == null ? null : s.seeAll,
            onAction: onSeeAll,
          ),
          const SizedBox(height: 6),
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
                      subtitle: switch (mixSongs[item.id]) {
                        final songs? => _mixArtists(s, songs),
                        _ when isOnRepeatId(item.id) => s.last30Days,
                        _ => ItemText.cardSubtitle(s, item),
                      },
                      image: images.itemImageOrNull(item, size: pixels),
                      cover: cover(item),
                      circle: item.kind == ItemKind.artist,
                      playing: ref.watch(playingFromProvider(item.id)),
                      onPressed: () => onOpen(item),
                      onPlay: () => onPlay(item),
                      playLabel: s.playItem(item.name),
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
      ),
    );
  }
}

/// New releases: a smaller cover beside the name, the artist and the day.
class _ReleaseRow extends ConsumerWidget {
  const _ReleaseRow({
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
    final images = ref.watch(imageServiceProvider);
    final pixels = (84 * MediaQuery.devicePixelRatioOf(context)).round();
    final list = items.valueOrNull;
    if (list != null && list.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: _sectionTop),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskSectionHeader(title: title),
          const SizedBox(height: 6),
          if (list == null && items.hasError)
            DeskSectionError(onRetry: onRetry)
          else if (list == null)
            const SizedBox(height: 96)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = (constraints.maxWidth / 250).floor().clamp(
                  1,
                  4,
                );
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < columns; i++)
                      Expanded(
                        child: i >= list.length
                            ? const SizedBox.shrink()
                            : Transform.translate(
                                // The row's own inset, so the covers line up
                                // with the rows above.
                                offset: const Offset(-10, 0),
                                child: DeskMediaRow(
                                  title: list[i].name,
                                  subtitle: ItemText.artist(list[i]),
                                  detail: switch (ItemText.releaseDay(
                                    list[i],
                                  )) {
                                    final day? => s.releasedOn(day),
                                    null => null,
                                  },
                                  size: 84,
                                  image: images.itemImageOrNull(
                                    list[i],
                                    size: pixels,
                                  ),
                                  playing: ref.watch(
                                    playingFromProvider(list[i].id),
                                  ),
                                  onPressed: () => onOpen(list[i]),
                                  onSecondaryTap: (position) =>
                                      onMenu(list[i], position),
                                ),
                              ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
