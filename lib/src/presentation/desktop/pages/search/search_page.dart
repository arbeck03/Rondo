import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The search results of `D-SearchResults`: filters on the left, albums,
/// artists and songs on the right, and the catalogue under them.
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
  }

  @override
  Widget build(BuildContext context) {
    final query = widget.query.trim();
    if (ref.watch(isOfflineProvider)) {
      return DeskEmptyState(
        icon: DeskIcons.offline,
        title: S.of(context).searchOffline,
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(width: 260, child: _FilterRail()),
        Expanded(child: _Results(query: query)),
      ],
    );
  }
}

/// The rail of `D-SearchResults`: type counts, switches and chips.
class _FilterRail extends ConsumerWidget {
  const _FilterRail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final filters = ref.watch(searchFiltersProvider);
    final scope = ref.watch(searchScopeProvider);
    final counts = {
      for (final category in searchCategories)
        category:
            ref
                .watch(filteredSearchItemsProvider(category))
                .valueOrNull
                ?.shown
                .length ??
            0,
    };
    final total = counts.values.fold(0, (sum, count) => sum + count);

    void setFilters(SearchFilters next) {
      ref.read(searchFiltersProvider.notifier).state = next;
      if (ref.read(searchScopeProvider).category case final category?
          when !next.allows(category)) {
        ref.read(searchScopeProvider.notifier).state = SearchScope.all;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        24,
        DeskMetrics.contentBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RailLabel(s.typeLabel),
          const SizedBox(height: 10),
          _TypeRow(
            label: s.allLabel,
            count: total,
            selected: scope == SearchScope.all,
            onPressed: () =>
                ref.read(searchScopeProvider.notifier).state = SearchScope.all,
          ),
          for (final scopeOption in SearchScope.values)
            if (scopeOption != SearchScope.all &&
                (filters.allows(scopeOption.category!) || scope == scopeOption))
              _TypeRow(
                label: searchCategoryLabel(scopeOption.category!),
                count: counts[scopeOption.category] ?? 0,
                selected: scope == scopeOption,
                onPressed: () =>
                    ref.read(searchScopeProvider.notifier).state = scopeOption,
              ),
          const SizedBox(height: 24),
          _RailLabel(s.showOnly),
          const SizedBox(height: 4),
          _ToggleRow(
            label: s.downloaded,
            value: filters.downloaded,
            onChanged: (value) =>
                setFilters(filters.copyWith(downloaded: value)),
          ),
          _ToggleRow(
            label: s.favourites,
            value: filters.favourites,
            onChanged: (value) =>
                setFilters(filters.copyWith(favourites: value)),
          ),
          _ToggleRow(
            label: s.lossless,
            value: filters.lossless,
            onChanged: (value) => setFilters(filters.copyWith(lossless: value)),
          ),
          const SizedBox(height: 20),
          _RailLabel(s.genre),
          const SizedBox(height: 10),
          _GenreChips(filters: filters, onChanged: setFilters),
          const SizedBox(height: 20),
          _RailLabel(s.released),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final decade in ReleaseDecade.values)
                _FilterChip(
                  label: switch (decade) {
                    ReleaseDecade.any => s.anyLabel,
                    ReleaseDecade.older => s.older,
                    _ => decade.label,
                  },
                  selected: filters.released == decade,
                  onPressed: () =>
                      setFilters(filters.copyWith(released: decade)),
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
      ),
    );
  }
}

class _RailLabel extends StatelessWidget {
  const _RailLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Text(
      text.toUpperCase(),
      style: DeskText.overline.copyWith(color: palette.muted),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.label,
    required this.count,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: DeskPressable(
        onPressed: onPressed,
        selected: selected,
        builder: (context, hovered) => Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected
                ? palette.raised
                : hovered
                ? hoverFill(palette)
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: DeskText.body.copyWith(
                    color: selected ? palette.text : palette.muted,
                  ),
                ),
              ),
              Text(
                '$count',
                style: DeskText.caption.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return SizedBox(
      height: 38,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: DeskText.body.copyWith(color: palette.text),
            ),
          ),
          DeskSwitch(value: value, onChanged: onChanged, label: label),
        ],
      ),
    );
  }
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
      radius: 16,
      builder: (context, hovered) => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent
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
              color: selected ? palette.onAccent : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// The genres of the results first, most common first, then the library's.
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
    final genres = <String>[];
    final seen = <String>{};
    for (final name in [
      ...ranked.map((entry) => entry.key),
      for (final item
          in ref.watch(genresProvider).valueOrNull?.items ??
              const <LibraryItem>[])
        item.name,
    ]) {
      final trimmed = name.trim();
      if (trimmed.isEmpty || !seen.add(trimmed.toLowerCase())) continue;
      genres.add(trimmed);
    }
    if (filters.genre case final chosen?
        when !seen.contains(chosen.toLowerCase())) {
      genres.insert(0, chosen);
    }
    const shown = 5;
    final first = genres.take(shown).toList();
    final rest = genres.skip(shown).toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _FilterChip(
          label: s.anyLabel,
          selected: filters.genre == null,
          onPressed: () => onChanged(filters.copyWith(genre: () => null)),
        ),
        for (final genre in first)
          _FilterChip(
            label: genre,
            selected: filters.genre?.toLowerCase() == genre.toLowerCase(),
            onPressed: () => onChanged(filters.copyWith(genre: () => genre)),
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
              radius: 16,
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
                        s.moreLabel,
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
    final sound = filters.isActive
        ? const AsyncValue<List<LibraryItem>>.data([])
        : ref.watch(soundSearchProvider);
    final soundSongs = sound.valueOrNull ?? const <LibraryItem>[];
    final localArtists =
        sections[ItemList.artists]?.valueOrNull?.shown ?? const <LibraryItem>[];
    final localAlbums =
        sections[ItemList.albums]?.valueOrNull?.shown ?? const <LibraryItem>[];
    final catalogArtists =
        filters.isActive || ref.watch(catalogSourcesProvider).isEmpty
        ? const AsyncValue<List<SimilarArtist>>.data([])
        : ref
              .watch(catalogArtistSearchProvider)
              .whenData(
                (found) => catalogArtistsOutsideLibrary(found, localArtists),
              );
    final catalogAlbums =
        filters.isActive || ref.watch(catalogSourcesProvider).isEmpty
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
        (catalogArtists.valueOrNull?.isNotEmpty ?? false) ||
        (catalogAlbums.valueOrNull?.isNotEmpty ?? false);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DeskMetrics.contentSide,
            DeskMetrics.contentTop,
            DeskMetrics.contentSide,
            DeskMetrics.contentBottom,
          ),
          sliver: SliverList.list(
            children: [
              DeskPageHeader(
                title: s.resultsFor(query),
                subtitle: [
                  ...filters.labels,
                  s.searchResultsCount(total),
                ].join(' · '),
              ),
              const SizedBox(height: 22),
              if (hasAny) ...[
                if (mix && soundFirst) ...[
                  _MixCard(query: query, songs: soundSongs),
                  const SizedBox(height: 26),
                ],
                if (category == null)
                  _LibrarySections(
                    sections: sections,
                    order: order,
                    onSeeAll: (next) =>
                        ref.read(searchScopeProvider.notifier).state = next,
                  )
                else
                  _ScopeSection(category: category, sections: sections),
                if (mix && !soundFirst) ...[
                  const SizedBox(height: 26),
                  _MixCard(query: query, songs: soundSongs),
                ],
                if (hidden > 0) ...[
                  const SizedBox(height: 16),
                  _HiddenNotice(
                    query: query,
                    hidden: hidden,
                    onShowAll: () =>
                        ref.read(searchFiltersProvider.notifier).state =
                            const SearchFilters(),
                  ),
                ],
                if (category == null &&
                    (catalogArtists.valueOrNull?.isNotEmpty ?? false)) ...[
                  const SizedBox(height: 26),
                  _StackedSection(
                    title: s.artistsYouDontTrack,
                    children: [
                      for (final similar in catalogArtists.valueOrNull!)
                        _UntrackedArtist(similar: similar),
                    ],
                  ),
                ],
                if (category == null &&
                    (catalogAlbums.valueOrNull?.isNotEmpty ?? false)) ...[
                  const SizedBox(height: 26),
                  _MediaSection(
                    title: s.albumsYouDontHave,
                    children: [
                      for (final album in catalogAlbums.valueOrNull!)
                        _CatalogueAlbumCard(album: album),
                    ],
                  ),
                ],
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
                  ),
                ),
                if (hidden > 0) ...[
                  const SizedBox(height: 16),
                  _HiddenNotice(
                    query: query,
                    hidden: hidden,
                    onShowAll: () =>
                        ref.read(searchFiltersProvider.notifier).state =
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
          ),
        ),
      ],
    );
  }
}

/// The All tab: albums beside artists, songs and playlists, the kind of
/// result most likely wanted first ([order], from the search ranker).
class _LibrarySections extends StatelessWidget {
  const _LibrarySections({
    required this.sections,
    required this.order,
    required this.onSeeAll,
  });

  final Map<ItemList, AsyncValue<FilteredSearchItems>> sections;
  final List<ItemList> order;
  final ValueChanged<SearchScope> onSeeAll;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final albums = sections[ItemList.albums]?.valueOrNull?.shown ?? const [];
    final artists = sections[ItemList.artists]?.valueOrNull?.shown ?? const [];
    final songs = sections[ItemList.songs]?.valueOrNull?.shown ?? const [];
    final playlists =
        sections[ItemList.playlists]?.valueOrNull?.shown ?? const [];

    final albumsSection = albums.isEmpty
        ? null
        : _MediaSection(
            title: s.albums,
            actionLabel: s.seeAll,
            onAction: () => onSeeAll(SearchScope.albums),
            children: [
              for (final album in albums.take(6))
                _LibraryAlbumCard(album: album),
            ],
          );
    final artistsSection = artists.isEmpty
        ? null
        : _MediaSection(
            title: s.artists,
            actionLabel: s.seeAll,
            onAction: () => onSeeAll(SearchScope.artists),
            children: [
              for (final artist in artists.take(3))
                _LibraryArtistCard(artist: artist),
            ],
          );
    // Albums and artists share a row, as on the board; the row takes the
    // place of whichever of them ranks higher.
    final media = albumsSection == null && artistsSection == null
        ? null
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (albumsSection != null)
                Expanded(flex: 2, child: albumsSection),
              if (albumsSection != null && artistsSection != null)
                const SizedBox(width: 40),
              if (artistsSection != null) Expanded(child: artistsSection),
            ],
          );
    final blocks = <(int, Widget)>[
      if (media != null)
        (_place(const [ItemList.albums, ItemList.artists]), media),
      if (songs.isNotEmpty)
        (
          _place(const [ItemList.songs]),
          _SongsSection(
            songs: songs,
            onSeeAll: () => onSeeAll(SearchScope.songs),
          ),
        ),
      if (playlists.isNotEmpty)
        (
          _place(const [ItemList.playlists]),
          _MediaSection(
            title: s.playlists,
            actionLabel: s.seeAll,
            onAction: () => onSeeAll(SearchScope.playlists),
            children: [
              for (final playlist in playlists.take(6))
                _LibraryAlbumCard(album: playlist, subtitle: s.playlist),
            ],
          ),
        ),
    ];
    final sorted = [...blocks.indexed]
      ..sort((a, b) {
        final byPlace = a.$2.$1.compareTo(b.$2.$1);
        return byPlace != 0 ? byPlace : a.$1.compareTo(b.$1);
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, (_, (_, block))) in sorted.indexed) ...[
          if (index > 0) const SizedBox(height: 26),
          block,
        ],
      ],
    );
  }

  /// Where a block goes: the best place of its kinds in [order]; kinds the
  /// order lacks go last, in the board's order.
  int _place(List<ItemList> kinds) {
    var best = order.length;
    for (final kind in kinds) {
      final at = order.indexOf(kind);
      if (at >= 0 && at < best) best = at;
    }
    return best;
  }
}

/// One type's whole list, when a type row is chosen.
class _ScopeSection extends StatelessWidget {
  const _ScopeSection({required this.category, required this.sections});

  final ItemList category;
  final Map<ItemList, AsyncValue<FilteredSearchItems>> sections;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final items =
        sections[category]?.valueOrNull?.shown ?? const <LibraryItem>[];
    return switch (category) {
      ItemList.songs => _SongsSection(songs: items),
      ItemList.artists => _MediaSection(
        title: s.artists,
        children: [
          for (final artist in items) _LibraryArtistCard(artist: artist),
        ],
      ),
      ItemList.playlists => _MediaSection(
        title: s.playlists,
        children: [
          for (final playlist in items)
            _LibraryAlbumCard(album: playlist, subtitle: s.playlist),
        ],
      ),
      _ => _MediaSection(
        title: s.albums,
        children: [for (final album in items) _LibraryAlbumCard(album: album)],
      ),
    };
  }
}

class _MediaSection extends StatelessWidget {
  const _MediaSection({
    required this.title,
    required this.children,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final List<Widget> children;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DeskSectionHeader(
        title: title,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 16,
        runSpacing: 20,
        children: children,
      ),
    ],
  );
}

class _StackedSection extends StatelessWidget {
  const _StackedSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DeskSectionHeader(title: title),
      const SizedBox(height: 14),
      for (final (index, child) in children.indexed) ...[
        if (index > 0) const SizedBox(height: 10),
        child,
      ],
    ],
  );
}

class _LibraryAlbumCard extends ConsumerWidget {
  const _LibraryAlbumCard({required this.album, this.subtitle});

  final LibraryItem album;
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 140,
      child: DeskMediaCard(
        title: album.name,
        subtitle: subtitle ?? (album.albumArtist ?? album.artistLabel),
        image: ref
            .watch(imageServiceProvider)
            .itemImageOrNull(album, size: 320),
        onPressed: () {
          rememberSearch(ref, opened: album);
          openItem(context, album);
        },
      ),
    );
  }
}

class _LibraryArtistCard extends ConsumerWidget {
  const _LibraryArtistCard({required this.artist});

  final LibraryItem artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return SizedBox(
      width: 104,
      child: DeskMediaCard(
        title: artist.name,
        subtitle: s.artist,
        circle: true,
        image: ref
            .watch(imageServiceProvider)
            .itemImageOrNull(artist, size: 260),
        onPressed: () {
          rememberSearch(ref, opened: artist);
          openItem(context, artist);
        },
      ),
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
    return SizedBox(
      width: 140,
      child: DeskMediaCard(
        title: album.title,
        subtitle: album.artistName,
        image: cover == null ? null : CachedNetworkImageProvider(cover),
        onPressed: () => openCatalogueAlbum(context, album),
        mark: octo ? const NotInLibraryBadge(onCover: true) : null,
        onSecondaryTap: octo
            ? (position) => unawaited(
                showExternalAlbumMenu(context, ref, album, position: position),
              )
            : null,
      ),
    );
  }
}

class _UntrackedArtist extends ConsumerWidget {
  const _UntrackedArtist({required this.similar});

  final SimilarArtist similar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final artist = similar.artist;
    final picture = artist.pictureUrl;
    final addVisible = ref.watch(lidarrAddVisibleProvider);
    return DeskDashedBox(
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: DeskPressable(
                onPressed: () => openCatalogueArtist(context, artist),
                label: artist.name,
                builder: (context, hovered) => Row(
                  spacing: 12,
                  children: [
                    DeskCover(
                      size: 44,
                      circle: true,
                      image: picture == null
                          ? null
                          : CachedNetworkImageProvider(picture),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            artist.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DeskText.bodyStrong.copyWith(
                              color: palette.text,
                            ),
                          ),
                          Text(
                            s.notInYourLibrary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DeskText.caption.copyWith(
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (addVisible)
              PillButton(
                label: s.addToLidarr,
                icon: DeskIcons.plus,
                onPressed: () =>
                    showCatalogueLidarr(context, LidarrArtistTarget(artist)),
              ),
          ],
        ),
      ),
    );
  }
}

class _SongsSection extends StatelessWidget {
  const _SongsSection({required this.songs, this.onSeeAll});

  final List<LibraryItem> songs;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (songs.isEmpty) return const SizedBox.shrink();
    const columns = [SongColumn(label: '', width: 190)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSectionHeader(
          title: s.songs,
          actionLabel: onSeeAll == null ? null : s.seeAll,
          onAction: onSeeAll,
        ),
        const SizedBox(height: 6),
        SongTableColumns(
          columns: columns,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final song in songs.take(
                onSeeAll == null ? songs.length : 5,
              ))
                _SearchSongRow(song: song, queue: songs),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchSongRow extends ConsumerWidget {
  const _SearchSongRow({required this.song, required this.queue});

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
        color: palette.raised,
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
              color: palette.background.withValues(alpha: 0.35),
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
          DeskPressable(
            onPressed: () {
              final mix = ref.read(soundSearchProvider.notifier).mix();
              if (mix == null) return;
              unawaited(
                ref.read(setPlaybackProvider.notifier).playInstantMix(mix),
              );
            },
            label: s.searchMixName(query),
            radius: 24,
            builder: (context, hovered) => Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hovered
                    ? Color.alphaBlend(
                        palette.background.withValues(alpha: 0.12),
                        palette.accent,
                      )
                    : palette.accent,
              ),
              child: DeskIcon(
                DeskIcons.play,
                size: 20,
                color: palette.onAccent,
              ),
            ),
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
        color: palette.raised,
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
