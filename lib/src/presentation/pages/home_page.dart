import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/playlist_cover/built_in_cover.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_row.dart';
import 'package:jplayer/src/presentation/pages/home/drift_section.dart';
import 'package:jplayer/src/presentation/pages/home/home_parts.dart';
import 'package:jplayer/src/presentation/pages/home/instant_mix_card.dart';
import 'package:jplayer/src/presentation/pages/home/left_off.dart';
import 'package:jplayer/src/presentation/pages/home/mix_reason.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/continue_card.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/dev_tools_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Where the app opens: the rows of version 1 in the new design (boards
/// `HomeV1`, `HomeV1Full`; `HomeNew` before anything was played). Which rows,
/// and in what order, is up to Settings, Home, which the button at the end opens.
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

  /// The first mix changes with the time of day.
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

  /// The covers of a genre mix's songs; null for a mix with one cover.
  Widget? _generatedPlaylistCover(WidgetRef sectionRef, LibraryItem playlist) {
    if (BuiltInCover.of(playlist.id) != null ||
        sectionRef.watch(customPlaylistCoverProvider(playlist.id)) != null) {
      return null;
    }
    final playlists = sectionRef.watch(homeMixesProvider).valueOrNull;
    final songs = playlists
        ?.firstWhereOrNull((candidate) => candidate.item.id == playlist.id)
        ?.coverSongs;
    if (songs == null || songs.isEmpty) return null;

    final imageService = sectionRef.read(imageServiceProvider);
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

  Widget _playlistSortButton(WidgetRef sectionRef) {
    final sort = sectionRef.watch(homePlaylistSortProvider);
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
      onChanged: (value) => sectionRef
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
    openInstantMix(context, ref, item);
  }

  void _onPlayedTap(PlayedOrder order) => context.pushNamed(
    branchAwareName(context, Routes.playedAlbums),
    pathParameters: {'order': order.name},
  );

  Future<void> _onPlayRecentlyPlayed(LibraryItem item) async {
    if (!isInstantMixId(item.id)) return _onPlayAlbum(item);
    final mix = ref.read(instantMixesProvider.notifier).byId(item.id);
    if (mix == null) return;
    await ref.read(setPlaybackProvider.notifier).playInstantMix(mix);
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

  Future<void> _reloadFavourites() async {
    _refreshFavourites();
    await Future.wait([
      ref.read(favouritePlaylistsProvider.future),
      ref.read(favouriteAlbumsProvider.future),
    ]);
  }

  /// Under a playlist: how many songs. Null, an album, gives its artist.
  String? _cardNote(WidgetRef sectionRef, LibraryItem item) {
    if (item.kind != ItemKind.playlist) return null;
    final s = S.of(context);
    if (isOnRepeatId(item.id)) return s.onRepeatNote;
    final int? count;
    if (isLikedSongsId(item.id)) {
      final page = sectionRef.watch(favouriteSongsProvider).valueOrNull;
      count = page == null
          ? null
          : max(page.totalRecordCount, page.items.length);
    } else if (item.songCount case final songs?) {
      count = songs;
    } else if (sectionRef
        .watch(smartPlaylistItemsProvider)
        .any((smart) => smart.id == item.id)) {
      count = sectionRef.watch(smartSongCountProvider(item.id)).valueOrNull;
    } else {
      count = null;
    }
    return count == null || count == 0 ? '' : s.songCount(count);
  }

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

  Widget _header({required bool isNew}) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    Widget title(String text) => Semantics(
      header: true,
      child: Text(
        text,
        maxLines: large ? 3 : 1,
        overflow: TextOverflow.ellipsis,
        style: RondoText.heroTitle.copyWith(
          letterSpacing: -0.84,
          height: 1.2,
          color: p.text,
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(_edge, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: isNew
                  ? title(s.welcome)
                  : Semantics(
                      button: true,
                      child: InkWell(
                        onTap: () => unawaited(showMusicSwitcher(context)),
                        borderRadius: BorderRadius.circular(12),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              Flexible(child: title(_libraryName(s))),
                              RondoIcon(
                                RondoIcons.chevronDown,
                                size: 20,
                                color: p.text,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          if (!isNew) ...[
            RondoIconButton(
              icon: RondoIcons.journal,
              label: s.listeningStats,
              onPressed: () => unawaited(
                context.pushNamed(branchAwareName(context, Routes.journal)),
              ),
            ),
            if (ref.watch(settingProvider(AppSetting.pinsEnabled)))
              const PinnedItemsButton(),
            if (ref.watch(settingProvider(AppSetting.offlineModeToggle)))
              const OfflineModeButton(),
          ],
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

  /// The library as the server calls it now; the one remembered from last
  /// time until it answers.
  String _libraryName(S s) {
    final current = ref.watch(currentLibraryProvider).valueOrNull;
    final fresh = ref
        .watch(librariesProvider)
        .valueOrNull
        ?.firstWhereOrNull((library) => library.id == current?.id);
    final name = (fresh ?? current)?.name ?? '';
    return name.isEmpty ? s.yourMusic : name;
  }

  AsyncValue<List<LibraryItem>> _playlists(WidgetRef sectionRef) {
    final server = sectionRef.watch(homePlaylistsProvider);
    return (server.isLoading && server.hasValue
            ? AsyncValue.data(server.requireValue)
            : server)
        .whenData(
          (list) => [
            ?sectionRef.watch(likedSongsPlaylistProvider),
            ?sectionRef.watch(onRepeatCardProvider).valueOrNull,
            ...sectionRef.watch(smartPlaylistItemsProvider),
            ...list,
          ],
        );
  }

  Widget _row(HomeRow row, {required bool first}) => RepaintBoundary(
    key: ValueKey('home-row:${row.name}'),
    child: Consumer(
      builder: (context, sectionRef, _) => SmoothSlot(
        crossfade: false,
        child: _buildRow(sectionRef, row, first: first),
      ),
    ),
  );

  Widget _buildRow(WidgetRef sectionRef, HomeRow row, {required bool first}) {
    final s = S.of(context);
    switch (row) {
      case HomeRow.leftOff:
        final points = sectionRef.watch(leftOffProvider).valueOrNull ?? const [];
        return points.isEmpty
            ? const SizedBox.shrink()
            : LeftOffSection(
                points: points,
                edge: _edge,
                topMargin: first ? 6 : 24,
              );
      case HomeRow.comesBack:
        final entries =
            sectionRef.watch(comesBackProvider).valueOrNull ?? const [];
        return entries.isEmpty
            ? const SizedBox.shrink()
            : ComesBackRow(
                entries: entries,
                edge: _edge,
                cardSize: _device.isMobile ? 166 : 206,
                offline: sectionRef.watch(isOfflineProvider),
              );
      case HomeRow.recentlyAdded:
        return ItemCarousel(
          title: s.recentlyAddedRow,
          items: sectionRef.watch(recentlyAddedAlbumsProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onAlbumTap,
          onPlayPressed: _onPlayAlbum,
          onTitleTap: _onRecentlyAddedTap,
          optionsBuilder: _cardOptions(recentlyAddedAlbumsProvider),
          onRetry: () => sectionRef.invalidate(recentlyAddedAlbumsProvider),
          onRefresh: () => sectionRef.refresh(recentlyAddedAlbumsProvider.future),
        );
      case HomeRow.madeForYou:
        final mixes = sectionRef.watch(homeMixesProvider);
        return ItemCarousel(
          title: s.madeForYouRow,
          items: mixes.whenData((list) => [for (final mix in list) mix.item]),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onGeneratedPlaylistTap,
          onPlayPressed: _onPlayGeneratedPlaylist,
          coverBuilder: (item) => _generatedPlaylistCover(sectionRef, item),
          subtitleBuilder: (item) => mixReason(s, item) ?? '',
          optionsBuilder: _setOptions,
          onRetry: () => sectionRef.invalidate(todaysPlaylistsProvider),
          trailing: sectionRef.watch(devToolsEnabledProvider)
              ? _regenerateButton()
              : null,
        );
      case HomeRow.onTheWay:
        final requests = sectionRef.watch(
          onTheWayProvider.select((list) => list.requests),
        );
        return requests.isEmpty
            ? const SizedBox.shrink()
            : OnTheWayRows(requests: requests, edge: _edge);
      case HomeRow.kept:
        final pins = sectionRef.watch(pinsProvider);
        return pins.isEmpty
            ? const SizedBox.shrink()
            : KeptRow(pins: pins, edge: _edge);
      case HomeRow.genres:
        return GenresRow(edge: _edge);
      case HomeRow.playlists:
        final playlists = _playlists(sectionRef);
        return ItemCarousel(
          title: s.playlists,
          items: playlists,
          onTitleTap: _onPlaylistsTap,
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onPlaylistTap,
          onPlayPressed: _onPlayPlaylist,
          optionsBuilder: _cardOptions(homePlaylistsProvider),
          onRetry: () => sectionRef.invalidate(homePlaylistsProvider),
          onRefresh: () => sectionRef.refresh(homePlaylistsProvider.future),
          subtitleBuilder: (item) => _cardNote(sectionRef, item),
          trailing: (playlists.valueOrNull?.isNotEmpty ?? false)
              ? _playlistSortButton(sectionRef)
              : null,
        );
      case HomeRow.recentlyPlayed:
        return ItemCarousel(
          title: s.recentlyPlayedRow,
          items: sectionRef.watch(recentlyPlayedItemsProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onRecentlyPlayedTap,
          onPlayPressed: _onPlayRecentlyPlayed,
          coverBuilder: (item) => instantMixCover(sectionRef, item),
          onTitleTap: () => _onPlayedTap(PlayedOrder.recent),
          optionsBuilder: _cardOptions(recentlyPlayedAlbumsProvider),
          onRetry: () => sectionRef.invalidate(recentlyPlayedAlbumsProvider),
          onRefresh: () => sectionRef.refresh(recentlyPlayedAlbumsProvider.future),
        );
      case HomeRow.favourites:
        return ItemCarousel(
          title: s.favourites,
          items: sectionRef.watch(homeFavouritesProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onFavouriteTap,
          onPlayPressed: _onPlayFavourite,
          onTitleTap: _onFavouritesTap,
          optionsBuilder: _cardOptions(homeFavouritesProvider),
          onRetry: _refreshFavourites,
          onRefresh: _reloadFavourites,
          subtitleBuilder: (item) => _cardNote(sectionRef, item),
        );
      case HomeRow.frequentlyPlayed:
        return ItemCarousel(
          title: s.frequentlyPlayedRow,
          items: sectionRef.watch(frequentlyPlayedAlbumsProvider),
          onTitleTap: () => _onPlayedTap(PlayedOrder.frequent),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onAlbumTap,
          onPlayPressed: _onPlayAlbum,
          optionsBuilder: _cardOptions(frequentlyPlayedAlbumsProvider),
          onRetry: () => sectionRef.invalidate(frequentlyPlayedAlbumsProvider),
          onRefresh: () =>
              sectionRef.refresh(frequentlyPlayedAlbumsProvider.future),
        );
      case HomeRow.recentReleases:
        return ReleaseCardStrip(
          title: s.recentReleases,
          items: sectionRef.watch(recentReleasesProvider),
          device: _device,
          horizontalPadding: _edge,
          onItemTap: _onAlbumTap,
          onPlayPressed: _onPlayAlbum,
          optionsBuilder: _cardOptions(recentReleasesProvider),
          onRetry: () => sectionRef.invalidate(recentReleasesProvider),
        );
    }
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
    final withDrift = ref.watch(driftShownProvider);
    final rows = isNew
        ? [HomeWelcome(edge: _edge)]
        : isOffline
        ? [
            // What is saved on the phone still plays.
            if (withDrift &&
                (ref.watch(downloadedSongsProvider).valueOrNull?.isNotEmpty ??
                    false))
              DriftSection(edge: _edge),
            LoadTrouble(edge: _edge, offerAddress: true),
          ]
        : [
            SmoothSlot(
              key: const ValueKey('home-continue'),
              crossfade: false,
              child: ContinueCard(horizontalPadding: _edge),
            ),
            if (withDrift) DriftSection(edge: _edge),
            for (final (index, row) in shown.indexed)
              _row(row, first: index == 0 && !withDrift),
          ];

    return Scaffold(
      backgroundColor: p.background,
      resizeToAvoidBottomInset: false,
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
              if (!isNew && !isOffline)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Center(
                      child: SecondaryButton(
                        label: S.of(context).arrangeHome,
                        icon: RondoIcons.sort,
                        onPressed: () => unawaited(
                          context.pushNamed(
                            Routes.settingsSection.name,
                            pathParameters: {
                              'section': SettingsSection.home.name,
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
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
