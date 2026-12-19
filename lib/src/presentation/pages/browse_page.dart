import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';
import 'package:jplayer/src/presentation/widgets/search/search_history_sliver.dart';
import 'package:jplayer/src/presentation/widgets/search/search_scope_results_sliver.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

class BrowsePage extends ConsumerStatefulWidget {
  const BrowsePage({super.key});

  @override
  ConsumerState<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends ConsumerState<BrowsePage>
    with TickerProviderStateMixin {
  static const _searchDismissScrollDistance = 64.0;
  static const _searchFieldHeight = 44.0;
  static const _iconRowHeight = 48.0;
  static const _chipsRowHeight = 52.0;
  static const _sortRowHeight = 44.0;

  /// While searching, the bar holds only the field with 8 px above and
  /// below it, so the results start right under the field.
  static const _searchBarPadding = 8.0;
  late final ValueNotifier<ItemList> _currentView;
  late final Map<EntityFilter, bool> _availableFilters;
  late final ValueNotifier<Filter> _appliedFilter;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _artistScope = AnchoredDropdownController();
  final _searchOpened = ValueNotifier<bool>(false);
  final _searchQuery = ValueNotifier<String>('');
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _scrollController = ScrollController();
  final GlobalKey _listKey = GlobalKey();
  Timer? _searchDebounce;
  Timer? _letterDebounce;
  int _jumpSequence = 0;
  double _scrolledSinceSearchOpened = 0;

  late final AnimationController _searchAnimation = AnimationController(
    duration: const Duration(milliseconds: 260),
    vsync: this,
  );

  late final Animation<double> _searchExpansion = CurvedAnimation(
    parent: _searchAnimation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  late ThemeData _theme;
  late DeviceType _device;

  Map<ItemList, String> get _viewLabels => {
    ItemList.albums: 'Albums',
    ItemList.artists: 'Artists',
    ItemList.genres: 'Genres',
    ItemList.playlists: 'Playlists',
    ItemList.songs: 'Songs',
  };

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
        ItemList.albums => notifier.playAlbum(item),
        ItemList.artists => notifier.playArtist(item),
        ItemList.genres => notifier.playGenre(item),
        ItemList.playlists => notifier.playPlaylist(item),
        ItemList.songs => Future.value(SetPlaybackResult.busy),
      };
      if (result == SetPlaybackResult.empty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Nothing to play in "${item.name}"')),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start playing "${item.name}"')),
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

  void _onCreateNewPlaylist() => unawaited(
    showFormModal<void>(
      context,
      builder: (context) => CreatePlaylistForm(
        onCreated: () => ref.invalidate(playlistsProvider),
      ),
    ),
  );

  Future<void> _onDeletePlaylist(LibraryItem playlist) async {
    final shouldDelete = await showAppDialog<bool>(
      context,
      builder: (context) => AlertDialog.adaptive(
        title: Text.rich(
          TextSpan(
            text: 'Delete ',
            children: [
              TextSpan(
                text: '"${playlist.name}"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: '?'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(true),
            isDestructiveAction: true,
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if ((shouldDelete ?? false) && mounted) {
      await ref.read(mediaServerClientProvider).deletePlaylist(playlist.id);
      ref.invalidate(playlistsProvider);
    }
  }

  double get _navigationBarHeight => _device.isMobile
      ? _iconRowHeight + _chipsRowHeight + _sortRowHeight
      : 100;

  /// The bar's height right now: the full rows, shrinking to the search
  /// field as search opens.
  double get _barHeight => lerpDouble(
    _navigationBarHeight,
    _searchFieldHeight + 2 * _searchBarPadding,
    _searchExpansion.value.clamp(0.0, 1.0),
  )!;

  /// Space between the screen's edge and the content: 40 px on a tablet
  /// held sideways (`design/tablet/Browse.dc.html`).
  double get _edge => _device.isMobile
      ? 16
      : _device.isTabletLandscape
      ? 40
      : 30;

  double get _rowExtent => (_device.isMobile ? 46.0 : 56.0) + 16;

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && sequence == _jumpSequence) _scrollToIndex(index);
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
    final target = constraints.precedingScrollExtent + offset - _barHeight;
    _scrollController.jumpTo(
      target.clamp(0.0, _scrollController.position.maxScrollExtent),
    );
  }

  LibraryItem? _itemAt(ItemList view, PagedItems list, int index) {
    ref.read(itemListProvider(view).notifier).touchPage(index ~/ list.pageSize);
    return list.itemAt(index);
  }

  void _openSearch() {
    _searchOpened.value = true;
    _scrolledSinceSearchOpened = 0;
    _searchAnimation.forward().then((_) {
      if (mounted && _searchOpened.value) _searchFocusNode.requestFocus();
    });
  }

  void _closeSearch() {
    if (!_searchOpened.value) return;
    _searchDebounce?.cancel();
    _searchOpened.value = false;
    _searchQuery.value = '';
    _searchController.clear();
    _searchFocusNode.unfocus();
    ref.read(searchProvider.notifier).state = null;
    ref.read(searchScopeProvider.notifier).state = SearchScope.all;
    ref.read(searchFiltersProvider.notifier).state = const SearchFilters();
    _searchAnimation.reverse();
  }

  /// Runs [query] now, without the typing delay.
  void _runSearch(String query) {
    final trimmed = query.trim();
    _searchDebounce?.cancel();
    _searchQuery.value = trimmed;
    ref.read(searchProvider.notifier).state = trimmed;
    ref.read(searchHistoryProvider.notifier).addQuery(trimmed);
  }

  /// A recent search: tapping the row searches it, the arrow puts it in the
  /// field to keep typing.
  void _onRecentQueryPicked(String query, {required bool run}) {
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    if (run) {
      _searchFocusNode.unfocus();
      _runSearch(query);
    } else {
      _searchFocusNode.requestFocus();
      _onSearchChanged(query);
    }
  }

  void _onSearchChanged(String query) {
    _searchQuery.value = query.trim();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchProvider.notifier).state = query.trim();
    });
  }

  /// While searching, scrolling the history or results hides the keyboard
  /// (search stays open; Cancel or Back closes it).
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification ||
        notification.metrics.axis != Axis.vertical ||
        !_searchOpened.value ||
        !_searchFocusNode.hasFocus) {
      return false;
    }

    final delta = notification.scrollDelta ?? 0;
    if (delta == 0) return false;

    if (delta.isNegative != _scrolledSinceSearchOpened.isNegative) {
      _scrolledSinceSearchOpened = 0;
    }
    _scrolledSinceSearchOpened += delta;

    if (_scrolledSinceSearchOpened.abs() >= _searchDismissScrollDistance) {
      _scrolledSinceSearchOpened = 0;
      _searchFocusNode.unfocus();
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    final ItemList initialView =
        ref.read(browseViewRequestProvider) ??
        ref.read(defaultBrowseTabProvider);
    _currentView = ValueNotifier(initialView)
      ..addListener(() => _restoreSort(_currentView.value));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(browseViewRequestProvider.notifier).state = null;
      if (ref.read(filterProvider) == _savedSort(initialView)) return;
      _restoreSort(initialView);
    });
    _availableFilters = {
      for (final value in EntityFilter.values) value: false,
    };
    _appliedFilter = ValueNotifier(Filter(orderBy: EntityFilter.values.first))
      ..addListener(
        () => ref
            .read(filterProvider.notifier)
            .filter(
              field: _appliedFilter.value.orderBy,
              desc: _appliedFilter.value.desc,
            ),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      defaultBrowseTabProvider,
      (previous, next) => _currentView.value = next,
    );
    ref.listen(browseViewRequestProvider, (previous, next) {
      if (next == null) return;
      _currentView.value = next;
      ref.read(browseViewRequestProvider.notifier).state = null;
    });
    ref.listen(browseTabSelectedProvider, (previous, next) => _closeSearch());
    return ValueListenableBuilder(
      valueListenable: _searchOpened,
      builder: (context, searchOpened, child) => PopScope(
        canPop: !searchOpened,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _closeSearch();
        },
        child: child!,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        body: ValueListenableBuilder(
          valueListenable: _currentView,
          builder: (context, view, child) => ListenableBuilder(
            listenable: Listenable.merge([
              _searchQuery,
              _searchOpened,
              _searchExpansion,
            ]),
            builder: (context, child) => Consumer(
              builder: (context, ref, child) {
                final query = _searchQuery.value;
                // The A–Z ruler needs the full height; with the keyboard up
                // for search it has no room, so it hides while searching.
                final rulerVisible =
                    query.isEmpty &&
                    !_searchOpened.value &&
                    (ref
                            .watch(letterIndexAvailableProvider(view))
                            .valueOrNull ??
                        false);
                final reversed = ref.watch(
                  filterProvider.select((filter) => filter.desc),
                );
                return Stack(
                  children: [
                    _pageScaffold(rulerVisible: rulerVisible),
                    if (rulerVisible)
                      Positioned(
                        right: _device.isMobile ? 0 : 4,
                        top: MediaQuery.paddingOf(context).top + _barHeight + 8,
                        bottom: 8,
                        child: LetterRuler(
                          reversed: reversed,
                          haptics: _device.isMobile,
                          onLetterSelected: _onLetterSelected,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _pageScaffold({
    required bool rulerVisible,
  }) => NotificationListener<ScrollNotification>(
    onNotification: _onScrollNotification,
    child: ScrollablePageScaffold(
      controller: _scrollController,
      useGradientBackground: true,
      showScrollbar: !rulerVisible,
      navigationBar: PageNavigationBar(
        height: _barHeight,
        horizontalPadding: _edge,
        child: _navigationBarContent(),
      ),
      loadMoreData: () => _searchQuery.value.isNotEmpty
          ? Future<void>.value()
          : ref.read(itemListProvider(_currentView.value).notifier).loadMore(),
      contentPadding: EdgeInsets.only(
        left: _edge,
        right: _device.isMobile
            ? (rulerVisible ? 16 + LetterRuler.defaultWidth : 16)
            : (rulerVisible ? _edge + 8 : _edge),
        bottom: 30,
      ),
      slivers: [
        ListenableBuilder(
          listenable: Listenable.merge([_searchQuery, _searchOpened]),
          builder: (context, child) {
            final query = _searchQuery.value;
            if (query.isEmpty) {
              if (_searchOpened.value) {
                return SearchHistorySliver(
                  onQueryPicked: _onRecentQueryPicked,
                );
              }
              return SliverMainAxisGroup(
                slivers: [_smartPlaylists(), _libraryList()],
              );
            }

            return Consumer(
              builder: (context, ref, child) {
                final isPending =
                    query != (ref.watch(searchProvider)?.trim() ?? '');
                final category = ref.watch(searchScopeProvider).category;
                return SliverMainAxisGroup(
                  slivers: [
                    const SliverToBoxAdapter(child: SearchFilterBar()),
                    if (category == null)
                      SearchResultsSliver(isPending: isPending)
                    else
                      SearchScopeResultsSliver(
                        category: category,
                        isPending: isPending,
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    ),
  );

  Widget _smartPlaylists() => ValueListenableBuilder(
    valueListenable: _currentView,
    builder: (context, view, child) => Consumer(
      builder: (context, ref, child) {
        final smart = ref.watch(smartPlaylistItemsProvider);
        if (view != ItemList.playlists || smart.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ItemCarousel(
              title: 'Smart playlists',
              items: AsyncValue.data(smart),
              device: _device,
              onItemTap: _onPlaylistTap,
              onPlayPressed: (item) =>
                  _onPlaySetPressed(item, ItemList.playlists),
              optionsBuilder: (context, item) => contextMenuActions(
                context,
                ref,
                item,
                scope: ContextMenuScope.browse,
              ),
            ),
          ),
        );
      },
    ),
  );

  Future<void> _onCreateSmartPlaylist() async {
    final created = await showSmartPlaylistEditor(context);
    if (created == null || !mounted) return;
    _onPlaylistTap(created.item);
  }

  Widget _libraryList() => ValueListenableBuilder(
    valueListenable: _currentView,
    builder: (context, value, child) => Consumer(
      builder: (context, ref, child) {
        final provider = ref.watch(itemListProvider(value));
        return provider.when(
          data: (list) {
            if (value == ItemList.songs) {
              final currentSongId = ref.watch(
                barSongProvider.select((song) => song?.id),
              );
              return SliverFixedExtentList.builder(
                key: _listKey,
                itemExtent: _rowExtent,
                itemBuilder: (context, index) {
                  final song = _itemAt(value, list, index);
                  if (song == null) return SongRowShimmer(device: _device);
                  return SongRowView(
                    song: song,
                    isPlaying: currentSongId == song.id,
                    onTap: (song) => _onSongTap(song, list.items),
                    onLikePressed: _onLikePressed,
                    onRatingChanged: _onSongRated,
                    optionsBuilder: (context) => contextMenuActions(
                      context,
                      ref,
                      song,
                      scope: ContextMenuScope.browse,
                      onLike: _onLikePressed,
                    ),
                  );
                },
                itemCount: list.length,
              );
            }
            void onItemTap(LibraryItem item) => switch (value) {
              ItemList.albums => _onAlbumTap(item),
              ItemList.artists => _onArtistTap(item),
              ItemList.genres => _onGenreTap(item),
              ItemList.playlists => _onPlaylistTap(item),
              ItemList.songs => null,
            };
            List<ContextMenuAction> optionsFor(
              BuildContext context,
              LibraryItem item,
            ) => [
              if (value == ItemList.playlists)
                ContextMenuAction(
                  entry: ContextMenuEntry.deletePlaylist,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete playlist'),
                  run: () => _onDeletePlaylist(item),
                ),
              ...contextMenuActions(
                context,
                ref,
                item,
                scope: ContextMenuScope.browse,
                onLike: (item) => _onItemLikePressed(item, value),
              ),
            ];

            if (ref.watch(browseLayoutProvider) == BrowseLayout.rows) {
              return SliverFixedExtentList.builder(
                key: _listKey,
                itemExtent: _rowExtent,
                itemBuilder: (context, index) {
                  final item = _itemAt(value, list, index);
                  if (item == null) return SongRowShimmer(device: _device);
                  return ItemRowView(
                    item: item,
                    onTap: onItemTap,
                    onPlayPressed: (item) => _onPlaySetPressed(item, value),
                    optionsBuilder: (context) => optionsFor(context, item),
                  );
                },
                itemCount: list.length,
              );
            }

            return SliverGrid.builder(
              key: _listKey,
              gridDelegate: AlbumCardMetrics.gridDelegate(_device),
              itemBuilder: (context, index) {
                final item = _itemAt(value, list, index);
                if (item == null) {
                  return AlbumCardShimmer(
                    width: AlbumCardMetrics.width(_device),
                    device: _device,
                  );
                }
                return AlbumView(
                  album: item,
                  onTap: (item) => switch (value) {
                    ItemList.albums => _onAlbumTap(item),
                    ItemList.artists => _onArtistTap(item),
                    ItemList.genres => _onGenreTap(item),
                    ItemList.playlists => _onPlaylistTap(item),
                    ItemList.songs => null,
                  },
                  onPlayPressed: (value == ItemList.songs)
                      ? null
                      : (item) => _onPlaySetPressed(item, value),
                  optionsBuilder: (context) => optionsFor(context, item),
                );
              },
              itemCount: list.length,
            );
          },
          error: (error, stackTrace) => SliverToBoxAdapter(
            child: ref.watch(isOfflineProvider)
                ? OfflineNotice(
                    message:
                        "You're offline. Your library will be back "
                        'once the server is reachable.',
                    showDownloadsLink: true,
                  )
                : Text(error.toString()),
          ),
          loading: () =>
              (value == ItemList.songs ||
                  ref.watch(browseLayoutProvider) == BrowseLayout.rows)
              ? SliverToBoxAdapter(
                  child: SongRowsShimmer(device: _device, count: 8),
                )
              : AlbumCardsGridShimmer(device: _device),
        );
      },
    ),
  );

  @override
  void dispose() {
    _currentView.dispose();
    _appliedFilter.dispose();
    _searchDebounce?.cancel();
    _letterDebounce?.cancel();
    _scrollController.dispose();
    _searchAnimation.dispose();
    _searchOpened.dispose();
    _searchQuery.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Widget _pageViewToggle() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 6,
      children: [
        for (final value in ItemList.values)
          ValueListenableBuilder(
            valueListenable: _currentView,
            builder: (context, currentView, child) => value == ItemList.artists
                ? _artistsChip(isSelected: value == currentView)
                : _viewChip(
                    label: _viewLabels[value] ?? '???',
                    isSelected: value == currentView,
                    onPressed: () => _currentView.value = value,
                  ),
          ),
      ],
    ),
  );

  Widget _viewChip({
    required String label,
    required bool isSelected,
    required VoidCallback onPressed,
  }) => RondoChip(label: label, selected: isSelected, onTap: onPressed);

  Widget _artistsChip({required bool isSelected}) => Consumer(
    builder: (context, ref, child) {
      final supported = ref.watch(serverCapabilitiesProvider).artistScopes;
      if (supported.length < 2) {
        return _viewChip(
          label: _viewLabels[ItemList.artists] ?? '???',
          isSelected: isSelected,
          onPressed: () => _currentView.value = ItemList.artists,
        );
      }
      final scope = ref.watch(effectiveArtistScopeProvider);
      return AnchoredDropdown(
        controller: _artistScope,
        alignment: DropAlignment.anchorCenter,
        menuBuilder: (context) => _artistScopeMenu(supported, scope),
        child: RondoChip(
          label: _artistScopeLabel(scope),
          selected: isSelected,
          onTap: () => _currentView.value = ItemList.artists,
          onMenu: _artistScope.toggle,
        ),
      );
    },
  );

  Widget _artistScopeMenu(Set<ArtistScope> supported, ArtistScope selected) =>
      Consumer(
        builder: (context, ref, child) => Material(
          key: const Key('artist-scope-menu'),
          color: _theme.canvasColor,
          elevation: 8,
          borderRadius: BorderRadius.circular(6),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                for (final scope in ArtistScope.values)
                  if (supported.contains(scope))
                    InkWell(
                      mouseCursor: WidgetStateMouseCursor.clickable,
                      onTap: () {
                        ref
                            .read(appSettingsProvider.notifier)
                            .setValue(AppSetting.artistBrowseScope, scope.name);
                        _currentView.value = ItemList.artists;
                        _artistScope.close();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Text(
                          _artistScopeLabel(scope),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            color: scope == selected
                                ? _theme.colorScheme.primary
                                : _theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );

  String _artistScopeLabel(ArtistScope scope) => switch (scope) {
    ArtistScope.albumArtists => 'Album Artists',
    ArtistScope.allArtists => 'Artists',
  };

  Filter _savedSort(ItemList view) {
    final saved = ref.read(browseSortProvider(view));
    final offered = view.sortOptions(
      albumRatingSort: ref.read(serverCapabilitiesProvider).albumRatingSort,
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

  void _applyProviderFilter(EntityFilter? value) {
    if (value == null) return;
    final next = ref.read(filterProvider).select(value);
    ref
        .read(filterProvider.notifier)
        .filter(field: next.orderBy, desc: next.desc);
    final serverId = ref.read(currentServerIdProvider);
    if (serverId == null) return;
    ref
        .read(appSettingsProvider.notifier)
        .setBrowseSort(serverId, _currentView.value, next);
  }

  Widget _filterButton() => ValueListenableBuilder(
    valueListenable: _currentView,
    builder: (context, view, child) => Consumer(
      builder: (context, ref, child) {
        final filter = ref.watch(filterProvider);
        final albumRatingSort = ref.watch(
          serverCapabilitiesProvider.select((c) => c.albumRatingSort),
        );
        return AppDropdown<EntityFilter>(
          icon: Icons.sort,
          value: filter.orderBy,
          onChanged: _applyProviderFilter,
          entries: [
            for (final value in view.sortOptions(
              albumRatingSort: albumRatingSort,
            ))
              AppDropdownEntry(
                value: value,
                label: value.label,
                trailingBuilder: (color) => Icon(
                  filter.desc ? Icons.arrow_upward : Icons.arrow_downward,
                  color: color,
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _layoutButton() => ValueListenableBuilder(
    valueListenable: _currentView,
    builder: (context, currentView, child) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 100),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: child,
      ),
      child: currentView == ItemList.songs
          ? const SizedBox.shrink()
          : _layoutDropdown(),
    ),
  );

  Widget _layoutDropdown() => Consumer(
    builder: (context, ref, child) {
      final layout = ref.watch(browseLayoutProvider);
      return AppDropdown<BrowseLayout>(
        icon: _layoutIcon(layout),
        value: layout,
        onChanged: (value) => ref
            .read(appSettingsProvider.notifier)
            .setValue(AppSetting.browseLayout, value.name),
        entries: [
          for (final value in BrowseLayout.values)
            AppDropdownEntry(
              value: value,
              label: _layoutLabel(value),
              leadingBuilder: (color) =>
                  Icon(_layoutIcon(value), size: 18, color: color),
            ),
        ],
      );
    },
  );

  IconData _layoutIcon(BrowseLayout layout) => switch (layout) {
    BrowseLayout.cards => Icons.grid_view,
    BrowseLayout.rows => Icons.view_list,
  };

  String _layoutLabel(BrowseLayout layout) => switch (layout) {
    BrowseLayout.cards => 'Cards',
    BrowseLayout.rows => 'Rows',
  };

  Widget _navigationBarContent() => LayoutBuilder(
    builder: (context, constraints) {
      return AnimatedBuilder(
        animation: _searchExpansion,
        builder: (context, child) {
          final progress = _searchExpansion.value.clamp(0.0, 1.0);
          return Stack(
            children: [
              if (progress < 1)
                // The rows keep their full height and are clipped while
                // the bar shrinks around them.
                Positioned.fill(
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: _navigationBarHeight,
                      maxHeight: _navigationBarHeight,
                      child: IgnorePointer(
                        ignoring: progress > 0,
                        child: Opacity(
                          opacity: 1 - progress,
                          child: _device.isMobile
                              ? _mobileBarRows()
                              : _desktopBarRow(),
                        ),
                      ),
                    ),
                  ),
                ),
              if (progress > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  top: _searchBarPadding,
                  height: _searchFieldHeight,
                  child: Opacity(opacity: progress, child: _searchBar()),
                ),
            ],
          );
        },
      );
    },
  );

  Widget _desktopBarRow() => Row(
    children: [
      Expanded(child: _pageViewToggle()),
      _addButton(),
      _searchButton(),
      _layoutButton(),
      _filterButton(),
      const SizedBox(width: 12),
      LibrarySelectorButton(size: _device.isMobile ? 32 : 40),
    ],
  );

  Widget _mobileBarRows() => Column(
    children: [
      SizedBox(
        height: _iconRowHeight,
        child: Row(
          children: [
            const Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: LibrarySelectorButton(
                  size: 32,
                  showName: true,
                  asTitle: true,
                  maxNameWidth: 240,
                ),
              ),
            ),
            _addButton(),
            _searchButton(),
          ],
        ),
      ),
      SizedBox(
        height: _chipsRowHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: _pageViewToggle(),
        ),
      ),
      SizedBox(
        height: _sortRowHeight,
        child: Row(
          children: [
            _sortLabelButton(),
            const Spacer(),
            _layoutButton(),
          ],
        ),
      ),
    ],
  );

  /// `ice-B-Albums`: the current sort as a muted 12/700 label.
  Widget _sortLabelButton() => ValueListenableBuilder(
    valueListenable: _currentView,
    builder: (context, view, child) => Consumer(
      builder: (context, ref, child) {
        final p = AppPalette.from(context);
        final filter = ref.watch(filterProvider);
        final albumRatingSort = ref.watch(
          serverCapabilitiesProvider.select((c) => c.albumRatingSort),
        );
        return AppDropdown<EntityFilter>(
          buttonBuilder: (_) => Tooltip(
            message: 'Sort',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RondoIcon(RondoIcons.sort, size: 16, color: p.muted),
                  const SizedBox(width: 6),
                  Text(
                    filter.orderBy.label,
                    style: RondoText.label.copyWith(color: p.muted),
                  ),
                ],
              ),
            ),
          ),
          value: filter.orderBy,
          onChanged: _applyProviderFilter,
          entries: [
            for (final value in view.sortOptions(
              albumRatingSort: albumRatingSort,
            ))
              AppDropdownEntry(
                value: value,
                label: value.label,
                trailingBuilder: (color) => Icon(
                  filter.desc ? Icons.arrow_upward : Icons.arrow_downward,
                  color: color,
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _searchButton() => IconButton(
    onPressed: _openSearch,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    padding: EdgeInsets.zero,
    tooltip: 'Search',
    icon: RondoIcon(
      RondoIcons.search,
      size: 22,
      color: AppPalette.from(context).text,
    ),
  );

  /// `ice-B-SearchField`: a 44 px raised field with 12 px corners, then a
  /// 44 px cancel button. No clipping, so the focus border stays whole.
  Widget _searchBar() {
    final p = AppPalette.from(context);
    const radius = BorderRadius.all(Radius.circular(12));
    OutlineInputBorder border(Color? color) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: color == null
          ? BorderSide.none
          : BorderSide(color: color, width: 1.5),
    );
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: _onSearchChanged,
            onSubmitted: _runSearch,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.search,
            style: RondoText.input.copyWith(color: p.text),
            decoration: InputDecoration(
              filled: true,
              fillColor: p.raised,
              isDense: true,
              constraints: const BoxConstraints(minHeight: _searchFieldHeight),
              contentPadding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 14, right: 10),
                child: RondoIcon(RondoIcons.search, size: 18, color: p.muted),
              ),
              prefixIconConstraints: const BoxConstraints(),
              border: border(null),
              enabledBorder: border(null),
              focusedBorder: border(p.accent),
              hintText: 'Search',
            ),
          ),
        ),
        IconButton(
          tooltip: 'Cancel search',
          onPressed: _closeSearch,
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
          icon: RondoIcon(RondoIcons.close, size: 20, color: p.muted),
        ),
      ],
    );
  }

  Widget _addButton() => ValueListenableBuilder(
    valueListenable: _currentView,
    builder: (context, currentView, child) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 100),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: child,
      ),
      child: switch (currentView) {
        ItemList.playlists => AppDropdown<bool>(
          icon: Icons.add,
          iconSize: 24,
          value: null,
          onChanged: (smart) => smart
              ? unawaited(_onCreateSmartPlaylist())
              : _onCreateNewPlaylist(),
          entries: const [
            AppDropdownEntry(value: false, label: 'New playlist'),
            AppDropdownEntry(value: true, label: 'New smart playlist'),
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    ),
  );
}
