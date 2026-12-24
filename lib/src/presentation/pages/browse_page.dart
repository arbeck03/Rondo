import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/genre_cover_provider.dart';
import 'package:jplayer/src/domain/providers/library_filter_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/new_playlist_sheets.dart';
import 'package:jplayer/src/presentation/widgets/sort_view_sheet.dart';
import 'package:jplayer/src/presentation/widgets/wall_cover.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The Library tab: albums, artists, playlists, songs and genres.
class BrowsePage extends ConsumerStatefulWidget {
  const BrowsePage({super.key});

  /// The tabs, in the order of the design.
  static const tabs = [
    ItemList.albums,
    ItemList.artists,
    ItemList.playlists,
    ItemList.songs,
    ItemList.genres,
  ];

  @override
  ConsumerState<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends ConsumerState<BrowsePage> {
  static const _shuffleLimit = 500;
  static const _playAllLimit = 1000;

  late final ValueNotifier<ItemList> _currentView;
  final _scrollController = ScrollController();
  final GlobalKey _listKey = GlobalKey();
  Timer? _letterDebounce;
  int _jumpSequence = 0;

  /// Entries before the first item of the list: the favourites.
  int _leading = 0;
  String? _startingSongs;

  late DeviceType _device;

  void _onAlbumTap(LibraryItem album) {
    context.pushNamed(
      Routes.album.name,
      extra: {'album': album},
    );
  }

  void _onArtistTap(LibraryItem artist) => context.pushNamed(
    Routes.artist.name,
    extra: {'artist': artist},
  );

  void _onGenreTap(LibraryItem genre) => context.pushNamed(
    Routes.genre.name,
    extra: {'genre': genre},
  );

  void _onPlaylistTap(LibraryItem playlist) {
    ref.read(currentPlaylistProvider.notifier).setPlaylist(playlist);
    context.pushNamed(
      Routes.playlist.name,
      extra: {'playlist': playlist},
    );
  }

  Future<void> _onPlaySetPressed(LibraryItem item, ItemList view) async {
    final notifier = ref.read(setPlaybackProvider.notifier);
    try {
      final result = await switch (view) {
        _ when isLikedSongsId(item.id) => notifier.playFavouriteSongs(item),
        ItemList.albums => notifier.playAlbum(item),
        ItemList.artists => notifier.playArtist(item),
        ItemList.genres => notifier.playGenre(item),
        ItemList.playlists => notifier.playPlaylist(item),
        ItemList.songs => Future.value(SetPlaybackResult.busy),
      };
      if (result == SetPlaybackResult.empty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).nothingToPlay(item.name))),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).couldNotPlay(item.name))),
        );
      }
    }
  }

  void _onSongTap(LibraryItem song, List<LibraryItem> allSongs) {
    final syntheticAlbum = LibraryItem(
      id: song.albumId ?? song.id,
      name: song.albumName ?? '',
      kind: ItemKind.album,
      albumArtist: song.albumArtist,
      albumArtists: song.albumArtists,
      images: song.images,
    );
    ref.read(playbackProvider.notifier).play(song, allSongs, syntheticAlbum);
  }

  Future<void> _onLikePressed(LibraryItem song) =>
      _onItemLikePressed(song, ItemList.songs);

  Future<void> _onSongRated(LibraryItem song, int rating) async {
    final updated = await rateItem(ref, song, rating);
    ref.read(itemListProvider(ItemList.songs).notifier).updateItem(updated);
  }

  Future<void> _onItemLikePressed(LibraryItem item, ItemList view) async {
    final isFavorite = item.userData.isFavorite;
    await ref
        .read(mediaServerClientProvider)
        .setFavorite(item.id, favorite: !isFavorite);
    ref.read(favouritesChangedProvider.notifier).state++;
    ref
        .read(itemListProvider(view).notifier)
        .updateItem(
          item.copyWith(
            userData: item.userData.copyWith(isFavorite: !isFavorite),
          ),
        );
  }

  Future<void> _playSongs({required bool shuffle}) async {
    if (_startingSongs != null) return;
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _startingSongs = shuffle ? 'shuffle' : 'play');
    try {
      final narrowed = ref.read(libraryFilterProvider(ItemList.songs)).active;
      final list = ref.read(itemListProvider(ItemList.songs)).valueOrNull;
      final sort = ref.read(filterProvider);
      final songs = narrowed
          ? [...?list?.items]
          : (await ref
                    .read(mediaServerClientProvider)
                    .getAllSongs(
                      LibraryQuery(
                        libraryId: ref
                            .read(currentLibraryProvider)
                            .valueOrNull
                            ?.id,
                        sort: shuffle ? ItemSort.random : sort.orderBy.itemSort,
                        direction: sortDirectionOf(descending: sort.desc),
                        limit: shuffle ? _shuffleLimit : _playAllLimit,
                        wholeLibrary: !shuffle,
                      ),
                    ))
                .items;
      if (shuffle) songs.shuffle();
      if (songs.isEmpty) {
        messenger.showSnackBar(
          SnackBar(content: Text(s.nothingToPlay(s.songs))),
        );
        return;
      }
      if (mounted) _onSongTap(songs.first, songs);
    } on Object catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.couldNotPlay(s.songs))));
    } finally {
      if (mounted) setState(() => _startingSongs = null);
    }
  }

  void _openFavourites(LibraryItem _) =>
      context.pushNamed(branchAwareName(context, Routes.favouriteSongs));

  /// The favourite songs, which stand first among the playlists. Null when there
  /// are none, or while the list is narrowed.
  LibraryItem? _favourites(ItemList view) {
    if (view != ItemList.playlists) return null;
    if (ref.watch(libraryFilterProvider(view)).active) return null;
    if (_favouriteCount == 0) return null;
    return ref
        .watch(likedSongsPlaylistProvider)
        ?.copyWith(name: S.of(context).favourites);
  }

  /// How many songs are favourites; null while that isn't known.
  int? get _favouriteCount {
    final page = ref.watch(favouriteSongsProvider).valueOrNull;
    return page == null ? null : max(page.totalRecordCount, page.items.length);
  }

  /// Space between the screen's edge and the content.
  double get _edge => _device.isMobile
      ? 20
      : _device.isTabletLandscape
      ? 40
      : 30;

  double _rowExtent(ItemList view) {
    final scaler = MediaQuery.textScalerOf(context);
    double lines(double title, [double subtitle = 0]) =>
        scaler.scale(title * 1.35) + scaler.scale(subtitle * 1.35) + 10;
    return switch (view) {
      ItemList.genres => max(76.0, lines(26)),
      ItemList.artists || ItemList.playlists => max(72.0, lines(16, 13)),
      ItemList.albums => max(60.0, lines(16, 13)),
      ItemList.songs => max(62.0, lines(16, 13)),
    };
  }

  /// The height of the tabs, which stay at the top.
  double get _chipsExtent => 52;

  void _onLetterSelected(String letter) {
    _letterDebounce?.cancel();
    _letterDebounce = Timer(
      const Duration(milliseconds: 80),
      () => unawaited(_jumpToLetter(letter)),
    );
  }

  Future<void> _jumpToLetter(String letter) async {
    final view = _currentView.value;
    final sequence = ++_jumpSequence;
    final index = await ref
        .read(itemListProvider(view).notifier)
        .indexOfLetter(letter);
    if (index == null ||
        !mounted ||
        sequence != _jumpSequence ||
        _currentView.value != view) {
      return;
    }
    final lead = _leading;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && sequence == _jumpSequence) _scrollToIndex(index + lead);
    });
  }

  void _scrollToIndex(int index) {
    final sliver = _listKey.currentContext?.findRenderObject();
    if (sliver is! RenderSliver || !_scrollController.hasClients) return;
    final constraints = sliver.constraints;
    final double offset;
    if (sliver is RenderSliverFixedExtentBoxAdaptor) {
      final extent = sliver.itemExtent;
      if (extent == null) return;
      offset = index * extent;
    } else if (sliver is RenderSliverGrid) {
      offset = sliver.gridDelegate
          .getLayout(constraints)
          .getGeometryForChildIndex(index)
          .scrollOffset;
    } else {
      return;
    }
    final target = constraints.precedingScrollExtent + offset - _chipsExtent;
    _scrollController.jumpTo(
      target.clamp(0.0, _scrollController.position.maxScrollExtent),
    );
  }

  LibraryItem? _itemAt(ItemList view, PagedItems list, int index) {
    ref.read(itemListProvider(view).notifier).touchPage(index ~/ list.pageSize);
    return list.itemAt(index);
  }

  void _loadMoreNearEnd() {
    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels > 300) return;
    unawaited(
      ref.read(itemListProvider(_currentView.value).notifier).loadMore(),
    );
  }

  void _select(ItemList view) {
    if (_currentView.value == view) return;
    _currentView.value = view;
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  void initState() {
    super.initState();
    final ItemList initialView =
        ref.read(browseViewRequestProvider) ??
        ref.read(defaultBrowseTabProvider);
    _currentView = ValueNotifier(initialView)
      ..addListener(() => _restoreSort(_currentView.value));
    _scrollController.addListener(_loadMoreNearEnd);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(browseViewRequestProvider.notifier).state = null;
      if (ref.read(filterProvider) == _savedSort(initialView)) return;
      _restoreSort(initialView);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  @override
  void dispose() {
    _currentView.dispose();
    _letterDebounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Filter _savedSort(ItemList view) {
    final saved = ref.read(browseSortProvider(view));
    final offered = view.sortOptions(
      albumRatingSort: ref.read(serverCapabilitiesProvider).albumRatingSort,
      albumCountSort: ref.read(serverCapabilitiesProvider).albumCountSort,
    );
    if (offered.contains(saved.orderBy)) return saved;
    return Filter(
      orderBy: view.defaultSortField,
      desc: view.defaultSortDescending,
    );
  }

  void _restoreSort(ItemList view) {
    final sort = _savedSort(view);
    ref
        .read(filterProvider.notifier)
        .filter(field: sort.orderBy, desc: sort.desc);
  }

  void _applySort(Filter next) {
    ref
        .read(filterProvider.notifier)
        .filter(field: next.orderBy, desc: next.desc);
    final serverId = ref.read(currentServerIdProvider);
    if (serverId == null) return;
    ref
        .read(appSettingsProvider.notifier)
        .setBrowseSort(serverId, _currentView.value, next);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(defaultBrowseTabProvider, (previous, next) => _select(next))
      ..listen(browseViewRequestProvider, (previous, next) {
        if (next == null) return;
        _select(next);
        ref.read(browseViewRequestProvider.notifier).state = null;
      });
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: _currentView,
        builder: (context, view, child) => Consumer(
          builder: (context, ref, child) {
            final ruler =
                view.layouts.contains(BrowseLayout.rows) &&
                (ref.watch(letterIndexAvailableProvider(view)).valueOrNull ??
                    false);
            return Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: padding.top),
                  child: CustomScrollbar(
                    controller: _scrollController,
                    enabled: !ruler,
                    child: CustomScrollView(
                      controller: _scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverToBoxAdapter(child: _title(view)),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _TabsHeader(
                            extent: _chipsExtent,
                            child: _tabs(view),
                          ),
                        ),
                        SliverToBoxAdapter(child: _sortRow(view)),
                        if (view == ItemList.songs)
                          SliverToBoxAdapter(child: _songButtons()),
                        ..._items(view, ruler: ruler),
                        const SliverBarInset(),
                      ],
                    ),
                  ),
                ),
                if (ruler) _ruler(view, padding),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _ruler(ItemList view, EdgeInsets padding) => Positioned(
    right: _device.isMobile ? 2 : 8,
    top: padding.top + _chipsExtent + 8,
    bottom: barInset(context, gap: 8),
    child: ListenableBuilder(
      listenable: _scrollController,
      builder: (context, child) {
        // It starts under the order line, which scrolls away.
        final offset = _scrollController.hasClients
            ? _scrollController.offset
            : 0.0;
        return Padding(
          padding: EdgeInsets.only(top: max(0, 128 - offset)),
          child: child,
        );
      },
      child: LetterRuler(
        width: 26,
        reversed: ref.watch(filterProvider.select((filter) => filter.desc)),
        haptics: _device.isMobile,
        used: ref.watch(usedLettersProvider(view)).valueOrNull,
        onLetterSelected: _onLetterSelected,
      ),
    ),
  );

  Widget _title(ItemList view) {
    final s = S.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _edge - 20),
      child: ScreenTitle(
        s.tabLibrary,
        actions: [
          if (view == ItemList.playlists)
            RondoIconButton(
              icon: RondoIcons.plus,
              label: s.newPlaylist,
              onPressed: () => unawaited(showNewPlaylistChoice(context, ref)),
            ),
          RondoIconButton(
            icon: RondoIcons.heart,
            label: s.favourites,
            onPressed: () => context.pushNamed(
              branchAwareName(context, Routes.favouriteSongs),
            ),
          ),
          RondoIconButton(
            icon: RondoIcons.download,
            label: s.onThisPhone,
            onPressed: () => context.pushNamed(Routes.downloads.name),
          ),
        ],
      ),
    );
  }

  Widget _tabs(ItemList view) => SegmentedTabs<ItemList>(
    values: BrowsePage.tabs,
    selected: view,
    labelOf: (value) => itemListLabel(S.of(context), value),
    onSelected: _select,
    padding: EdgeInsets.symmetric(horizontal: _edge),
    spacing: 6,
    fill: _device.isMobile,
  );

  Widget _sortRow(ItemList view) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final style = RondoText.chip.copyWith(color: p.muted);
    final narrowed = ref.watch(libraryFilterProvider(view)).active;
    final label = currentSortLabel(s, ref.watch(filterProvider));
    final count = ref.watch(itemCountProvider(view)).valueOrNull;
    return Padding(
      padding: EdgeInsets.fromLTRB(_edge, 6, _edge, 4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: InkWell(
                onTap: () => unawaited(
                  showSortViewSheet(context, list: view, onSort: _applySort),
                ),
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RondoIcon(
                        RondoIcons.sort,
                        size: 18,
                        color: narrowed ? p.accent : p.muted,
                      ),
                      const SizedBox(width: 8),
                      Flexible(child: Text(label, style: style)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (count != null)
            Text(
              switch (view) {
                ItemList.albums => s.albumCount(count),
                ItemList.artists => s.artistCount(count),
                ItemList.playlists => s.playlistCount(count),
                ItemList.songs => s.songCount(count),
                ItemList.genres => s.genreCount(count),
              },
              style: style.copyWith(fontWeight: FontWeight.w400),
            ),
        ],
      ),
    );
  }

  Widget _songButtons() {
    final s = S.of(context);
    final empty =
        ref.watch(itemListProvider(ItemList.songs)).valueOrNull?.isEmpty ??
        true;
    return Padding(
      padding: EdgeInsets.fromLTRB(_edge, 0, _edge, 8),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: PrimaryButton(
              label: s.playAll,
              icon: RondoIcons.play,
              busy: _startingSongs == 'play',
              onPressed: empty
                  ? null
                  : () => unawaited(_playSongs(shuffle: false)),
            ),
          ),
          Expanded(
            child: SecondaryButton(
              label: s.shuffle,
              icon: RondoIcons.shuffle,
              expand: true,
              onPressed: empty
                  ? null
                  : () => unawaited(_playSongs(shuffle: true)),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _items(ItemList view, {required bool ruler}) {
    final layout = ref.watch(browseLayoutOfProvider(view));
    // Rows make room for the letters; covers let them float over the edge.
    final right = ruler && layout == BrowseLayout.rows
        ? (_edge < 36 ? 36.0 : _edge)
        : _edge;
    final list = ref.watch(itemListProvider(view));
    Widget padded(Widget sliver) => SliverPadding(
      padding: EdgeInsets.only(left: _edge, right: right),
      sliver: sliver,
    );
    return list.when(
      skipLoadingOnReload: false,
      data: (items) => [
        if (items.isEmpty && !_hasSmart(view) && _favourites(view) == null)
          _empty(view)
        else
          padded(_content(view, layout, items)),
        if (view == ItemList.playlists) ..._smartPlaylists(right),
      ],
      error: (error, stackTrace) => [
        SliverToBoxAdapter(
          child: LoadTrouble(
            edge: _edge,
            onRetry: () => ref.invalidate(itemListProvider(view)),
          ),
        ),
      ],
      loading: () => [
        padded(
          layout == BrowseLayout.rows
              ? SliverToBoxAdapter(
                  child: SongRowsShimmer(device: _device, count: 8),
                )
              : AlbumCardsGridShimmer(
                  device: _device,
                  count: layout == BrowseLayout.wall ? 28 : 6,
                  gridDelegate: _gridDelegate(layout),
                ),
        ),
      ],
    );
  }

  bool _hasSmart(ItemList view) =>
      view == ItemList.playlists &&
      ref.watch(smartPlaylistItemsProvider).isNotEmpty;

  Widget _empty(ItemList view) {
    final s = S.of(context);
    final narrowed = ref.watch(libraryFilterProvider(view)).active;
    return SliverToBoxAdapter(
      child: narrowed
          ? StateMessage(
              icon: RondoIcons.sort,
              title: s.nothingHere,
              message: s.nothingMatchesFilter,
              actionLabel: s.changeView,
              onAction: () => unawaited(
                showSortViewSheet(context, list: view, onSort: _applySort),
              ),
            )
          : StateMessage(
              icon: view == ItemList.playlists
                  ? RondoIcons.playlist
                  : RondoIcons.album,
              title: switch (view) {
                ItemList.albums => s.emptyAlbums,
                ItemList.artists => s.emptyArtists,
                ItemList.playlists => s.emptyPlaylists,
                ItemList.songs => s.emptySongs,
                ItemList.genres => s.emptyGenres,
              },
              message: view == ItemList.playlists
                  ? s.emptyPlaylistsHint
                  : s.emptyLibraryHint,
              actionLabel: view == ItemList.playlists ? s.newPlaylist : null,
              onAction: view == ItemList.playlists
                  ? () => unawaited(showNewPlaylistChoice(context, ref))
                  : null,
            ),
    );
  }

  void _open(LibraryItem item) => switch (item.kind) {
    ItemKind.artist => _onArtistTap(item),
    ItemKind.genre => _onGenreTap(item),
    ItemKind.playlist => _onPlaylistTap(item),
    _ => _onAlbumTap(item),
  };

  List<ContextMenuAction> _optionsFor(
    BuildContext context,
    LibraryItem item,
    ItemList view,
  ) => contextMenuActions(
    context,
    ref,
    item,
    scope: ContextMenuScope.browse,
    onLike: (item) => _onItemLikePressed(item, view),
  );

  Widget _content(ItemList view, BrowseLayout layout, PagedItems list) {
    final favourites = _favourites(view);
    final lead = _leading = favourites == null ? 0 : 1;
    if (view == ItemList.songs) return _songs(list);
    if (layout == BrowseLayout.rows) {
      return SliverFixedExtentList.builder(
        key: _listKey,
        itemExtent: _rowExtent(view),
        itemCount: list.length + lead,
        itemBuilder: (context, index) {
          final item = index < lead
              ? favourites
              : _itemAt(view, list, index - lead);
          if (item == null) return SongRowShimmer(device: _device);
          return _row(view, item);
        },
      );
    }
    return SliverGrid.builder(
      key: _listKey,
      gridDelegate: _gridDelegate(layout),
      itemCount: list.length + lead,
      itemBuilder: (context, index) {
        final item = index < lead
            ? favourites
            : _itemAt(view, list, index - lead);
        if (item == null) {
          return layout == BrowseLayout.wall
              ? const ShimmerBox(radius: 6)
              : AlbumCardShimmer(width: 178, device: _device);
        }
        return layout == BrowseLayout.wall
            ? WallCover(
                item: item,
                onTap: () => _openerOf(item)(item),
                actionsBuilder: (context) => _optionsFor(context, item, view),
              )
            : AlbumView(
                album: item,
                radius: 12,
                subtitle: _subtitleOf(item),
                onTap: _openerOf(item),
                onPlayPressed: (item) => _onPlaySetPressed(item, view),
                optionsBuilder: (context) => _optionsFor(context, item, view),
              );
      },
    );
  }

  SliverGridDelegate _gridDelegate(BrowseLayout layout) {
    if (layout == BrowseLayout.wall) {
      return SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _device.isMobile ? 100 : 128,
        mainAxisSpacing: 11,
        crossAxisSpacing: 11,
      );
    }
    final scaler = MediaQuery.textScalerOf(context);
    return CoverGridDelegate(
      maxExtent: _device.isMobile ? 200 : 190,
      mainAxisSpacing: 20,
      crossAxisSpacing: _device.isMobile ? 15 : 24,
      textExtent:
          AlbumView.coverTextSpacing +
          scaler.scale(AlbumView.titleFontSize * AlbumView.lineHeight) +
          scaler.scale(AlbumView.subtitleFontSize * AlbumView.lineHeight) +
          1,
    );
  }

  String? _subtitleOf(LibraryItem item) {
    final s = S.of(context);
    if (isLikedSongsId(item.id)) {
      final count = _favouriteCount;
      return count == null ? '' : s.songCount(count);
    }
    return switch (item.kind) {
      ItemKind.artist =>
        item.albumCount == null ? null : s.albumCount(item.albumCount!),
      ItemKind.genre =>
        item.albumCount == null ? null : s.albumCount(item.albumCount!),
      ItemKind.playlist =>
        item.songCount == null
            ? null
            : _savedPlaylists.contains(item.id)
            ? s.playlistSaved(s.songCount(item.songCount!))
            : s.songCount(item.songCount!),
      _ => item.albumArtist,
    };
  }

  /// Opens [item], the favourites on their own page.
  void Function(LibraryItem) _openerOf(LibraryItem item) =>
      isLikedSongsId(item.id) ? _openFavourites : _open;

  Set<String> get _savedPlaylists =>
      ref.watch(savedItemIdsProvider(ItemList.playlists)).valueOrNull ??
      const {};

  Widget _row(ItemList view, LibraryItem item) {
    final p = AppPalette.from(context);
    if (view == ItemList.genres) {
      return _GenreRow(genre: item, onTap: () => _onGenreTap(item));
    }
    final year = view == ItemList.albums ? item.productionYear : null;
    return ItemRowView(
      item: item,
      coverSize: view == ItemList.albums ? 46 : 56,
      subtitle: _subtitleOf(item),
      onTap: _openerOf(item),
      optionsBuilder: (context) => _optionsFor(context, item, view),
      trailing: view != ItemList.albums
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                year == null || year <= 0 ? '' : '$year',
                style: RondoText.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: p.muted,
                ),
              ),
            ),
    );
  }

  Widget _songs(PagedItems list) {
    final p = AppPalette.from(context);
    final playing = ref.watch(barSongProvider.select((song) => song?.id));
    final byPlays = ref.watch(
      filterProvider.select((f) => f.orderBy == EntityFilter.playCount),
    );
    return SliverFixedExtentList.builder(
      key: _listKey,
      itemExtent: _rowExtent(ItemList.songs),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final song = _itemAt(ItemList.songs, list, index);
        if (song == null) return SongRowShimmer(device: _device);
        return SongRowView(
          song: song,
          isPlaying: playing == song.id,
          onTap: (song) => _onSongTap(song, list.items),
          onLikePressed: _onLikePressed,
          onRatingChanged: _onSongRated,
          showMore: !byPlays,
          trailing: byPlays
              ? Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    '${song.userData.playCount}',
                    semanticsLabel: S
                        .of(context)
                        .timesPlayed(
                          song.userData.playCount,
                        ),
                    style: RondoText.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: p.muted,
                    ),
                  ),
                )
              : null,
          optionsBuilder: (context) => contextMenuActions(
            context,
            ref,
            song,
            scope: ContextMenuScope.browse,
            onLike: _onLikePressed,
          ),
        );
      },
    );
  }

  /// "Keep themselves up to date": the playlists made of rules.
  List<Widget> _smartPlaylists(double right) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final smart = ref.watch(smartPlaylistItemsProvider);
    if (smart.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          s.keepUpToDate,
          horizontalPadding: _edge,
          actionLabel: s.new_,
          onAction: () => unawaited(createSmartPlaylist(context, ref)),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.only(left: _edge, right: right),
        sliver: SliverFixedExtentList.builder(
          itemExtent: _rowExtent(ItemList.playlists),
          itemCount: smart.length,
          itemBuilder: (context, index) {
            final item = smart[index];
            final count = ref
                .watch(smartSongCountProvider(item.id))
                .valueOrNull;
            return ItemRowView(
              item: item,
              onTap: _onPlaylistTap,
              artwork: ref.watch(playlistCoversProvider).containsKey(item.id)
                  ? null
                  : ColoredBox(
                      color: p.surface,
                      child: Center(child: RondoMark(size: 28, color: p.text)),
                    ),
              subtitle: count == null ? '' : s.songCount(count),
              optionsBuilder: (context) =>
                  _optionsFor(context, item, ItemList.playlists),
            );
          },
        ),
      ),
    ];
  }
}

/// The row of tabs, which stays while the list scrolls under it.
class _TabsHeader extends SliverPersistentHeaderDelegate {
  const _TabsHeader({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get maxExtent => extent;

  @override
  double get minExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Center(child: child),
  );

  @override
  bool shouldRebuild(_TabsHeader oldDelegate) =>
      extent != oldDelegate.extent || child != oldDelegate.child;
}

/// A genre: its name large, how many albums, and the cover of one of them.
class _GenreRow extends ConsumerWidget {
  const _GenreRow({required this.genre, required this.onTap});

  final LibraryItem genre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final count = genre.albumCount;
    final cover = ref.watch(genreCoverProvider(genre.id)).valueOrNull;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.divider)),
          ),
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Text(
                  genre.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.heroTitle.copyWith(
                    fontSize: 26,
                    height: 1.2,
                    color: p.text,
                  ),
                ),
              ),
              if (count != null)
                Text(
                  '$count',
                  semanticsLabel: S.of(context).albumCount(count),
                  style: RondoText.body.copyWith(
                    fontSize: 15,
                    color: p.muted,
                  ),
                ),
              ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.square(
                    dimension: 52,
                    child: cover == null
                        ? GenreArt(name: genre.name)
                        : CoverArt(
                            size: 52,
                            radius: 8,
                            image: ref
                                .watch(imageServiceProvider)
                                .itemImage(cover),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
