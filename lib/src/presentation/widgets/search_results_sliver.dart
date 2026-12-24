import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/item_row_view.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/search/lyrics_results.dart';
import 'package:jplayer/src/presentation/widgets/search/outside_library.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';
import 'package:jplayer/src/presentation/widgets/search_songs_sliver.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_rules_sentence.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Everything found (board `Results`): the best match large, songs, the other
/// kinds, lines of lyrics, then what the library lacks. With nothing in the
/// library it says so (`NoResults`).
class SearchResultsSliver extends ConsumerWidget {
  const SearchResultsSliver({this.isPending = false, super.key});

  final bool isPending;

  static const _songsShown = 4;
  static const _othersShown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          if (lyrics.isNotEmpty) _lyrics(context, ref, lyrics),
          SliverToBoxAdapter(
            child: OfflineNotice(
              message: s.searchNeedsConnection,
              showDownloadsLink: true,
            ),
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
          isPending ||
          sound.isLoading ||
          lyricsSearch.isLoading ||
          sections.values.any((section) => section.isLoading);
      if (librarySearching ||
          (outside.isEmpty &&
              (foundArtists.isLoading || foundAlbums.isLoading))) {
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

    final ranker = ref.watch(searchRankerProvider);
    final ranked = {
      for (final MapEntry(key: category, value: section) in sections.entries)
        category: section.valueOrNull?.ranked ?? const <RankedItem>[],
    };
    // The kind most likely wanted comes first, and its first item is the
    // best match.
    final order = [
      for (final category in ranker.orderSections(ranked))
        if (shown(category).isNotEmpty) category,
    ];
    final best = order.isEmpty ? null : shown(order.first).first;
    List<LibraryItem> rest(ItemList category) => [
      for (final item in shown(category))
        if (item.id != best?.id || item.kind != best?.kind) item,
    ];

    final top = best == null
        ? null
        : SliverToBoxAdapter(
            child: BestMatch(
              item: best,
              category: order.first,
              songs: shown(ItemList.songs),
            ),
          );
    final wide = device.isTabletLandscape;
    final songs = rest(ItemList.songs);
    final songsLimit = wide ? 8 : _songsShown;
    final songSlivers = [
      if (songs.isNotEmpty) ...[
        SearchSongsSliver(
          songs: songs,
          queue: songs,
          limit: songsLimit,
        ),
        if (songs.length > songsLimit)
          SliverToBoxAdapter(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextAction(
                label: s.allSongsCount(shown(ItemList.songs).length),
                padding: 0,
                onPressed: () => _showScope(context, ref, ItemList.songs),
              ),
            ),
          ),
      ],
    ];
    List<Widget> others(ItemList category) =>
        _section(context, ref, category, rest(category));
    final kinds = [
      for (final category in order)
        if (category != ItemList.songs) category,
    ];
    final lyricsSliver = [
      if (lyrics.isNotEmpty) _lyrics(context, ref, lyrics),
    ];
    final outsideSliver = SliverToBoxAdapter(
      child: OutsideLibrary(title: s.notInYourLibrary, items: outside),
    );
    final soundSlivers = _sound(context, ref, soundSongs, query);

    if (wide) {
      return SliverMainAxisGroup(
        slivers: [
          SliverCrossAxisGroup(
            slivers: [
              SliverCrossAxisExpanded(
                flex: 1,
                sliver: SliverMainAxisGroup(
                  slivers: [
                    ?top,
                    for (final category in kinds) ...others(category),
                    ...soundSlivers,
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
                    ...songSlivers,
                    ...lyricsSliver,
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
        ?top,
        ...songSlivers,
        for (final category in kinds) ...others(category),
        ...lyricsSliver,
        ...soundSlivers,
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

  List<Widget> _section(
    BuildContext context,
    WidgetRef ref,
    ItemList category,
    List<LibraryItem> items,
  ) {
    if (items.isEmpty) return const [];
    final more = items.length > _othersShown;
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          searchCategoryLabel(category),
          horizontalPadding: 0,
          actionLabel: more ? S.of(context).seeAll : null,
          onAction: more ? () => _showScope(context, ref, category) : null,
        ),
      ),
      SliverList.list(
        children: [
          for (final item in items.take(_othersShown))
            SearchItemRow(item: item, category: category),
        ],
      ),
    ];
  }

  Widget _lyrics(
    BuildContext context,
    WidgetRef ref,
    List<LyricsMatch> found,
  ) {
    final s = S.of(context);
    final more = found.length > _othersShown;
    return SliverToBoxAdapter(
      child: Column(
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
          for (final match in found.take(_othersShown))
            LyricsMatchRow(match: match),
        ],
      ),
    );
  }

  /// Songs that sound like the words, on servers that can tell, as a mix.
  List<Widget> _sound(
    BuildContext context,
    WidgetRef ref,
    List<LibraryItem> songs,
    String query,
  ) {
    if (songs.isEmpty) return const [];
    final s = S.of(context);
    final images = ref.read(imageServiceProvider);
    InstantMix? register() => ref.read(soundSearchProvider.notifier).mix();
    return [
      SliverToBoxAdapter(
        child: Padding(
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
        ),
      ),
    ];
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              : s.nothingInSongs(songs, query, withThousands('$songs')),
          style: RondoText.body.copyWith(fontSize: 16, color: p.muted),
        ),
        const SizedBox(height: 8),
        if (meant != null)
          InkWell(
            onTap: () => ref.read(searchForProvider.notifier).state = meant,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Align(
                alignment: Alignment.centerLeft,
                child: BoldWords(
                  s.didYouMean(meant.replaceAll('*', '')),
                  style: RondoText.body.copyWith(fontSize: 17, color: p.text),
                ),
              ),
            ),
          ),
        OutsideLibrary(
          title: s.outsideLibrary,
          items: outside,
          shown: 4,
          large: true,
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
