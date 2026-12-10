import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_sheet.dart';

/// A sideways row of 36 px chips, 52 px tall, edge to edge.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children, this.height = 52});

  final List<Widget> children;
  final double height;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
    child: SizedBox(
      height: height,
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

/// The quick filters over the search history (`B-SearchHistory`):
/// Downloaded, Lossless, Favourites and a Genre menu.
class SearchQuickFilters extends ConsumerWidget {
  const SearchQuickFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(searchFiltersProvider);
    final notifier = ref.read(searchFiltersProvider.notifier);
    return _ChipRow(
      children: [
        RondoChip(
          animated: false,
          label: 'Downloaded',
          leadingIcon: RondoIcons.download,
          selected: filters.downloaded,
          onTap: () => notifier.state = filters.copyWith(
            downloaded: !filters.downloaded,
          ),
        ),
        RondoChip(
          animated: false,
          label: 'Lossless',
          selected: filters.lossless,
          onTap: () =>
              notifier.state = filters.copyWith(lossless: !filters.lossless),
        ),
        RondoChip(
          animated: false,
          label: 'Favourites',
          selected: filters.favourites,
          onTap: () => notifier.state = filters.copyWith(
            favourites: !filters.favourites,
          ),
        ),
        RondoChip(
          animated: false,
          label: filters.genre ?? 'Genre',
          selected: filters.genre != null,
          trailingIcon: RondoIcons.chevronDown,
          onTap: () => showSearchFilterSheet(context),
        ),
      ],
    );
  }
}

/// Above the results (`B-SearchFiltered`): the type tabs, then the filters
/// (the sheet button, active filters with a cross, quick toggles), then a
/// summary with Clear filters while any filter is on.
class SearchFilterBar extends ConsumerWidget {
  const SearchFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final toggles = <Widget>[
      if (!filters.downloaded)
        RondoChip(
          animated: false,
          label: 'Downloaded',
          leadingIcon: RondoIcons.download,
          onTap: () => set(filters.copyWith(downloaded: true)),
        ),
      if (!filters.lossless)
        RondoChip(
          animated: false,
          label: 'Lossless',
          onTap: () => set(filters.copyWith(lossless: true)),
        ),
      if (!filters.favourites)
        RondoChip(
          animated: false,
          label: 'Favourites',
          onTap: () => set(filters.copyWith(favourites: true)),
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
                label: value.label,
                selected: value == scope,
                onTap: () =>
                    ref.read(searchScopeProvider.notifier).state = value,
              ),
          ],
        ),
        _ChipRow(
          height: 48,
          children: [
            RondoChip(
              animated: false,
              label: filters.isActive
                  ? 'Filters · ${filters.count}'
                  : 'Filters',
              leadingIcon: RondoIcons.sliders,
              onTap: () => showSearchFilterSheet(context),
            ),
            ...active,
            ...toggles,
          ],
        ),
        if (filters.isActive)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.divider)),
            ),
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _summary(ref, scope, filters),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.groupLabel.copyWith(color: p.muted),
                    ),
                  ),
                  TextButton(
                    onPressed: () => set(const SearchFilters()),
                    style: TextButton.styleFrom(
                      foregroundColor: p.accent,
                      minimumSize: const Size(44, 40),
                    ),
                    child: Text('Clear filters', style: RondoText.chip),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  String _summary(WidgetRef ref, SearchScope scope, SearchFilters filters) {
    final count = searchShownCount(ref, scope);
    return [
      if (count != null) '$count ${scope.noun(count)}',
      ...filters.labels,
    ].join(' · ');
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
