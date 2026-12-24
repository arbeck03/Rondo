import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/recommendations/mix_maker.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_row.dart';
import 'package:jplayer/src/presentation/pages/home/home_parts.dart';
import 'package:jplayer/src/presentation/pages/home/left_off.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/server_in_use.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/dev_tools_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Where the app opens: what was left halfway, what is due again, what is
/// new (boards `Home`, `HomeOffline`, `HomeNew`). Which rows, and in what
/// order, is up to Settings, Home.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late DeviceType _device;
  Timer? _updateTimer;

  final _scroll = ScrollController();
  Timer? _partTimer;

  double get _edge => _device.isMobile ? 20 : 24;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      contentUpdateIntervalProvider,
      (_, interval) => _scheduleUpdates(interval),
      fireImmediately: true,
    );
    _awaitNextPart();
  }

  /// The title and the first mix change with the time of day.
  void _awaitNextPart() {
    final now = ref.read(clockProvider)();
    final next = [5, 12, 18, 23, 29]
        .map((hour) => DateTime(now.year, now.month, now.day, hour))
        .firstWhere((at) => at.isAfter(now));
    _partTimer = Timer(next.difference(now) + const Duration(seconds: 1), () {
      if (!mounted) return;
      ref
        ..invalidate(homeMixesProvider)
        ..read(currentDayProvider.notifier).check();
      setState(_awaitNextPart);
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _partTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _scheduleUpdates(ContentUpdateInterval interval) {
    _updateTimer?.cancel();
    final duration = interval.duration;
    if (duration == null) return;
    _updateTimer = Timer.periodic(duration, (_) => _updateContent());
  }

  void _updateContent() {
    if (ref.read(isOfflineProvider)) return;
    ref.refreshHomeSections();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  List<ContextMenuAction> Function(BuildContext, LibraryItem) _cardOptions(
    ProviderOrFamily provider,
  ) =>
      (context, item) => contextMenuActions(
        context,
        ref,
        item,
        scope: ContextMenuScope.browse,
        onLike: (item) async {
          await toggleFavourite(ref, item);
          ref.invalidate(provider);
        },
      );

  List<ContextMenuAction> _setOptions(BuildContext context, LibraryItem item) =>
      contextMenuActions(context, ref, item, scope: ContextMenuScope.browse);

  void _onAlbumTap(LibraryItem album) {
    context.pushNamed(
      branchAwareName(context, Routes.album),
      extra: {'album': album},
    );
  }

  void _onPlaylistTap(LibraryItem playlist) {
    if (isLikedSongsId(playlist.id)) {
      context.pushNamed(branchAwareName(context, Routes.favouriteSongs));
      return;
    }
    if (isOnRepeatId(playlist.id)) {
      context.pushNamed(branchAwareName(context, Routes.onRepeat));
      return;
    }
    ref.read(currentPlaylistProvider.notifier).setPlaylist(playlist);
    context.pushNamed(
      branchAwareName(context, Routes.playlist),
      extra: {'playlist': playlist},
    );
  }

  Future<void> _onPlayAlbum(LibraryItem album) => _play(
    album,
    () => ref.read(setPlaybackProvider.notifier).playAlbum(album),
  );

  Future<void> _onPlayPlaylist(LibraryItem playlist) => _play(
    playlist,
    () => isLikedSongsId(playlist.id)
        ? ref.read(setPlaybackProvider.notifier).playFavouriteSongs(playlist)
        : ref.read(setPlaybackProvider.notifier).playPlaylist(playlist),
  );

  Future<void> _play(
    LibraryItem item,
    Future<SetPlaybackResult> Function() action,
  ) async {
    final result = await action();
    if (result == SetPlaybackResult.empty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).nothingToPlay(item.name))),
      );
    }
  }

  void _onGeneratedPlaylistTap(LibraryItem playlist) => context.pushNamed(
    branchAwareName(context, Routes.generatedPlaylist),
    extra: {'playlist': playlist},
  );

  Future<void> _onPlayGeneratedPlaylist(LibraryItem playlist) => _play(
    playlist,
    () =>
        ref.read(setPlaybackProvider.notifier).playGeneratedPlaylist(playlist),
  );

  Widget? _generatedPlaylistCover(LibraryItem playlist) {
    if (ref.watch(customPlaylistCoverProvider(playlist.id)) != null) {
      return null;
    }
    final playlists = ref.watch(homeMixesProvider).valueOrNull;
    final songs = playlists
        ?.firstWhereOrNull((candidate) => candidate.item.id == playlist.id)
        ?.coverSongs;
    if (songs == null || songs.isEmpty) return null;

    final imageService = ref.read(imageServiceProvider);
    return CoverMosaic(
      images: [for (final song in songs) imageService.itemImage(song)],
    );
  }

  Widget _regenerateButton() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        onPressed: () => unawaited(
          ref.read(todaysPlaylistsProvider.notifier).forgetToday(),
        ),
        icon: const Icon(Icons.delete_outline),
        iconSize: 20,
        tooltip: 'Forget mixes, restart to re-sync (debug)',
        color: Theme.of(context).colorScheme.onSurface,
      ),
      IconButton(
        onPressed: () =>
            unawaited(ref.read(todaysPlaylistsProvider.notifier).regenerate()),
        icon: const Icon(Icons.refresh),
        iconSize: 20,
        tooltip: 'Rebuild mixes (debug)',
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ],
  );

  Widget _playlistSortButton() {
    final sort = ref.watch(homePlaylistSortProvider);
    return AppDropdown<EntityFilter>(
      buttonBuilder: (_) => Tooltip(
        message: S.of(context).sortPlaylists,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: RondoIcon(
              RondoIcons.sort,
              size: 22,
              color: AppPalette.from(context).text,
            ),
          ),
        ),
      ),
      value: sort.orderBy,
      onChanged: (value) => ref
          .read(appSettingsProvider.notifier)
          .setHomePlaylistSort(sort.select(value)),
      entries: [
        for (final value in ItemList.playlists.sortOptions())
          AppDropdownEntry(
            value: value,
            label: value.label,
            trailingBuilder: (color) => Icon(
              sort.desc ? Icons.arrow_upward : Icons.arrow_downward,
              color: color,
            ),
          ),
      ],
    );
  }

  void _onRecentlyPlayedTap(LibraryItem item) {
    if (!isInstantMixId(item.id)) return _onAlbumTap(item);
    ref.read(instantMixesProvider.notifier).touch(item.id);
    unawaited(
      context.pushNamed(
        branchAwareName(context, Routes.instantMix),
        extra: {'mix': item},
      ),
    );
  }

  Future<void> _onPlayRecentlyPlayed(LibraryItem item) async {
    if (!isInstantMixId(item.id)) return _onPlayAlbum(item);
    final mix = ref.read(instantMixesProvider.notifier).byId(item.id);
    if (mix == null) return;
    await ref.read(setPlaybackProvider.notifier).playInstantMix(mix);
  }

  Widget? _instantMixCover(LibraryItem item) {
    if (!isInstantMixId(item.id)) return null;
    if (ref.watch(customPlaylistCoverProvider(item.id)) != null) return null;
    final songs = ref
        .watch(libraryInstantMixesProvider)
        .firstWhereOrNull((mix) => mix.item.id == item.id)
        ?.songs;
    if (songs == null || songs.isEmpty) return null;

    final imageService = ref.read(imageServiceProvider);
    return CoverMosaic(
      images: [
        for (final song in songs.take(4)) imageService.itemImage(song),
      ],
    );
  }

  void _onFavouriteTap(LibraryItem item) =>
      item.kind == ItemKind.playlist ? _onPlaylistTap(item) : _onAlbumTap(item);

  Future<void> _onPlayFavourite(LibraryItem item) =>
      item.kind == ItemKind.playlist
      ? _onPlayPlaylist(item)
      : _onPlayAlbum(item);

  void _refreshFavourites() => ref
    ..invalidate(favouriteAlbumsProvider)
    ..invalidate(favouritePlaylistsProvider);

  void _onFavouritesTap() =>
      context.pushNamed(branchAwareName(context, Routes.favouriteSongs));

  void _onRecentlyAddedTap() {
    ref.read(browseViewRequestProvider.notifier).state = ItemList.albums;
    context.goNamed(Routes.browse.name);
  }

  void _onPlaylistsTap() {
    ref.read(browseViewRequestProvider.notifier).state = ItemList.playlists;
    context.goNamed(Routes.browse.name);
  }

  /// "Tuesday evening". The night still belongs to the day before.
  String _title(S s) {
    final now = ref.watch(clockProvider)();
    final day = DateFormat(
      'EEEE',
      'en_US',
    ).format(now.subtract(const Duration(hours: 5)));
    return switch (DayPart.of(now)) {
      DayPart.morning => s.homeMorning(day),
      DayPart.afternoon => s.homeAfternoon(day),
      DayPart.evening => s.homeEvening(day),
      DayPart.night => s.homeNight(day),
    };
  }

  Widget _header({required bool isNew}) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final tablet = TabletLayout.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(_edge, tablet ? 24 : 20, 8, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    isNew ? s.welcome : _title(s),
                    style: RondoText.heroTitle.copyWith(
                      fontSize: tablet ? 40 : 32,
                      height: 1.2,
                      color: p.text,
                    ),
                  ),
                ),
                // The tablet has it in the rail.
                if (!tablet && !isNew) const ServerInUse(padding: 0),
              ],
            ),
          ),
          if (!tablet && !isNew)
            RondoIconButton(
              icon: RondoIcons.journal,
              label: s.journal,
              onPressed: () => unawaited(
                context.pushNamed(branchAwareName(context, Routes.journal)),
              ),
            ),
          RondoIconButton(
            icon: RondoIcons.sliders,
            label: s.settings,
            onPressed: () => unawaited(
              context.pushNamed(Routes.settings.name),
            ),
          ),
        ],
      ),
    );
  }

  /// Albums added in the last 30 days, as far as the server says when.
  AsyncValue<List<LibraryItem>> get _newAlbums {
    final since = ref.watch(clockProvider)().subtract(const Duration(days: 30));
    return ref
        .watch(recentlyAddedAlbumsProvider)
        .whenData(
          (albums) => [
            for (final album in albums)
              if (album.dateAdded?.isAfter(since) ?? true) album,
          ],
        );
  }

  AsyncValue<List<LibraryItem>> get _playlists {
    final server = ref.watch(homePlaylistsProvider);
    return (server.isLoading && server.hasValue
            ? AsyncValue.data(server.requireValue)
            : server)
        .whenData(
          (list) => [
            ?ref.watch(likedSongsPlaylistProvider),
            ?ref.watch(onRepeatCardProvider).valueOrNull,
            ...ref.watch(smartPlaylistItemsProvider),
            ...list,
          ],
        );
  }

  Widget _row(HomeRow row) {
    final s = S.of(context);
    switch (row) {
      case HomeRow.leftOff:
        final points = ref.watch(leftOffProvider).valueOrNull ?? const [];
        return points.isEmpty
            ? const SizedBox.shrink()
            : LeftOffSection(points: points, edge: _edge);
      case HomeRow.comesBack:
        final entries = ref.watch(comesBackProvider).valueOrNull ?? const [];
        return entries.isEmpty
            ? const SizedBox.shrink()
            : ComesBackRow(
                entries: entries,
                edge: _edge,
                cardSize: _device.isMobile ? 166 : 206,
                offline: ref.watch(isOfflineProvider),
              );
      case HomeRow.newInLibrary:
        return ItemCarousel(
          title: s.newInLibrary,
          items: _newAlbums,
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onAlbumTap,
          onPlayPressed: _onPlayAlbum,
          onTitleTap: _onRecentlyAddedTap,
          optionsBuilder: _cardOptions(recentlyAddedAlbumsProvider),
          onRetry: () => ref.invalidate(recentlyAddedAlbumsProvider),
        );
      case HomeRow.mixes:
        final mixes = ref.watch(homeMixesProvider);
        return ItemCarousel(
          title: s.mixedFromLibrary,
          items: mixes.whenData((list) => [for (final mix in list) mix.item]),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onGeneratedPlaylistTap,
          onPlayPressed: _onPlayGeneratedPlaylist,
          titleAction: s.howItWorks,
          onTitleTap: () =>
              unawaited(context.pushNamed(Routes.tasteProfile.name)),
          coverBuilder: _generatedPlaylistCover,
          subtitleBuilder: (item) => item.overview ?? '',
          optionsBuilder: _setOptions,
          onRetry: () => ref.invalidate(todaysPlaylistsProvider),
          trailing: ref.watch(devToolsEnabledProvider)
              ? _regenerateButton()
              : null,
        );
      case HomeRow.onTheWay:
        final requests = ref.watch(
          onTheWayProvider.select((list) => list.requests),
        );
        return requests.isEmpty
            ? const SizedBox.shrink()
            : OnTheWayRows(requests: requests, edge: _edge);
      case HomeRow.kept:
        final pins = ref.watch(pinsProvider);
        return pins.isEmpty
            ? const SizedBox.shrink()
            : KeptRow(pins: pins, edge: _edge);
      case HomeRow.genres:
        return GenresRow(edge: _edge);
      case HomeRow.playlists:
        final playlists = _playlists;
        return ItemCarousel(
          title: s.playlists,
          items: playlists,
          onTitleTap: _onPlaylistsTap,
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onPlaylistTap,
          onPlayPressed: _onPlayPlaylist,
          optionsBuilder: _cardOptions(homePlaylistsProvider),
          onRetry: () => ref.invalidate(homePlaylistsProvider),
          trailing: (playlists.valueOrNull?.isNotEmpty ?? false)
              ? _playlistSortButton()
              : null,
        );
      case HomeRow.recentlyPlayed:
        return ItemCarousel(
          title: s.recentlyPlayedRow,
          items: ref.watch(recentlyPlayedItemsProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onRecentlyPlayedTap,
          onPlayPressed: _onPlayRecentlyPlayed,
          coverBuilder: _instantMixCover,
          optionsBuilder: _cardOptions(recentlyPlayedAlbumsProvider),
          onRetry: () => ref.invalidate(recentlyPlayedAlbumsProvider),
        );
      case HomeRow.favourites:
        return ItemCarousel(
          title: s.favourites,
          items: ref.watch(homeFavouritesProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onFavouriteTap,
          onPlayPressed: _onPlayFavourite,
          onTitleTap: _onFavouritesTap,
          optionsBuilder: _cardOptions(homeFavouritesProvider),
          onRetry: _refreshFavourites,
        );
      case HomeRow.frequentlyPlayed:
        return ItemCarousel(
          title: s.frequentlyPlayedRow,
          items: ref.watch(frequentlyPlayedAlbumsProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onAlbumTap,
          onPlayPressed: _onPlayAlbum,
          optionsBuilder: _cardOptions(frequentlyPlayedAlbumsProvider),
          onRetry: () => ref.invalidate(frequentlyPlayedAlbumsProvider),
        );
      case HomeRow.recentReleases:
        return ReleaseCardStrip(
          title: s.recentReleases,
          items: ref.watch(recentReleasesProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onAlbumTap,
          onPlayPressed: _onPlayAlbum,
          optionsBuilder: _cardOptions(recentReleasesProvider),
          onRetry: () => ref.invalidate(recentReleasesProvider),
        );
    }
  }

  /// Without the server: what is stored here, and nothing that would need
  /// to be asked for (board `HomeOffline`).
  List<Widget> _offlineRows(List<HomeRow> rows) {
    final s = S.of(context);
    final saved = ref.watch(downloadedAlbumsProvider);
    final albums = saved.valueOrNull;
    if (albums == null && saved.isLoading) return const [];
    if (albums == null || albums.isEmpty) return [LoadTrouble(edge: _edge)];
    return [
      if (rows.contains(HomeRow.leftOff)) _row(HomeRow.leftOff),
      ItemCarousel(
        title: s.onThisPhone,
        items: AsyncData([
          for (final album in albums.take(20)) album.item,
        ]),
        device: _device,
        horizontalPadding: _edge,
        onItemTap: _onAlbumTap,
        onPlayPressed: _onPlayAlbum,
        onTitleTap: () => context.goNamed(Routes.downloads.name),
        optionsBuilder: _setOptions,
      ),
      if (rows.contains(HomeRow.comesBack)) _row(HomeRow.comesBack),
    ];
  }

  /// Nothing played, left halfway or pinned yet (board `HomeNew`).
  bool get _isNew {
    final history = ref.watch(
      listeningHistoryProvider.select(
        (value) => value.valueOrNull?.plays.isEmpty,
      ),
    );
    return (history ?? false) &&
        ref.watch(leftOffProvider).valueOrNull?.isEmpty == true &&
        ref.watch(pinsProvider).isEmpty;
  }

  Future<void> _reload() async {
    if (ref.read(isOfflineProvider)) {
      await ref.read(connectivityProvider.notifier).refresh();
      return;
    }
    ref.refreshHomeSections();
    await ref
        .read(recentlyAddedAlbumsProvider.future)
        .then<void>((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final isOffline = ref.watch(isOfflineProvider);
    final isNew = !isOffline && _isNew;
    final shown = [
      for (final row in ref.watch(homeRowOrderProvider))
        if (ref.watch(homeRowShownProvider(row))) row,
    ];
    final rows = isNew
        ? [HomeWelcome(edge: _edge)]
        : isOffline
        ? _offlineRows(shown)
        : [for (final row in shown) _row(row)];

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _reload,
          color: p.text,
          backgroundColor: p.raised,
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header(isNew: isNew)),
              SliverList.builder(
                itemCount: rows.length,
                itemBuilder: (_, index) => rows[index],
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              const SliverBarInset(),
            ],
          ),
        ),
      ),
    );
  }
}
