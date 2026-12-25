import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/library_lists.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/offline_search.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/plain_search.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/quick_search.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/search_dropdown.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Whether the results show music from outside the library.
final searchUnownedProvider = StateProvider<bool>((ref) => true);

/// Whether the results are only the songs found by their lyrics.
final searchLyricsOnlyProvider = StateProvider<bool>((ref) => false);

/// The search results: the likeliest one large beside the songs, then every
/// kind of result and what the library lacks. The filters are on the right.
class DeskSearchPage extends ConsumerStatefulWidget {
  const DeskSearchPage({required this.query, super.key});

  final String query;

  @override
  ConsumerState<DeskSearchPage> createState() => _DeskSearchPageState();
}

class _DeskSearchPageState extends ConsumerState<DeskSearchPage> {
  @override
  void initState() {
    super.initState();
    scheduleMicrotask(_apply);
  }

  @override
  void didUpdateWidget(DeskSearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) scheduleMicrotask(_apply);
  }

  void _apply() {
    if (!mounted) return;
    final query = widget.query.trim();
    if (ref.read(searchProvider) != query) {
      ref.read(searchProvider.notifier).state = query;
    }
    if (query.isNotEmpty) {
      ref.read(searchHistoryProvider.notifier).addQuery(query);
    }
    if (ref.read(searchScopeProvider) != SearchScope.all) {
      ref.read(searchScopeProvider.notifier).state = SearchScope.all;
    }
    ref.read(searchLyricsOnlyProvider.notifier).state = false;
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.query.trim();
    final offline = ref.watch(deskOfflineProvider);
    // Described rather than named: "jazz I never played".
    final words = ref.watch(searchProvider) == query
        ? ref.watch(plainWordsProvider)
        : null;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DeskMetrics.contentSide,
            DeskMetrics.contentTop,
            DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
            DeskMetrics.contentBottom,
          ),
          sliver: SliverList.list(
            children: [
              DeskPageHeader(title: query),
              const SizedBox(height: 18),
              if (offline)
                OfflineSearch(query: query)
              else if (words != null)
                PlainSearch(query: query, words: words)
              else ...[
                _TypeChips(query: query),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Results(query: query)),
                    const SizedBox(width: 44),
                    const SizedBox(width: 232, child: _FilterRail()),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

void _setFilters(WidgetRef ref, SearchFilters next) {
  ref.read(searchFiltersProvider.notifier).state = next;
  if (ref.read(searchScopeProvider).category case final category?
      when !next.allows(category)) {
    ref.read(searchScopeProvider.notifier).state = SearchScope.all;
  }
}

/// All, and each kind of result with how many there are.
class _TypeChips extends ConsumerWidget {
  const _TypeChips({required this.query});

  final String query;

  static const _order = [
    SearchScope.songs,
    SearchScope.albums,
    SearchScope.artists,
    SearchScope.playlists,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final filters = ref.watch(searchFiltersProvider);
    final scope = ref.watch(searchScopeProvider);
    String label(SearchScope option) {
      final category = option.category!;
      final count =
          ref
              .watch(filteredSearchItemsProvider(category))
              .valueOrNull
              ?.shown
              .length ??
          0;
      final name = searchCategoryLabel(category);
      return count == 0 ? name : '$name $count';
    }

    final lyrics = ref.watch(deskLyricsMatchesProvider(query)).length;
    final lyricsOnly = ref.watch(searchLyricsOnlyProvider);
    // Null is Lyrics, which isn't one of the server's kinds.
    return DeskChips<SearchScope?>(
      value: lyricsOnly ? null : scope,
      onChanged: (next) {
        ref.read(searchLyricsOnlyProvider.notifier).state = next == null;
        if (next != null) ref.read(searchScopeProvider.notifier).state = next;
      },
      options: {
        SearchScope.all: s.allLabel,
        for (final option in _order)
          if (filters.allows(option.category!) || scope == option)
            option: label(option),
        if (lyrics > 0 || lyricsOnly)
          null: lyrics == 0 ? s.lyrics : '${s.lyrics} $lyrics',
      },
    );
  }
}

/// The right column: switches, genres and decades.
class _FilterRail extends ConsumerWidget {
  const _FilterRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final filters = ref.watch(searchFiltersProvider);
    final outside =
        ref.watch(catalogSourcesProvider).isNotEmpty ||
        ref.watch(octoProvider.select((octo) => octo.isReady));
    void setFilters(SearchFilters next) => _setFilters(ref, next);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RailLabel(s.showOnly),
        const SizedBox(height: 4),
        _ToggleRow(
          label: s.onThisComputer,
          value: filters.downloaded,
          onChanged: (value) => setFilters(filters.copyWith(downloaded: value)),
        ),
        _ToggleRow(
          label: s.lossless,
          value: filters.lossless,
          onChanged: (value) => setFilters(filters.copyWith(lossless: value)),
        ),
        _ToggleRow(
          label: s.favourites,
          value: filters.favourites,
          onChanged: (value) => setFilters(filters.copyWith(favourites: value)),
        ),
        if (outside)
          _ToggleRow(
            label: s.songsIDontOwn,
            value: ref.watch(searchUnownedProvider),
            onChanged: (value) =>
                ref.read(searchUnownedProvider.notifier).state = value,
          ),
        const SizedBox(height: 20),
        _RailLabel(s.genre),
        const SizedBox(height: 10),
        _GenreChips(filters: filters, onChanged: setFilters),
        const SizedBox(height: 22),
        _RailLabel(s.released),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final decade in ReleaseDecade.values)
              if (decade != ReleaseDecade.any)
                _FilterChip(
                  label: decadeLabel(s, decade),
                  selected: filters.released == decade,
                  onPressed: () => setFilters(
                    filters.copyWith(
                      released: filters.released == decade
                          ? ReleaseDecade.any
                          : decade,
                    ),
                  ),
                ),
          ],
        ),
        if (filters.isActive) ...[
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(
              label: s.resetFilters,
              icon: DeskIcons.refresh,
              onPressed: () => setFilters(const SearchFilters()),
            ),
          ),
        ],
      ],
    );
  }
}

class _RailLabel extends StatelessWidget {
  const _RailLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: DeskText.caption.copyWith(color: AppPalette.from(context).muted),
  );
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: Row(
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Text(
              label,
              style: DeskText.body.copyWith(
                color: AppPalette.from(context).text,
              ),
            ),
          ),
        ),
        DeskSwitch(value: value, onChanged: onChanged, label: label),
      ],
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      toggled: selected,
      builder: (context, hovered) => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected
              ? palette.text
              : hovered
              ? Color.alphaBlend(hoverFill(palette), palette.raised)
              : palette.raised,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: DeskText.chip.copyWith(
              color: selected ? palette.background : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// The genres of the results, most common first; the library's others are in
/// the menu.
class _GenreChips extends ConsumerWidget {
  const _GenreChips({
    required this.filters,
    required this.onChanged,
  });

  final SearchFilters filters;
  final ValueChanged<SearchFilters> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final counts = <String, int>{};
    for (final category in searchCategories) {
      for (final item
          in ref
                  .watch(filteredSearchItemsProvider(category))
                  .valueOrNull
                  ?.shown ??
              const <LibraryItem>[]) {
        for (final genre in item.genres) {
          final name = genre.trim();
          if (name.isEmpty) continue;
          counts.update(name, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    final ranked = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    final genres = [for (final entry in ranked) entry.key];
    final seen = {for (final genre in genres) genre.toLowerCase()};
    final others = <String>[];
    for (final name in [
      for (final item
          in ref.watch(allGenresProvider).valueOrNull ?? const <LibraryItem>[])
        item.name,
    ]) {
      final trimmed = name.trim();
      if (trimmed.isEmpty || !seen.add(trimmed.toLowerCase())) continue;
      others.add(trimmed);
    }
    const shown = 5;
    // The chosen genre always has its chip.
    if (filters.genre case final chosen?) {
      bool same(String genre) => genre.toLowerCase() == chosen.toLowerCase();
      others.removeWhere(same);
      final at = genres.indexWhere(same);
      if (at < 0) genres.insert(0, chosen);
      if (at >= shown) genres.insert(0, genres.removeAt(at));
    }
    final first = genres.take(shown).toList();
    final rest = [...genres.skip(shown), ...others];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final genre in first)
          _FilterChip(
            label: genre,
            selected: filters.genre?.toLowerCase() == genre.toLowerCase(),
            onPressed: () => onChanged(
              filters.copyWith(
                genre: () => filters.genre?.toLowerCase() == genre.toLowerCase()
                    ? null
                    : genre,
              ),
            ),
          ),
        if (rest.isNotEmpty)
          Builder(
            builder: (anchor) => DeskPressable(
              onPressed: () => unawaited(
                showDeskMenu(
                  anchor,
                  position: menuAnchorBelow(anchor),
                  entries: [
                    for (final genre in rest)
                      DeskMenuItem(
                        label: genre,
                        checked:
                            filters.genre?.toLowerCase() == genre.toLowerCase(),
                        onSelected: () =>
                            onChanged(filters.copyWith(genre: () => genre)),
                      ),
                  ],
                ),
              ),
              builder: (context, hovered) {
                final palette = AppPalette.from(context);
                return Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: hovered
                        ? Color.alphaBlend(hoverFill(palette), palette.raised)
                        : palette.raised,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Text(
                        first.isEmpty ? s.allGenres : s.moreLabel,
                        style: DeskText.chip.copyWith(color: palette.text),
                      ),
                      DeskIcon(
                        DeskIcons.chevronDown,
                        size: 14,
                        color: palette.text,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// The results column.
class _Results extends ConsumerWidget {
  const _Results({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final filters = ref.watch(searchFiltersProvider);
    final scope = ref.watch(searchScopeProvider);
    final sections = {
      for (final category in searchCategories)
        if (filters.allows(category))
          category: ref.watch(filteredSearchItemsProvider(category)),
    };
    final category = scope.category;
    final lyrics = ref.watch(deskLyricsMatchesProvider(query));
    if (ref.watch(searchLyricsOnlyProvider)) {
      return _LyricsSection(matches: lyrics, all: true);
    }
    final suggestion = ref.watch(searchSuggestionProvider);
    final sound = filters.isActive
        ? const AsyncValue<List<LibraryItem>>.data([])
        : ref.watch(soundSearchProvider);
    final soundSongs = sound.valueOrNull ?? const <LibraryItem>[];
    final localArtists =
        sections[ItemList.artists]?.valueOrNull?.shown ?? const <LibraryItem>[];
    final localAlbums =
        sections[ItemList.albums]?.valueOrNull?.shown ?? const <LibraryItem>[];
    final unowned = ref.watch(searchUnownedProvider) && !filters.isActive;
    final catalogArtists = !unowned || ref.watch(catalogSourcesProvider).isEmpty
        ? const AsyncValue<List<SimilarArtist>>.data([])
        : ref
              .watch(catalogArtistSearchProvider)
              .whenData(
                (found) => catalogArtistsOutsideLibrary(found, localArtists),
              );
    final catalogAlbums = !unowned || ref.watch(catalogSourcesProvider).isEmpty
        ? const AsyncValue<List<CatalogAlbum>>.data([])
        : ref
              .watch(catalogAlbumSearchProvider)
              .whenData(
                (found) => catalogAlbumsOutsideLibrary(found, localAlbums),
              );
    final total = sections.values.fold(
      0,
      (sum, section) => sum + (section.valueOrNull?.shown.length ?? 0),
    );
    final songs = sections[ItemList.songs]?.valueOrNull;
    final hidden = songs?.hidden ?? 0;
    final loading = sections.values.any((section) => section.isLoading);
    final failed = sections.values.any((section) => section.hasError);
    // The kind of result most likely wanted comes first, as on the phone.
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
    final mix = soundSongs.isNotEmpty && scope == SearchScope.all;
    final hasAny =
        total > 0 ||
        soundSongs.isNotEmpty ||
        lyrics.isNotEmpty ||
        (catalogArtists.valueOrNull?.isNotEmpty ?? false) ||
        (catalogAlbums.valueOrNull?.isNotEmpty ?? false);

    final noneOwned =
        category == null &&
        ((catalogArtists.valueOrNull?.isNotEmpty ?? false) ||
            (catalogAlbums.valueOrNull?.isNotEmpty ?? false));
    // The best of the kind that ranks first is the page's large card.
    final best = order.isEmpty ? null : ranked[order.first]?.firstOrNull?.item;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasAny) ...[
          if (noneOwned &&
              total == 0 &&
              soundSongs.isEmpty &&
              lyrics.isEmpty &&
              !loading)
            Padding(
              padding: const EdgeInsets.only(bottom: 26),
              child: Text(
                s.nothingOwnedMatches(query),
                style: DeskText.body.copyWith(
                  color: AppPalette.from(context).muted,
                ),
              ),
            ),
          if (mix && soundFirst) ...[
            _MixCard(query: query, songs: soundSongs),
            const SizedBox(height: 26),
          ],
          if (category == null)
            _LibrarySections(
              sections: sections,
              order: order,
              best: best,
              onSeeAll: (next) =>
                  ref.read(searchScopeProvider.notifier).state = next,
            )
          else
            _ScopeSection(category: category, sections: sections),
          if (mix && !soundFirst) ...[
            const SizedBox(height: 26),
            _MixCard(query: query, songs: soundSongs),
          ],
          if (category == null && lyrics.isNotEmpty) ...[
            const SizedBox(height: 18),
            _LyricsSection(
              matches: lyrics,
              onSeeAll: lyrics.length > _LyricsSection.few
                  ? () =>
                        ref.read(searchLyricsOnlyProvider.notifier).state = true
                  : null,
            ),
          ],
          if (hidden > 0) ...[
            const SizedBox(height: 16),
            _HiddenNotice(
              query: query,
              hidden: hidden,
              onShowAll: () => ref.read(searchFiltersProvider.notifier).state =
                  const SearchFilters(),
            ),
          ],
          if (noneOwned)
            _NotOwned(
              artists: catalogArtists.valueOrNull ?? const [],
              albums: catalogAlbums.valueOrNull ?? const [],
            ),
        ] else if (loading)
          const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: DeskEmptyState(
              icon: failed ? DeskIcons.warning : DeskIcons.search,
              title: failed
                  ? s.searchFailed
                  : filters.isActive
                  ? s.searchNothingMatchesFilters
                  : s.searchNothingFound,
              message: failed
                  ? s.searchCheckConnection
                  : filters.isActive
                  ? s.searchTurnFilterOff
                  : s.searchTryAnother,
              actionLabel: failed || suggestion == null
                  ? null
                  : s.didYouMean(suggestion),
              actionIcon: DeskIcons.search,
              onAction: () => context.go(
                Uri(
                  path: '/search',
                  queryParameters: {'q': suggestion},
                ).toString(),
              ),
            ),
          ),
          if (hidden > 0) ...[
            const SizedBox(height: 16),
            _HiddenNotice(
              query: query,
              hidden: hidden,
              onShowAll: () => ref.read(searchFiltersProvider.notifier).state =
                  const SearchFilters(),
            ),
          ],
        ],
        if (failed && hasAny)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              s.searchCheckConnection,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
      ],
    );
  }
}

/// Songs found by a line of their lyrics; one plays from that line.
class _LyricsSection extends ConsumerWidget {
  const _LyricsSection({
    required this.matches,
    this.all = false,
    this.onSeeAll,
  });

  /// How many show among the other results.
  static const few = 4;

  final List<LyricsMatch> matches;
  final bool all;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSectionHeader(
          title: s.inTheLyrics,
          actionLabel: onSeeAll == null ? null : s.seeAll,
          onAction: onSeeAll,
        ),
        const SizedBox(height: 4),
        for (final match in all ? matches : matches.take(few))
          Transform.translate(
            offset: const Offset(-10, 0),
            child: DeskMediaRow(
              title: match.song.name,
              subtitle: lyricsLine(s, match),
              image: images.itemImageOrNull(match.song, size: 132),
              playing: match.song.id == playing,
              onPressed: () {
                rememberSearch(ref, opened: match.song);
                playSong(ref, match.song, [match.song], from: match.at);
              },
              onSecondaryTap: (position) => unawaited(
                showItemMenu(
                  context,
                  ref,
                  match.song,
                  position: position,
                  scope: ContextMenuScope.albumPage,
                ),
              ),
            ),
          ),
        if (all)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              matches.isEmpty ? s.noLyricsFound : s.lyricsSearchHint,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
      ],
    );
  }
}

/// Plays or opens a result, and remembers that it was the one wanted.
void _openResult(BuildContext context, WidgetRef ref, LibraryItem item) {
  rememberSearch(ref, opened: item);
  openItem(context, item);
}

/// The All tab: the likeliest result beside the songs, then the other kinds,
/// the most likely wanted first ([order], from the search ranker).
class _LibrarySections extends StatelessWidget {
  const _LibrarySections({
    required this.sections,
    required this.order,
    required this.best,
    required this.onSeeAll,
  });

  final Map<ItemList, AsyncValue<FilteredSearchItems>> sections;
  final List<ItemList> order;
  final LibraryItem? best;
  final ValueChanged<SearchScope> onSeeAll;

  List<LibraryItem> _of(ItemList kind) => [
    for (final item in sections[kind]?.valueOrNull?.shown ?? <LibraryItem>[])
      if (item.id != best?.id) item,
  ];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final songs = _of(ItemList.songs);
    final kinds = [
      for (final kind in {
        ...order,
        ItemList.albums,
        ItemList.artists,
        ItemList.playlists,
      })
        if (kind != ItemList.songs && _of(kind).isNotEmpty) kind,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final card = best == null ? null : _BestCard(item: best!);
        final list = songs.isEmpty
            ? null
            : _SongList(
                songs: songs,
                onSeeAll: () => onSeeAll(SearchScope.songs),
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (card != null && list != null && constraints.maxWidth >= 640)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 32,
                children: [
                  SizedBox(width: 340, child: card),
                  Expanded(child: list),
                ],
              )
            else ...[
              if (card != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(width: 340, child: card),
                ),
              if (list != null) ...[const SizedBox(height: 18), list],
            ],
            for (final kind in kinds) ...[
              const SizedBox(height: 18),
              _MediaSection(
                title: searchCategoryLabel(kind),
                actionLabel: s.seeAll,
                onAction: () => onSeeAll(
                  SearchScope.values.firstWhere(
                    (scope) => scope.category == kind,
                  ),
                ),
                oneRow: true,
                children: [
                  for (final item in _of(kind).take(12))
                    _LibraryCard(item: item),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// The result most likely wanted, large, with a play button.
class _BestCard extends ConsumerWidget {
  const _BestCard({required this.item});

  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final image = ref
        .watch(imageServiceProvider)
        .itemImageOrNull(item, size: 444);
    void play() {
      rememberSearch(ref, opened: item);
      if (item.kind == ItemKind.song) {
        playSong(ref, item, [item]);
      } else {
        unawaited(playItem(context, ref, item));
      }
    }

    return Stack(
      children: [
        DeskPressable(
          label: '${item.name}, ${searchDetail(s, item, year: true)}',
          radius: DeskRadius.card,
          onPressed: () => _openResult(context, ref, item),
          onSecondaryTap: (position) => unawaited(
            showItemMenu(context, ref, item, position: position),
          ),
          builder: (context, hovered) => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: hovered
                  ? Color.alphaBlend(hoverFill(palette), palette.surface)
                  : palette.surface,
              borderRadius: BorderRadius.circular(DeskRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DeskCover(
                  size: 148,
                  radius: 16,
                  image: image,
                  circle: item.kind == ItemKind.artist,
                ),
                const SizedBox(height: 18),
                // Clear of the play button in the corner.
                Padding(
                  padding: const EdgeInsets.only(right: 64),
                  child: Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.pageTitle.copyWith(
                      fontSize: 28,
                      letterSpacing: -0.84,
                      height: 1.2,
                      color: palette.text,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 64),
                  child: Text(
                    searchDetail(s, item, year: true),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.menu.copyWith(
                      fontWeight: FontWeight.w400,
                      color: palette.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 20,
          bottom: 20,
          child: DeskIconButton(
            icon: DeskIcons.play,
            label: s.playItem(item.name),
            size: 52,
            iconSize: 26,
            color: palette.background,
            background: palette.text,
            onPressed: play,
          ),
        ),
      ],
    );
  }
}

/// The first songs beside the best result.
class _SongList extends ConsumerWidget {
  const _SongList({required this.songs, required this.onSeeAll});

  final List<LibraryItem> songs;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSectionHeader(
          title: s.songs,
          actionLabel: s.seeAll,
          onAction: onSeeAll,
        ),
        for (final song in songs.take(4))
          Transform.translate(
            offset: const Offset(-10, 0),
            child: DeskMediaRow(
              title: song.name,
              subtitle: song.artistLabel,
              image: images.itemImageOrNull(song, size: 132),
              playing: song.id == playing,
              trailing: Text(
                formatDuration(song.duration),
                style: DeskText.time.copyWith(
                  fontSize: 14,
                  color: palette.muted,
                ),
              ),
              onPressed: () {
                rememberSearch(ref, opened: song);
                playSong(ref, song, songs);
              },
              onSecondaryTap: (position) => unawaited(
                showItemMenu(
                  context,
                  ref,
                  song,
                  position: position,
                  scope: ContextMenuScope.albumPage,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// What the catalogue has and the library lacks: one row, or all of it.
class _NotOwned extends ConsumerStatefulWidget {
  const _NotOwned({required this.artists, required this.albums});

  final List<SimilarArtist> artists;
  final List<CatalogAlbum> albums;

  @override
  ConsumerState<_NotOwned> createState() => _NotOwnedState();
}

class _NotOwnedState extends ConsumerState<_NotOwned> {
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: _MediaSection(
        title: s.notInYourLibrary,
        actionLabel: _all ? s.showLess : s.moreLabel,
        onAction: () => setState(() => _all = !_all),
        oneRow: !_all,
        children: [
          // One artist first, so the row has albums too.
          for (final similar in widget.artists.take(1))
            _CatalogueArtistCard(artist: similar.artist),
          for (final album in widget.albums) _CatalogueAlbumCard(album: album),
          for (final similar in widget.artists.skip(1))
            _CatalogueArtistCard(artist: similar.artist),
        ],
      ),
    );
  }
}

/// One type's whole list, when a type row is chosen.
class _ScopeSection extends StatelessWidget {
  const _ScopeSection({required this.category, required this.sections});

  final ItemList category;
  final Map<ItemList, AsyncValue<FilteredSearchItems>> sections;

  @override
  Widget build(BuildContext context) {
    final items =
        sections[category]?.valueOrNull?.shown ?? const <LibraryItem>[];
    if (category == ItemList.songs) return SearchSongsSection(songs: items);
    return _MediaSection(
      title: searchCategoryLabel(category),
      children: [for (final item in items) _LibraryCard(item: item)],
    );
  }
}

/// Cards under a title, as wide as the other pages' covers.
class _MediaSection extends StatelessWidget {
  const _MediaSection({
    required this.title,
    required this.children,
    this.actionLabel,
    this.onAction,
    this.oneRow = false,
  });

  final String title;
  final List<Widget> children;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Only the cards that fit the first row.
  final bool oneRow;

  static const _gap = 20.0;
  static const _least = 150.0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DeskSectionHeader(
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      const SizedBox(height: 6),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = math.max(
            2,
            ((constraints.maxWidth + _gap) / (_least + _gap)).floor(),
          );
          final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
          return Wrap(
            spacing: _gap,
            runSpacing: 24,
            children: [
              for (final child in oneRow ? children.take(columns) : children)
                SizedBox(width: width.floorToDouble(), child: child),
            ],
          );
        },
      ),
    ],
  );
}

class _LibraryCard extends ConsumerWidget {
  const _LibraryCard({required this.item});

  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return DeskMediaCard(
      title: item.name,
      subtitle: ItemText.cardSubtitle(s, item),
      circle: item.kind == ItemKind.artist,
      playing: ref.watch(playingFromProvider(item.id)),
      image: ref.watch(imageServiceProvider).itemImageOrNull(item, size: 400),
      cover: drawnCover(ref, item),
      playLabel: s.playItem(item.name),
      onPlay: () {
        rememberSearch(ref, opened: item);
        unawaited(playItem(context, ref, item));
      },
      onPressed: () => _openResult(context, ref, item),
      onSecondaryTap: (position) => unawaited(
        showItemMenu(context, ref, item, position: position),
      ),
    );
  }
}

class _CatalogueArtistCard extends StatelessWidget {
  const _CatalogueArtistCard({required this.artist});

  final CatalogArtist artist;

  @override
  Widget build(BuildContext context) {
    final picture = artist.pictureUrl;
    return DeskMediaCard(
      title: artist.name,
      subtitle: S.of(context).artist,
      circle: true,
      image: picture == null ? null : CachedNetworkImageProvider(picture),
      onPressed: () => openCatalogueArtist(context, artist),
    );
  }
}

class _CatalogueAlbumCard extends ConsumerWidget {
  const _CatalogueAlbumCard({required this.album});

  final CatalogAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = album.coverUrl;
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    final year = album.releaseDate?.year;
    return DeskMediaCard(
      title: album.title,
      subtitle: [?album.artistName, if (year != null) '$year'].join(', '),
      image: cover == null ? null : CachedNetworkImageProvider(cover),
      onPressed: () => openCatalogueAlbum(context, album),
      onSecondaryTap: octo
          ? (position) => unawaited(
              showExternalAlbumMenu(context, ref, album, position: position),
            )
          : null,
    );
  }
}

class SearchSongsSection extends StatelessWidget {
  const SearchSongsSection({required this.songs, this.queue, super.key});

  final List<LibraryItem> songs;

  /// What plays on after one of them; the songs themselves when null.
  final List<LibraryItem>? queue;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (songs.isEmpty) return const SizedBox.shrink();
    const columns = [SongColumn(label: '', width: 190)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSectionHeader(title: s.songs),
        const SizedBox(height: 6),
        SongTableColumns(
          columns: columns,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final song in songs)
                SearchSongRow(song: song, queue: queue ?? songs),
            ],
          ),
        ),
      ],
    );
  }
}

class SearchSongRow extends ConsumerWidget {
  const SearchSongRow({
    required this.song,
    required this.queue,
    super.key,
  });

  final LibraryItem song;
  final List<LibraryItem> queue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final playing = ref.watch(barSongProvider)?.id == song.id;
    return SongRow(
      playing: playing,
      data: SongRowData(
        // Results are numbered by place, as on the board, not by track.
        number: '${queue.indexWhere((item) => item.id == song.id) + 1}',
        title: song.name,
        artist: song.artistLabel,
        duration: formatDuration(song.duration),
        image: ref.watch(imageServiceProvider).itemImageOrNull(song, size: 80),
        values: [song.albumName ?? ''],
        favourite: song.userData.isFavorite,
        format: song.audioSources.firstOrNull?.codec?.toUpperCase(),
      ),
      onPressed: () {
        rememberSearch(ref, opened: song);
        playSong(ref, song, queue);
      },
      onFavourite: () => unawaited(_like(ref, song)),
      onMenu: (position) => unawaited(
        showItemMenu(
          context,
          ref,
          song,
          position: position,
          scope: ContextMenuScope.albumPage,
        ),
      ),
      favouriteLabel: song.userData.isFavorite
          ? s.removeFromFavourites
          : s.addToFavourites,
      menuLabel: s.optionsFor(song.name),
    );
  }

  Future<void> _like(WidgetRef ref, LibraryItem song) async {
    final updated = await toggleFavourite(ref, song);
    if (!ref.context.mounted) return;
    ref.read(searchItemsProvider(ItemList.songs).notifier).updateItem(updated);
  }
}

class _MixCard extends ConsumerWidget {
  const _MixCard({required this.query, required this.songs});

  final String query;
  final List<LibraryItem> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.card),
      ),
      child: Row(
        spacing: 16,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.raised,
            ),
            child: DeskIcon(DeskIcons.mix, size: 24, color: palette.text),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.searchMixName(query),
                  style: DeskText.sectionTitle.copyWith(color: palette.text),
                ),
                const SizedBox(height: 2),
                Text(
                  s.searchMixSubtitle(songs.length),
                  style: DeskText.caption.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          DeskIconButton(
            icon: DeskIcons.play,
            label: s.searchMixName(query),
            size: 48,
            iconSize: 24,
            color: palette.background,
            background: palette.text,
            onPressed: () {
              final mix = ref.read(soundSearchProvider.notifier).mix();
              if (mix == null) return;
              unawaited(
                ref.read(setPlaybackProvider.notifier).playInstantMix(mix),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HiddenNotice extends StatelessWidget {
  const _HiddenNotice({
    required this.query,
    required this.hidden,
    required this.onShowAll,
  });

  final String query;
  final int hidden;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Text(
              s.searchHiddenSongs(hidden, query),
              style: DeskText.menu.copyWith(
                color: palette.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          PillButton(
            label: s.showAll,
            height: 32,
            onPressed: onShowAll,
          ),
        ],
      ),
    );
  }
}
