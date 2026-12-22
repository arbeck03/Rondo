import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/dev_tools_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _iconRowHeight = 48.0;

  late DeviceType _device;
  Timer? _updateTimer;

  double get _horizontalPadding => _device.isMobile
      ? 20
      : _device.isTabletLandscape
      ? 40
      : 30;

  double get _navigationBarHeight => _device.isMobile
      ? _iconRowHeight
      : _device.isTabletLandscape
      ? 88
      : 100;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      contentUpdateIntervalProvider,
      (_, interval) => _scheduleUpdates(interval),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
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
        SnackBar(content: Text('Nothing to play in "${item.name}"')),
      );
    }
  }

  void _onGeneratedPlaylistTap(LibraryItem playlist) => context.pushNamed(
    Routes.homeGeneratedPlaylist.name,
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
    final playlists = ref.watch(todaysPlaylistsProvider).valueOrNull;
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
      context.pushNamed(Routes.homeInstantMix.name, extra: {'mix': item}),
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

  Future<void> _reloadFavourites() async {
    _refreshFavourites();
    await Future.wait([
      ref.read(favouritePlaylistsProvider.future),
      ref.read(favouriteAlbumsProvider.future),
    ]);
  }

  void _onFavouritesTap() =>
      context.pushNamed(branchAwareName(context, Routes.favourites));

  void _onRecentlyAddedTap() {
    ref.read(browseViewRequestProvider.notifier).state = ItemList.albums;
    context.goNamed(Routes.browse.name);
  }

  void _onPlaylistsTap() {
    ref.read(browseViewRequestProvider.notifier).state = ItemList.playlists;
    context.goNamed(Routes.browse.name);
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(isOfflineProvider);
    final serverPlaylists = ref.watch(homePlaylistsProvider);
    final playlists =
        (serverPlaylists.isLoading && serverPlaylists.hasValue
                ? AsyncValue.data(serverPlaylists.requireValue)
                : serverPlaylists)
            .whenData(
              (list) => [
                ?ref.watch(likedSongsPlaylistProvider),
                ?ref.watch(onRepeatCardProvider).valueOrNull,
                ...ref.watch(smartPlaylistItemsProvider),
                ...list,
              ],
            );

    return ScrollablePageScaffold(
      useGradientBackground: false,
      navigationBar: PageNavigationBar(
        height: _navigationBarHeight,
        horizontalPadding: _horizontalPadding,
        // ice-H-Full: the library name as the title, then 44 px actions.
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: LibrarySelectorButton(
                  size: _device.isMobile ? 32 : 40,
                  showName: true,
                  asTitle: true,
                  maxNameWidth: 280,
                ),
              ),
            ),
            if (ref.watch(listenBrainzAccountProvider).isConnected)
              IconButton(
                tooltip: 'Listening stats',
                onPressed: () =>
                    unawaited(context.pushNamed(Routes.homeStats.name)),
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                padding: EdgeInsets.zero,
                icon: RondoIcon(
                  RondoIcons.bars,
                  size: 22,
                  color: AppPalette.from(context).text,
                ),
              ),
            if (ref.watch(settingProvider(AppSetting.pinsEnabled)))
              const PinnedItemsButton(iconSize: 22, tapSize: 44),
            if (ref.watch(settingProvider(AppSetting.offlineModeToggle)))
              const OfflineModeButton(),
          ],
        ),
      ),
      contentPadding: const EdgeInsets.only(bottom: 30),
      slivers: [
        if (isOffline)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
              child: OfflineNotice(
                message:
                    "You're offline. Your library will be back "
                    'once the server is reachable.',
                showDownloadsLink: true,
              ),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: ContinueCard(horizontalPadding: _horizontalPadding),
          ),
          if (!ref.watch(settingProvider(AppSetting.recentlyAddedHidden)))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Recently added',
                items: ref.watch(recentlyAddedAlbumsProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onAlbumTap,
                onPlayPressed: _onPlayAlbum,
                onTitleTap: _onRecentlyAddedTap,
                optionsBuilder: _cardOptions(recentlyAddedAlbumsProvider),
                onRetry: () => ref.invalidate(recentlyAddedAlbumsProvider),
                onRefresh: () =>
                    ref.refresh(recentlyAddedAlbumsProvider.future),
              ),
            ),
          if (!ref.watch(settingProvider(AppSetting.recentReleasesHidden)))
            SliverToBoxAdapter(
              child: ReleaseCardStrip(
                title: 'Recent releases',
                items: ref.watch(recentReleasesProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onAlbumTap,
                onPlayPressed: _onPlayAlbum,
                optionsBuilder: _cardOptions(recentReleasesProvider),
                onRetry: () => ref.invalidate(recentReleasesProvider),
              ),
            ),
          if (!ref.watch(
            settingProvider(AppSetting.generatedPlaylistsDisabled),
          ))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Made for you',
                items: ref.watch(todaysPlaylistItemsProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onGeneratedPlaylistTap,
                onPlayPressed: _onPlayGeneratedPlaylist,
                coverBuilder: _generatedPlaylistCover,
                optionsBuilder: _setOptions,
                onRetry: () => ref.invalidate(todaysPlaylistsProvider),
                trailing: ref.watch(devToolsEnabledProvider)
                    ? _regenerateButton()
                    : null,
              ),
            ),
          if (!ref.watch(settingProvider(AppSetting.recentlyPlayedHidden)))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Recently played',
                items: ref.watch(recentlyPlayedItemsProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onRecentlyPlayedTap,
                onPlayPressed: _onPlayRecentlyPlayed,
                coverBuilder: _instantMixCover,
                optionsBuilder: _cardOptions(recentlyPlayedAlbumsProvider),
                onRetry: () => ref.invalidate(recentlyPlayedAlbumsProvider),
                onRefresh: () =>
                    ref.refresh(recentlyPlayedAlbumsProvider.future),
              ),
            ),
          if (!ref.watch(settingProvider(AppSetting.favouritesHidden)))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Favourites',
                items: ref.watch(homeFavouritesProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onFavouriteTap,
                onPlayPressed: _onPlayFavourite,
                onTitleTap: _onFavouritesTap,
                optionsBuilder: _cardOptions(homeFavouritesProvider),
                onRetry: _refreshFavourites,
                onRefresh: _reloadFavourites,
              ),
            ),
          if (!ref.watch(settingProvider(AppSetting.homePlaylistsHidden)))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Playlists',
                items: playlists,
                onTitleTap: _onPlaylistsTap,
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onPlaylistTap,
                onPlayPressed: _onPlayPlaylist,
                optionsBuilder: _cardOptions(homePlaylistsProvider),
                onRetry: () => ref.invalidate(homePlaylistsProvider),
                onRefresh: () => ref.refresh(homePlaylistsProvider.future),
                trailing: (playlists.valueOrNull?.isNotEmpty ?? false)
                    ? _playlistSortButton()
                    : null,
              ),
            ),
          if (!ref.watch(settingProvider(AppSetting.frequentlyPlayedHidden)))
            SliverToBoxAdapter(
              child: ItemCarousel(
                title: 'Frequently played',
                items: ref.watch(frequentlyPlayedAlbumsProvider),
                device: _device,
                horizontalPadding: _horizontalPadding,
                onItemTap: _onAlbumTap,
                onPlayPressed: _onPlayAlbum,
                optionsBuilder: _cardOptions(frequentlyPlayedAlbumsProvider),
                onRetry: () => ref.invalidate(frequentlyPlayedAlbumsProvider),
                onRefresh: () =>
                    ref.refresh(frequentlyPlayedAlbumsProvider.future),
              ),
            ),
        ],
      ],
    );
  }
}
