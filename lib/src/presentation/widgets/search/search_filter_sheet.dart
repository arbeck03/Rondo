import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';

/// Opens the search filters (`B-SearchFilterSheet`). Changes apply at once;
/// the button at the bottom only closes the sheet.
Future<void> showSearchFilterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppPalette.from(context).surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(
        maxWidth: 640,
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      clipBehavior: Clip.antiAlias,
      builder: (context) => const SearchFilterSheet(),
    );

class SearchFilterSheet extends ConsumerStatefulWidget {
  const SearchFilterSheet({super.key});

  /// Genre chips shown before More.
  static const genresShown = 5;

  @override
  ConsumerState<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends ConsumerState<SearchFilterSheet> {
  bool _allGenres = false;

  /// Genres of the current results first, most common first, then the rest
  /// of the library's genres by name.
  List<String> _genres() {
    final counts = <String, int>{};
    for (final category in [ItemList.songs, ItemList.albums]) {
      final items =
          ref.watch(searchItemsProvider(category)).valueOrNull?.items ??
          const [];
      for (final item in items) {
        for (final genre in item.genres) {
          if (genre.trim().isEmpty) continue;
          counts.update(genre, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    final fromResults = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    final seen = {for (final g in fromResults) g.toLowerCase()};
    final library =
        ref.watch(genresProvider).valueOrNull?.items.map((g) => g.name) ??
        const <String>[];
    final rest = [
      for (final name in library)
        if (name.trim().isNotEmpty && seen.add(name.toLowerCase())) name,
    ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [...fromResults, ...rest];
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final filters = ref.watch(searchFiltersProvider);
    final notifier = ref.read(searchFiltersProvider.notifier);
    void set(SearchFilters next) => notifier.state = next;

    final genres = _genres();
    final selectedGenre = filters.genre;
    var shownGenres = _allGenres
        ? genres
        : genres.take(SearchFilterSheet.genresShown).toList();
    if (selectedGenre != null &&
        !shownGenres.any(
          (g) => g.toLowerCase() == selectedGenre.toLowerCase(),
        )) {
      shownGenres = [selectedGenre, ...shownGenres];
    }

    final query = ref.watch(searchProvider)?.trim() ?? '';
    final scope = ref.watch(searchScopeProvider);
    final count = query.isEmpty ? null : searchShownCount(ref, scope);

    Widget groupLabel(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Text(
        text,
        style: RondoText.label.copyWith(color: p.muted),
      ),
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Filters',
                        style: RondoText.heroTitle.copyWith(
                          color: p.text,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: filters.isActive
                        ? () => set(const SearchFilters())
                        : null,
                    style: TextButton.styleFrom(
                      foregroundColor: p.accent,
                      minimumSize: const Size(44, 44),
                    ),
                    child: Text('Reset', style: RondoText.button),
                  ),
                ],
              ),
            ),
            groupLabel('Show only'),
            SettingsSwitch(
              title: 'Downloaded',
              subtitle: 'Plays without a connection',
              value: filters.downloaded,
              onChanged: (on) => set(filters.copyWith(downloaded: on)),
            ),
            SettingsSwitch(
              title: 'Favourites',
              subtitle: 'Songs, albums and artists you starred',
              value: filters.favourites,
              onChanged: (on) => set(filters.copyWith(favourites: on)),
            ),
            SettingsSwitch(
              title: 'Lossless',
              subtitle: 'FLAC, ALAC and WAV',
              value: filters.lossless,
              onChanged: (on) => set(filters.copyWith(lossless: on)),
            ),
            groupLabel('Genre'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  RondoChip(
                    animated: false,
                    label: 'Any',
                    selected: selectedGenre == null,
                    onTap: () => set(filters.copyWith(genre: () => null)),
                  ),
                  for (final genre in shownGenres)
                    RondoChip(
                      animated: false,
                      label: genre,
                      selected:
                          genre.toLowerCase() == selectedGenre?.toLowerCase(),
                      onTap: () => set(filters.copyWith(genre: () => genre)),
                    ),
                  if (genres.length > SearchFilterSheet.genresShown)
                    RondoChip(
                      animated: false,
                      label: _allGenres ? 'Fewer' : 'More',
                      trailingIcon: RondoIcons.chevronDown,
                      onTap: () => setState(() => _allGenres = !_allGenres),
                    ),
                ],
              ),
            ),
            groupLabel('Released'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final decade in ReleaseDecade.values)
                    RondoChip(
                      animated: false,
                      label: decade.label,
                      selected: filters.released == decade,
                      onTap: () => set(filters.copyWith(released: decade)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: PrimaryButton(
                label: count == null
                    ? 'Done'
                    : 'Show $count ${scope.noun(count)}',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
