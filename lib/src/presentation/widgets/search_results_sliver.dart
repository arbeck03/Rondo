import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/catalog_actions.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/item_row_view.dart';
import 'package:jplayer/src/presentation/widgets/load_trouble.dart';
import 'package:jplayer/src/presentation/widgets/search/lyrics_results.dart';
import 'package:jplayer/src/presentation/widgets/search/outside_library.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';
import 'package:jplayer/src/presentation/widgets/search_songs_sliver.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Everything found (board `Results`): the best match large, songs, the other
/// kinds, lines of lyrics, then what the library lacks. With nothing in the
/// library it says so (`NoResults`).
class SearchResultsSliver extends ConsumerStatefulWidget {
  const SearchResultsSliver({this.isPending = false, super.key});

  final bool isPending;

  static const _songsShown = 4;
  static const _othersShown = 3;

  @override
  ConsumerState<SearchResultsSliver> createState() =>
      _SearchResultsSliverState();
}

class _SearchResultsSliverState extends ConsumerState<SearchResultsSliver> {
  String? _settledQuery;

  void _markSettled(String query) {
    if (_settledQuery == query) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _settledQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    final filters = ref.watch(searchFiltersProvider);
    final filtering = filters.isActive;
    final lyricsSearch = filtering
        ? const AsyncValue<List<LyricsMatch>>.data([])
        : ref.watch(lyricsSearchProvider);
    final lyrics = lyricsSearch.valueOrNull ?? const <LyricsMatch>[];

    if (ref.watch(isOfflineProvider)) {
      return SliverMainAxisGroup(
        slivers: [
          if (lyrics.isNotEmpty)
            SliverToBoxAdapter(child: _lyrics(context, ref, lyrics)),
          SliverToBoxAdapter(
            child: LoadTrouble(edge: 20),
          ),
        ],
      );
    }

    final sections = {
      for (final category in searchCategories)
        if (filters.allows(category))
          category: ref.watch(filteredSearchItemsProvider(category)),
    };
    final sound = filtering
        ? const AsyncValue<List<LibraryItem>>.data([])
        : ref.watch(soundSearchProvider);
    final soundSongs = sound.valueOrNull ?? const <LibraryItem>[];
    final foundArtists = filtering
        ? const AsyncValue<List<CatalogArtist>>.data([])
        : ref.watch(catalogArtistSearchProvider);
    final foundAlbums = filtering
        ? const AsyncValue<List<CatalogAlbum>>.data([])
        : ref.watch(catalogAlbumSearchProvider);
    List<LibraryItem> shown(ItemList category) =>
        sections[category]?.valueOrNull?.shown ?? const [];
    final query = ref.watch(searchProvider)?.trim() ?? '';
    final outside = outsideItems(
      query,
      [
        for (final found in catalogArtistsOutsideLibrary(
          foundArtists.valueOrNull ?? const [],
          shown(ItemList.artists),
        ))
          found.artist,
      ],
      catalogAlbumsOutsideLibrary(
        foundAlbums.valueOrNull ?? const [],
        shown(ItemList.albums),
      ),
    );
    final inLibrary =
        lyrics.isNotEmpty ||
        soundSongs.isNotEmpty ||
        sections.values.any(
          (section) => section.valueOrNull?.shown.isNotEmpty ?? false,
        );

    if (!inLibrary) {
      final librarySearching =
          widget.isPending ||
          sound.isLoading ||
          lyricsSearch.isLoading ||
          sections.values.any((section) => section.isLoading);
      if (librarySearching ||
          (outside.isEmpty &&
              (foundArtists.isLoading || foundAlbums.isLoading))) {
        _settledQuery = null;
        return SliverToBoxAdapter(child: SectionsShimmer(device: device));
      }
      if (sections.values.any((section) => section.hasError)) {
        return SliverToBoxAdapter(
          child: SizedBox(
            height: 320,
            child: StateMessage(
              horizontalPadding: 0,
              icon: RondoIcons.search,
              title: s.searchFailed,
              message: s.checkConnection,
              isError: true,
              actionLabel: s.tryAgain,
              onAction: () => ref.invalidate(searchItemsProvider),
            ),
          ),
        );
      }
      if (filtering) {
        return const SliverToBoxAdapter(
          child: Column(
            children: [
              SizedBox(
                height: 240,
                child: StateMessage(
                  horizontalPadding: 0,
                  icon: RondoIcons.search,
                  title: 'Nothing matches these filters',
                  message: 'Turn a filter off to see more.',
                ),
              ),
              SearchHiddenNotice(),
            ],
          ),
        );
      }
      return SliverToBoxAdapter(
        child: NothingInLibrary(query: query, outside: outside),
      );
    }

    final animateLate = _settledQuery == query;
    _markSettled(query);

    final ranker = ref.watch(searchRankerProvider);
    final ranked = {
      for (final MapEntry(key: category, value: section) in sections.entries)
        category: section.valueOrNull?.ranked ?? const <RankedItem>[],
    };
    // The kind most likely wanted comes first, and its first item is the
    // best match. When the library has no matching artist of its own (e.g.
    // only a featuring track) but the catalogue does, feature that artist as
    // the hero card at the top just like a library artist.
    final order = [
      for (final category in ranker.orderSections(ranked))
        if (shown(category).isNotEmpty) category,
    ];
    final queryKey = searchKey(query);
    final hasLibraryArtistMatch = shown(ItemList.artists).any(
      (artist) => nameMatch(queryKey, artist.name) >= 0.65,
    );
    final topOutsideArtist = outside.firstOrNull?.artist;
    final outsideHero =
        !hasLibraryArtistMatch &&
            topOutsideArtist != null &&
            nameMatch(queryKey, topOutsideArtist.name) >= 0.65
        ? topOutsideArtist
        : null;
    final best = outsideHero != null || order.isEmpty
        ? null
        : shown(order.first).first;
    final outsideShown = outsideHero == null
        ? outside
        : [
            for (final item in outside)
              if (item.artist?.key != outsideHero.key) item,
          ];
    List<LibraryItem> rest(ItemList category) => [
      for (final item in shown(category))
        if (item.id != best?.id || item.kind != best?.kind) item,
    ];

    final Widget? topChild = outsideHero != null
        ? CatalogBestArtist(
            key: ValueKey('hero:catalog:${outsideHero.key}'),
            artist: outsideHero,
          )
        : best == null
        ? null
        : BestMatch(
            key: ValueKey('hero:${best.kind.name}:${best.id}'),
            item: best,
            category: order.first,
            songs: shown(ItemList.songs),
          );
    final topSliver = SliverToBoxAdapter(
      child: SmoothSlot(
        key: ValueKey('search-hero:$query'),
        child: topChild,
      ),
    );

    final wide = device.isTabletLandscape;
    final songs = rest(ItemList.songs);
    final songsLimit = wide ? 8 : SearchResultsSliver._songsShown;
    final songsSliver = SliverToBoxAdapter(
      child: SmoothSlot(
        key: ValueKey('search-songs:$query'),
        child: songs.isEmpty
            ? null
            : Column(
                key: const ValueKey('songs-block'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SearchSongsSliver(
                    songs: songs,
                    queue: songs,
                    limit: songsLimit,
                    asColumn: true,
                  ),
                  if (songs.length > songsLimit)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextAction(
                        label: s.allSongsCount(shown(ItemList.songs).length),
                        padding: 0,
                        onPressed: () =>
                            _showScope(context, ref, ItemList.songs),
                      ),
                    ),
                ],
              ),
      ),
    );

    Widget? otherSection(ItemList category) {
      final items = rest(category);
      if (items.isEmpty) return null;
      return SliverToBoxAdapter(
        key: ValueKey('search-cat:$query:${category.name}'),
        child: SmoothSlot(
          animateOnMount: animateLate,
          crossfade: animateLate,
          child: _section(context, ref, category, items),
        ),
      );
    }

    final kinds = [
      for (final category in order)
        if (category != ItemList.songs) category,
    ];
    final lyricsSliver = SliverToBoxAdapter(
      child: SmoothSlot(
        key: ValueKey('search-lyrics:$query'),
        child: lyrics.isEmpty ? null : _lyrics(context, ref, lyrics),
      ),
    );
    final outsideSliver = SliverToBoxAdapter(
      child: SmoothSlot(
        key: ValueKey('search-outside:$query'),
        child: outsideShown.isEmpty
            ? null
            : OutsideLibrary(
                key: const ValueKey('outside-block'),
                title: s.notInYourLibrary,
                items: outsideShown,
              ),
      ),
    );
    final soundSliver = SliverToBoxAdapter(
      child: SmoothSlot(
        key: ValueKey('search-sound:$query'),
        child: _sound(context, ref, soundSongs, query),
      ),
    );

    if (wide) {
      return SliverMainAxisGroup(
        slivers: [
          SliverCrossAxisGroup(
            slivers: [
              SliverCrossAxisExpanded(
                flex: 1,
                sliver: SliverMainAxisGroup(
                  slivers: [
                    topSliver,
                    for (final category in kinds) ?otherSection(category),
                    soundSliver,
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
                    const SliverToBoxAdapter(child: SizedBox(height: 14)),
                    songsSliver,
                    lyricsSliver,
                    outsideSliver,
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
        topSliver,
        songsSliver,
        for (final category in kinds) ?otherSection(category),
        lyricsSliver,
        soundSliver,
        outsideSliver,
        const SliverToBoxAdapter(child: SearchHiddenNotice()),
      ],
    );
  }

  /// Opens the kind's own tab, which keeps the filters.
  void _showScope(BuildContext context, WidgetRef ref, ItemList category) {
    ref.read(searchScopeProvider.notifier).state = SearchScope.values
        .firstWhere((value) => value.category == category);
    Scrollable.maybeOf(context)?.position.jumpTo(0);
  }

  Widget _section(
    BuildContext context,
    WidgetRef ref,
    ItemList category,
    List<LibraryItem> items,
  ) {
    final more = items.length > SearchResultsSliver._othersShown;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          searchCategoryLabel(category),
          horizontalPadding: 0,
          actionLabel: more ? S.of(context).seeAll : null,
          onAction: more ? () => _showScope(context, ref, category) : null,
        ),
        for (final item in items.take(SearchResultsSliver._othersShown))
          SearchItemRow(item: item, category: category),
      ],
    );
  }

  Widget _lyrics(
    BuildContext context,
    WidgetRef ref,
    List<LyricsMatch> found,
  ) {
    final s = S.of(context);
    final more = found.length > SearchResultsSliver._othersShown;
    return Column(
      key: const ValueKey('lyrics-block'),
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeader(
          s.inTheLyrics,
          horizontalPadding: 0,
          actionLabel: more ? s.seeAll : null,
          onAction: more
              ? () => ref.read(searchScopeProvider.notifier).state =
                    SearchScope.lyrics
              : null,
        ),
        for (final match in found.take(SearchResultsSliver._othersShown))
          LyricsMatchRow(match: match),
      ],
    );
  }

  /// Songs that sound like the words, on servers that can tell, as a mix.
  Widget? _sound(
    BuildContext context,
    WidgetRef ref,
    List<LibraryItem> songs,
    String query,
  ) {
    if (songs.isEmpty) return null;
    final s = S.of(context);
    final images = ref.read(imageServiceProvider);
    InstantMix? register() => ref.read(soundSearchProvider.notifier).mix();
    return Padding(
      key: const ValueKey('sound-block'),
      padding: const EdgeInsets.only(top: 18),
      child: ListRow(
        title: s.soundsLike(query),
        subtitle: s.songCount(songs.length),
        horizontalPadding: 0,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox.square(
            dimension: 46,
            child: CoverMosaic(
              images: [
                for (final song in songs.take(4)) images.itemImage(song),
              ],
            ),
          ),
        ),
        trailing: RondoIconButton(
          icon: RondoIcons.play,
          label: s.playNamed(s.soundsLike(query)),
          color: AppPalette.from(context).text,
          onPressed: () {
            final mix = register();
            if (mix == null) return;
            unawaited(
              ref.read(setPlaybackProvider.notifier).playInstantMix(mix),
            );
          },
        ),
        onTap: () {
          final mix = register();
          if (mix == null) return;
          unawaited(
            context.pushNamed(
              branchAwareName(context, Routes.instantMix),
              extra: {'mix': mix.item},
            ),
          );
        },
      ),
    );
  }
}

/// What a result is, for the line under its name: "Album, Marlow Vance, 2019".
String searchItemLine(S s, LibraryItem item, {bool kind = true}) {
  final artist = item.albumArtist ?? item.artistLabel;
  return [
    if (kind)
      switch (item.kind) {
        ItemKind.album => s.kindAlbum,
        ItemKind.artist => s.kindArtist,
        ItemKind.playlist => s.kindPlaylist,
        _ => s.kindSong,
      },
    if (item.kind == ItemKind.album || item.kind == ItemKind.song) ...[
      if (artist.isNotEmpty) artist,
      if (item.productionYear case final year? when year > 0) '$year',
    ],
    if (item.kind == ItemKind.playlist)
      if (item.songCount case final count? when count > 0) s.songCount(count),
  ].join(', ');
}

/// An album, artist or playlist found, as a row.
class SearchItemRow extends ConsumerWidget {
  const SearchItemRow({required this.item, required this.category, super.key});

  final LibraryItem item;
  final ItemList category;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ItemRowView(
    item: item,
    edgePadding: 0,
    subtitle: searchItemLine(S.of(context), item, kind: false),
    onTap: (item) => openSearchResult(context, ref, category, item),
    optionsBuilder: (context) => contextMenuActions(
      context,
      ref,
      item,
      scope: ContextMenuScope.browse,
    ),
  );
}

/// The result most likely wanted, large, with a play button.
class BestMatch extends ConsumerWidget {
  const BestMatch({
    required this.item,
    required this.category,
    required this.songs,
    super.key,
  });

  final LibraryItem item;
  final ItemList category;

  /// The songs found, which play on after a song.
  final List<LibraryItem> songs;

  void _play(WidgetRef ref) {
    if (category == ItemList.songs) return playSearchSong(ref, item, songs);
    rememberSearch(ref, opened: item);
    final playback = ref.read(setPlaybackProvider.notifier);
    unawaited(
      switch (category) {
        ItemList.artists => playback.playArtist(item),
        ItemList.playlists => playback.playPlaylist(item),
        _ => playback.playAlbum(item),
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final image = ref.watch(imageServiceProvider).itemImage(item);
    final playing =
        category == ItemList.songs &&
        ref.watch(barSongProvider.select((song) => song?.id == item.id));
    return InkWell(
      onTap: category == ItemList.songs
          ? () => _play(ref)
          : () => openSearchResult(context, ref, category, item),
      onLongPress: () => showLongPressContextMenuSheet(
        context,
        actions: contextMenuActions(
          context,
          ref,
          item,
          scope: ContextMenuScope.browse,
        ),
        header: ContextMenuHeader(
          title: item.name,
          subtitle: searchItemLine(s, item),
          image: image,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
        child: Row(
          children: [
            CoverArt(
              size: 104,
              radius: category == ItemList.artists ? 52 : 14,
              image: image,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: RondoText.sheetTitle.copyWith(
                      height: 1.35,
                      color: playing ? p.accent : p.text,
                    ),
                  ),
                  Text(
                    searchItemLine(s, item),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: RondoText.body.copyWith(
                      fontSize: 14,
                      height: 1.35,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
            ),
            RondoIconButton(
              icon: RondoIcons.play,
              label: s.playNamed(item.name),
              size: 28,
              color: p.text,
              onPressed: () => _play(ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// An artist found outside the library, styled like [BestMatch] so artists
/// missing from Navidrome still get the full hero card at the top of Search.
class CatalogBestArtist extends ConsumerStatefulWidget {
  const CatalogBestArtist({required this.artist, super.key});

  final CatalogArtist artist;

  @override
  ConsumerState<CatalogBestArtist> createState() => _CatalogBestArtistState();
}

class _CatalogBestArtistState extends ConsumerState<CatalogBestArtist> {
  var _loading = false;

  Future<void> _play() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final popular = await ref.read(
        catalogPopularProvider(widget.artist.key).future,
      );
      if (!mounted) return;
      final notifier = ref.read(popularPlaybackProvider.notifier);
      final playable = [
        for (final track in popular.tracks)
          if (notifier.canPlay(track)) track,
      ];
      if (playable.isEmpty) return;
      await notifier.play(catalogArtistItem(widget.artist), playable, 0);
    } on Object {
      // Opening the artist page still works if popular tracks could not load.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final artist = widget.artist;
    final url = artist.pictureUrl;
    final octo = ref.watch(octoProvider.select((o) => o.isReady));
    return CatalogContextMenuRegion(
      target: LidarrArtistTarget(artist),
      child: InkWell(
        onTap: () => openOutsideItem(context, (artist: artist, album: null)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
          child: Row(
            children: [
              CoverArt(
                size: 104,
                radius: 52,
                image: url == null
                    ? null
                    : ArtworkCache.imageProvider(url, maxPixels: 500),
                placeholderIcon: Icons.person_outline,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artist.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.sheetTitle.copyWith(
                        height: 1.35,
                        color: p.text,
                      ),
                    ),
                    Text(
                      s.kindArtist,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.body.copyWith(
                        fontSize: 14,
                        height: 1.35,
                        color: p.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (octo)
                _loading
                    ? const SizedBox.square(
                        dimension: 48,
                        child: Center(child: WaitingRing(size: 22)),
                      )
                    : RondoIconButton(
                        icon: RondoIcons.play,
                        label: s.playNamed(artist.name),
                        size: 28,
                        color: p.text,
                        onPressed: () => unawaited(_play()),
                      ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nothing found in the library (board `NoResults`): a name spelled almost
/// the same, and what the catalogue has.
class NothingInLibrary extends ConsumerWidget {
  const NothingInLibrary({
    required this.query,
    required this.outside,
    super.key,
  });

  final String query;
  final List<OutsideItem> outside;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final songs = ref.watch(librarySongsProvider).valueOrNull?.length ?? 0;
    final meant = ref.watch(searchSuggestionProvider);
    final source = ref.watch(catalogSourcesProvider).firstOrNull;
    final heroArtist = outside.firstOrNull?.artist;
    final restOutside = heroArtist == null
        ? outside
        : [
            for (final item in outside)
              if (item.artist?.key != heroArtist.key) item,
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SmoothSlot(
          key: ValueKey('no-lib-top:$query'),
          child: heroArtist != null
              ? CatalogBestArtist(
                  key: ValueKey('hero:catalog:${heroArtist.key}'),
                  artist: heroArtist,
                )
              : Column(
                  key: const ValueKey('no-lib-heading'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 32),
                    Semantics(
                      header: true,
                      child: Text(
                        s.notInYourLibrary,
                        style: RondoText.heroTitle.copyWith(
                          fontSize: 28,
                          color: p.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      songs == 0
                          ? s.nothingMatches(query)
                          : s.nothingInSongs(
                              songs,
                              query,
                              withThousands('$songs'),
                            ),
                      style: RondoText.body.copyWith(
                        fontSize: 16,
                        color: p.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
        ),
        SmoothSlot(
          key: ValueKey('no-lib-meant:$query'),
          child: meant == null
              ? null
              : InkWell(
                  key: ValueKey('meant:$meant'),
                  onTap: () =>
                      ref.read(searchForProvider.notifier).state = meant,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: BoldWords(
                        s.didYouMean(meant.replaceAll('*', '')),
                        style: RondoText.body.copyWith(
                          fontSize: 17,
                          color: p.text,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        SmoothSlot(
          key: ValueKey('no-lib-outside:$query'),
          child: restOutside.isEmpty
              ? null
              : OutsideLibrary(
                  key: const ValueKey('outside-list'),
                  title: s.outsideLibrary,
                  items: restOutside,
                  shown: 4,
                  large: true,
                ),
        ),
        if (source != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              s.fromCatalogue(source.brand.name),
              style: RondoText.caption.copyWith(color: p.muted, height: 1.5),
            ),
          ),
      ],
    );
  }
}
