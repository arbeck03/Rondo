import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/album_card_metrics.dart';
import 'package:jplayer/src/presentation/widgets/album_view.dart';
import 'package:jplayer/src/presentation/widgets/artist_avatar_card.dart';
import 'package:jplayer/src/presentation/widgets/catalog_album_card.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/horizontal_scroll_region.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';
import 'package:jplayer/src/presentation/widgets/search_songs_sliver.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/similar_artists_row.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class SearchResultsSliver extends ConsumerWidget {
  const SearchResultsSliver({this.isPending = false, super.key});

  final bool isPending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));

    if (ref.watch(isOfflineProvider)) {
      return const SliverToBoxAdapter(
        child: OfflineNotice(
          message: "You're offline, so search needs a connection.",
          showDownloadsLink: true,
        ),
      );
    }

    final filters = ref.watch(searchFiltersProvider);
    final filtering = filters.isActive;
    final sections = {
      for (final category in searchCategories)
        if (filters.allows(category))
          category: ref.watch(filteredSearchItemsProvider(category)),
    };
    final soundMatches = filtering
        ? const AsyncValue<List<LibraryItem>>.data([])
        : ref.watch(soundSearchProvider);
    final soundItems = soundMatches.valueOrNull ?? const <LibraryItem>[];
    final localArtists =
        sections[ItemList.artists]?.valueOrNull?.shown ?? const <LibraryItem>[];
    final catalogArtists = filtering
        ? const AsyncValue<List<SimilarArtist>>.data([])
        : ref
              .watch(catalogArtistSearchProvider)
              .whenData(
                (found) => catalogArtistsOutsideLibrary(found, localArtists),
              );
    final localAlbums =
        sections[ItemList.albums]?.valueOrNull?.shown ?? const <LibraryItem>[];
    final catalogAlbums = filtering
        ? const AsyncValue<List<CatalogAlbum>>.data([])
        : ref
              .watch(catalogAlbumSearchProvider)
              .whenData(
                (found) => catalogAlbumsOutsideLibrary(found, localAlbums),
              );
    final hasItems =
        soundItems.isNotEmpty ||
        (catalogArtists.valueOrNull?.isNotEmpty ?? false) ||
        (catalogAlbums.valueOrNull?.isNotEmpty ?? false) ||
        sections.values.any(
          (section) => section.valueOrNull?.shown.isNotEmpty ?? false,
        );

    if (!hasItems) {
      final isSearching =
          isPending ||
          soundMatches.isLoading ||
          catalogArtists.isLoading ||
          catalogAlbums.isLoading ||
          sections.values.any((section) => section.isLoading);
      if (isSearching) {
        return SliverToBoxAdapter(child: SectionsShimmer(device: device));
      }

      final hasError = sections.values.any((section) => section.hasError);
      return SliverToBoxAdapter(
        child: Column(
          children: [
            SizedBox(
              height: filtering ? 240 : 320,
              child: StateMessage(
                icon: RondoIcons.search,
                title: hasError
                    ? 'Search failed'
                    : filtering
                    ? 'Nothing matches these filters'
                    : 'Nothing found',
                message: hasError
                    ? 'Check the connection and try again.'
                    : filtering
                    ? 'Turn a filter off to see more.'
                    : 'Try another spelling, or a shorter word.',
                isError: hasError,
              ),
            ),
            const SearchHiddenNotice(),
          ],
        ),
      );
    }

    // The kind of result most likely wanted comes first: for a favourite
    // artist's name the artist, then their songs; for a song title, songs.
    final ranker = ref.watch(searchRankerProvider);
    final ranked = {
      for (final MapEntry(key: category, value: section) in sections.entries)
        category: section.valueOrNull?.ranked ?? const <RankedItem>[],
    };
    final order = ranker.orderSections(ranked);
    final bestSection = order.isEmpty
        ? 0.0
        : ranker.sectionScore(order.first, ranked[order.first]!);
    // Songs that sound like the words lead only when nothing is named so.
    final soundFirst = bestSection < 0.5;

    List<Widget> categorySlivers(ItemList category) => [
      ..._section(
        context: context,
        ref: ref,
        device: device,
        category: category,
        items: sections[category]?.valueOrNull?.shown ?? const [],
      ),
      if (category == ItemList.albums)
        ..._catalogAlbumsSection(context, ref, device, catalogAlbums),
      if (category == ItemList.artists)
        _catalogArtistsSection(ref, device, catalogArtists),
    ];

    // A tablet held sideways (`design/tablet/Search.dc.html`): mixes, albums
    // and playlists on the left; songs and artists on the right.
    if (device.isTabletLandscape) {
      bool onRight(ItemList category) =>
          category == ItemList.songs || category == ItemList.artists;
      return SliverMainAxisGroup(
        slivers: [
          SliverCrossAxisGroup(
            slivers: [
              SliverCrossAxisExpanded(
                flex: 1,
                sliver: SliverMainAxisGroup(
                  slivers: [
                    ..._soundMixSection(context, ref, device, soundItems),
                    for (final category in order)
                      if (!onRight(category)) ...categorySlivers(category),
                  ],
                ),
              ),
              const SliverConstrainedCrossAxis(
                maxExtent: 40,
                sliver: SliverToBoxAdapter(child: SizedBox.shrink()),
              ),
              SliverCrossAxisExpanded(
                flex: 1,
                sliver: SliverMainAxisGroup(
                  slivers: [
                    for (final category in order)
                      if (onRight(category)) ...categorySlivers(category),
                  ],
                ),
              ),
            ],
          ),
          const SliverToBoxAdapter(child: SearchHiddenNotice()),
        ],
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        if (soundFirst) ..._soundMixSection(context, ref, device, soundItems),
        for (final category in order) ...[
          ..._section(
            context: context,
            ref: ref,
            device: device,
            category: category,
            items: sections[category]?.valueOrNull?.shown ?? const [],
          ),
          if (category == ItemList.albums)
            ..._catalogAlbumsSection(context, ref, device, catalogAlbums),
          if (category == ItemList.artists)
            _catalogArtistsSection(ref, device, catalogArtists),
        ],
        if (!soundFirst) ..._soundMixSection(context, ref, device, soundItems),
        const SliverToBoxAdapter(child: SearchHiddenNotice()),
      ],
    );
  }

  Widget _catalogArtistsSection(
    WidgetRef ref,
    DeviceType device,
    AsyncValue<List<SimilarArtist>> artists,
  ) {
    if (ref.watch(catalogSourcesProvider).isEmpty ||
        ref.watch(searchFiltersProvider).isActive) {
      return const SliverToBoxAdapter();
    }
    return SliverToBoxAdapter(
      child: SimilarArtistsRow(
        artists: artists,
        device: device,
        title: "Artists you don't track",
        titleFontSize: 18,
        showPlaceholder: true,
      ),
    );
  }

  List<Widget> _catalogAlbumsSection(
    BuildContext context,
    WidgetRef ref,
    DeviceType device,
    AsyncValue<List<CatalogAlbum>> found,
  ) {
    final albums = found.valueOrNull ?? const <CatalogAlbum>[];
    if (albums.isEmpty || ref.watch(catalogSourcesProvider).isEmpty) {
      return const [];
    }
    final cardWidth = AlbumCardMetrics.width(device);
    final spacing = AlbumCardMetrics.crossAxisSpacing(device);
    return [
      const SliverToBoxAdapter(
        child: SectionHeader("Albums you don't have", horizontalPadding: 0),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: AlbumCardMetrics.height(cardWidth),
          child: HorizontalScrollRegion(
            controlsHeight: cardWidth,
            builder: (context, controller) => ListView.separated(
              controller: controller,
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: EdgeInsets.zero,
              itemCount: albums.length,
              separatorBuilder: (context, index) => SizedBox(width: spacing),
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: CatalogAlbumCard(
                  album: albums[index],
                  subtitle: albums[index].artistName,
                  showSource: true,
                  onTap: () => context.pushNamed(
                    branchAwareName(context, Routes.catalogAlbum),
                    extra: {'album': albums[index]},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(height: device.isMobile ? 16 : 24),
      ),
    ];
  }

  List<Widget> _soundMixSection(
    BuildContext context,
    WidgetRef ref,
    DeviceType device,
    List<LibraryItem> songs,
  ) {
    if (songs.isEmpty) return const [];

    final query = ref.watch(searchProvider)?.trim() ?? '';
    final seed = soundMixSeed(query);
    final mixItem = seed.copyWith(name: '${seed.name} Mix');
    final imageService = ref.read(imageServiceProvider);
    final cardWidth = AlbumCardMetrics.width(device);

    InstantMix? register() => ref.read(soundSearchProvider.notifier).mix();

    return [
      _header(
        context,
        ItemList.songs,
        label: soundSearchLabel,
        showChevron: false,
      ),
      SliverToBoxAdapter(
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: cardWidth,
            height: AlbumCardMetrics.height(cardWidth),
            child: AlbumView(
              album: mixItem,
              showArtist: false,
              showDownloadBadge: false,
              subtitle: '${songs.length} songs',
              coverOverride: CoverMosaic(
                images: [
                  for (final song in songs.take(4))
                    imageService.itemImage(song),
                ],
              ),
              onTap: (_) {
                final mix = register();
                if (mix == null) return;
                context.pushNamed(
                  branchAwareName(context, Routes.instantMix),
                  extra: {'mix': mix.item},
                );
              },
              onPlayPressed: (_) async {
                final mix = register();
                if (mix == null) return;
                await ref
                    .read(setPlaybackProvider.notifier)
                    .playInstantMix(mix);
              },
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(height: device.isMobile ? 16 : 24),
      ),
    ];
  }

  List<Widget> _section({
    required BuildContext context,
    required WidgetRef ref,
    required DeviceType device,
    required ItemList category,
    required List<LibraryItem> items,
  }) {
    if (items.isEmpty) return const [];

    final isSongs = category == ItemList.songs;
    final songsLimit = searchSongsPreviewLimit(isMobile: device.isMobile);
    final hasMore = !isSongs || items.length > songsLimit;

    return [
      _header(context, category, showChevron: hasMore),
      if (isSongs)
        SearchSongsSliver(songs: items, limit: songsLimit)
      else
        _cardsRow(context, ref, device, category, items),
      SliverToBoxAdapter(
        child: SizedBox(height: device.isMobile ? 16 : 24),
      ),
    ];
  }

  /// See all opens the category's tab, which keeps the filters.
  void _showScope(BuildContext context, ItemList category) {
    final scope = SearchScope.values.firstWhere(
      (value) => value.category == category,
      orElse: () => SearchScope.all,
    );
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(searchScopeProvider.notifier).state = scope;
    final controller = PrimaryScrollController.maybeOf(context);
    if (controller != null && controller.hasClients) {
      controller.jumpTo(0);
    }
  }

  Widget _header(
    BuildContext context,
    ItemList category, {
    required bool showChevron,
    String? label,
  }) => SliverToBoxAdapter(
    child: SectionHeader(
      label ?? searchCategoryLabel(category),
      horizontalPadding: 0,
      actionLabel: showChevron ? S.of(context).seeAll : null,
      onAction: showChevron ? () => _showScope(context, category) : null,
    ),
  );

  Widget _cardsRow(
    BuildContext context,
    WidgetRef ref,
    DeviceType device,
    ItemList category,
    List<LibraryItem> items,
  ) {
    if (category == ItemList.artists) {
      return _artistsRow(context, ref, device, items);
    }

    final cardWidth = AlbumCardMetrics.width(device);
    final spacing = AlbumCardMetrics.crossAxisSpacing(device);

    return SliverToBoxAdapter(
      child: SizedBox(
        height: AlbumCardMetrics.height(cardWidth),
        child: HorizontalScrollRegion(
          controlsHeight: cardWidth,
          builder: (context, controller) => ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: items.length,
            separatorBuilder: (context, index) => SizedBox(width: spacing),
            itemBuilder: (context, index) => SizedBox(
              width: cardWidth,
              child: AlbumView(
                album: items[index],
                showArtist: false,
                onTap: (item) => openSearchResult(context, ref, category, item),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _artistsRow(
    BuildContext context,
    WidgetRef ref,
    DeviceType device,
    List<LibraryItem> items,
  ) {
    final size = ArtistAvatarCard.avatarSize(device);
    final spacing = AlbumCardMetrics.carouselSpacing(device);
    final imageService = ref.read(imageServiceProvider);

    return SliverToBoxAdapter(
      child: SizedBox(
        height: ArtistAvatarCard.cardHeight(size),
        child: HorizontalScrollRegion(
          controlsHeight: size,
          builder: (context, controller) => ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: EdgeInsets.zero,
            itemCount: items.length,
            separatorBuilder: (context, index) => SizedBox(width: spacing),
            itemBuilder: (context, index) {
              final item = items[index];
              return ArtistAvatarCard(
                name: item.name,
                size: size,
                image: imageService.itemImage(item),
                onTap: () =>
                    openSearchResult(context, ref, ItemList.artists, item),
              );
            },
          ),
        ),
      ),
    );
  }
}
