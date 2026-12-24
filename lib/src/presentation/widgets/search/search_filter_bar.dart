import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_sheet.dart';

/// A sideways row of chips, edge to edge.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
    child: SizedBox(
      // 48 px to touch, more when the letters are larger.
      height: MediaQuery.textScalerOf(context).scale(20) + 32,
      // No overscroll stretch: it squashed the chips at the row's ends.
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        // The page has 16 px side padding already; the row bleeds to the edge
        // so chips scroll under it, and starts back at 16 px.
        clipBehavior: Clip.none,
        padding: EdgeInsets.zero,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) => children[index],
      ),
    ),
  );
}

String _scopeLabel(S s, SearchScope scope) => switch (scope) {
  SearchScope.all => s.searchAll,
  SearchScope.songs => s.songs,
  SearchScope.albums => s.albums,
  SearchScope.artists => s.artists,
  SearchScope.lyrics => s.lyrics,
  SearchScope.playlists => s.playlists,
};

/// Above the results (board `Results`): the kinds of results, then the
/// filters behind the last chip. Filters that are on get a row of their own,
/// each with a cross, and a line that says what is left.
class SearchFilterBar extends ConsumerWidget {
  const SearchFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final scope = ref.watch(searchScopeProvider);
    final filters = ref.watch(searchFiltersProvider);
    final notifier = ref.read(searchFiltersProvider.notifier);
    void set(SearchFilters next) => notifier.state = next;

    final active = <Widget>[
      if (filters.downloaded)
        _ActiveChip(
          label: 'Downloaded',
          onRemove: () => set(filters.copyWith(downloaded: false)),
        ),
      if (filters.favourites)
        _ActiveChip(
          label: 'Favourites',
          onRemove: () => set(filters.copyWith(favourites: false)),
        ),
      if (filters.lossless)
        _ActiveChip(
          label: 'Lossless',
          onRemove: () => set(filters.copyWith(lossless: false)),
        ),
      if (filters.genre case final genre?)
        _ActiveChip(
          label: genre,
          onRemove: () => set(filters.copyWith(genre: () => null)),
        ),
      if (filters.released != ReleaseDecade.any)
        _ActiveChip(
          label: filters.released.label,
          onRemove: () => set(filters.copyWith(released: ReleaseDecade.any)),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChipRow(
          children: [
            for (final value in SearchScope.values)
              RondoChip(
                animated: false,
                label: _scopeLabel(s, value),
                selected: value == scope,
                onTap: () =>
                    ref.read(searchScopeProvider.notifier).state = value,
              ),
            // Lyrics come from the phone, without the details to filter by.
            if (scope != SearchScope.lyrics)
              RondoChip(
                animated: false,
                label: filters.isActive
                    ? s.searchFiltersOn(filters.count)
                    : s.searchFilters,
                leadingIcon: RondoIcons.sliders,
                onTap: () => showSearchFilterSheet(context),
              ),
          ],
        ),
        if (filters.isActive && scope != SearchScope.lyrics) ...[
          _ChipRow(children: active),
          Row(
            children: [
              Expanded(
                child: Text(
                  _summary(ref, scope, filters),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.caption.copyWith(color: p.muted),
                ),
              ),
              TextAction(
                label: 'Clear filters',
                onPressed: () => set(const SearchFilters()),
              ),
            ],
          ),
        ],
      ],
    );
  }

  String _summary(WidgetRef ref, SearchScope scope, SearchFilters filters) {
    final count = searchShownCount(ref, scope);
    return [
      if (count != null) '$count ${scope.noun(count)}',
      ...filters.labels,
    ].join(', ');
  }
}

/// How many results the scope shows after the filters; null while loading.
int? searchShownCount(WidgetRef ref, SearchScope scope) {
  final categories = switch (scope.category) {
    final category? => [category],
    null => searchCategories,
  };
  var total = 0;
  for (final category in categories) {
    final filtered = ref.watch(filteredSearchItemsProvider(category));
    final value = filtered.valueOrNull;
    if (value == null) {
      if (filtered.isLoading) return null;
      continue;
    }
    total += value.shown.length;
  }
  return total;
}

/// How many results the filters hid in the scope.
int searchHiddenCount(WidgetRef ref, SearchScope scope) {
  final categories = switch (scope.category) {
    final category? => [category],
    null => searchCategories,
  };
  return categories.fold(
    0,
    (sum, category) =>
        sum +
        (ref.watch(filteredSearchItemsProvider(category)).valueOrNull?.hidden ??
            0),
  );
}

/// An active filter: accent, with a cross that removes it.
class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => RondoChip(
    animated: false,
    label: label,
    selected: true,
    trailingIcon: RondoIcons.close,
    semanticLabel: 'Remove filter $label',
    onTap: onRemove,
  );
}

/// Under filtered results: how many more match without the filters, and a
/// button that clears them.
class SearchHiddenNotice extends ConsumerWidget {
  const SearchHiddenNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(searchFiltersProvider);
    if (!filters.isActive) return const SizedBox.shrink();
    final scope = ref.watch(searchScopeProvider);
    final hidden = searchHiddenCount(ref, scope);
    if (hidden == 0) return const SizedBox.shrink();
    final p = AppPalette.from(context);
    final query = ref.watch(searchProvider)?.trim() ?? '';
    final noun = scope == SearchScope.all ? 'results' : scope.noun(hidden);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$hidden more $noun match “$query” without filters.',
                style: RondoText.groupLabel.copyWith(
                  color: p.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            RondoChip(
              animated: false,
              label: 'Show all',
              onTap: () => ref.read(searchFiltersProvider.notifier).state =
                  const SearchFilters(),
            ),
          ],
        ),
      ),
    );
  }
}
