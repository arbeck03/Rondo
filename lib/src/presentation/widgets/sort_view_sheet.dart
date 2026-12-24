import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// "Albums", as a tab and in a title.
String itemListLabel(S s, ItemList list) => switch (list) {
  ItemList.albums => s.albums,
  ItemList.artists => s.artists,
  ItemList.playlists => s.playlists,
  ItemList.songs => s.songs,
  ItemList.genres => s.genres,
};

/// The name of an order in a list of choices.
String sortLabel(S s, EntityFilter sort) => switch (sort) {
  EntityFilter.sortName => s.sortName,
  EntityFilter.albumArtist => s.sortArtist,
  EntityFilter.dateCreated => s.sortNewest,
  EntityFilter.dateLastContentAdded => s.sortRecentlyUpdated,
  EntityFilter.dateLiked => s.sortLiked,
  EntityFilter.random => s.sortRandom,
  EntityFilter.rating => s.sortRating,
  EntityFilter.releaseYear => s.sortReleaseYear,
  EntityFilter.longestSincePlayed => s.sortLongestSincePlayed,
  EntityFilter.playCount => s.sortMostPlayed,
  EntityFilter.albumCount => s.sortMostAlbums,
};

/// The order a list is in now, above it ("Newest first", "By name").
String currentSortLabel(S s, Filter filter) {
  final turned = filter.desc != filter.orderBy.defaultDescending;
  return switch (filter.orderBy) {
    EntityFilter.sortName => turned ? s.sortByNameReversed : s.sortByName,
    EntityFilter.albumArtist =>
      turned ? s.sortByArtistReversed : s.sortByArtist,
    EntityFilter.dateCreated => turned ? s.sortOldest : s.sortNewest,
    EntityFilter.dateLastContentAdded =>
      turned ? s.sortUpdatedReversed : s.sortRecentlyUpdated,
    EntityFilter.dateLiked => turned ? s.sortLikedReversed : s.sortLiked,
    EntityFilter.random => s.sortInRandomOrder,
    EntityFilter.rating => turned ? s.sortByRatingReversed : s.sortByRating,
    EntityFilter.releaseYear => turned ? s.sortByYearReversed : s.sortByYear,
    EntityFilter.longestSincePlayed =>
      turned ? s.sortRecentlyPlayed : s.sortLongestSincePlayed,
    EntityFilter.playCount => turned ? s.sortLeastPlayed : s.sortMostPlayed,
    EntityFilter.albumCount => turned ? s.sortFewestAlbums : s.sortMostAlbums,
  };
}

/// How a Library tab looks and is ordered, and what it leaves out.
/// [onSort] stores the order.
Future<void> showSortViewSheet(
  BuildContext context, {
  required ItemList list,
  required ValueChanged<Filter> onSort,
}) => showRondoSheet<void>(
  context,
  builder: (_) => SortViewSheet(list: list, onSort: onSort),
);

class SortViewSheet extends ConsumerWidget {
  const SortViewSheet({required this.list, required this.onSort, super.key});

  final ItemList list;
  final ValueChanged<Filter> onSort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final what = itemListLabel(s, list).toLowerCase();
    final filter = ref.watch(filterProvider);
    final capabilities = ref.watch(serverCapabilitiesProvider);
    final layouts = list.layouts;
    final narrowed = ref.watch(libraryFilterProvider(list));
    final narrow = ref.read(libraryFilterProvider(list).notifier);
    final scopes = capabilities.artistScopes;
    final canSave = switch (list) {
      ItemList.albums || ItemList.playlists || ItemList.songs => true,
      ItemList.artists || ItemList.genres => false,
    };

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 34),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(layouts.length > 1 ? s.showAs(what) : s.orderOf(what)),
            if (layouts.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                child: _LayoutChoices(list: list),
              ),
            if (layouts.length > 1) _heading(context, s.order),
            for (final sort in list.sortOptions(
              albumRatingSort: capabilities.albumRatingSort,
              albumCountSort: capabilities.albumCountSort,
            ))
              RadioRow(
                label: sort == filter.orderBy && sort != EntityFilter.random
                    ? _chosenLabel(s, filter)
                    : sortLabel(s, sort),
                selected: sort == filter.orderBy,
                onTap: () => onSort(
                  Filter(orderBy: sort, desc: sort.defaultDescending),
                ),
                trailing: sort == filter.orderBy && sort != EntityFilter.random
                    ? RondoIconButton(
                        icon: filter.desc
                            ? RondoIcons.chevronDown
                            : RondoIcons.chevronUp,
                        label: s.reverseOrder,
                        color: p.muted,
                        onPressed: () =>
                            onSort(filter.copyWith(desc: !filter.desc)),
                      )
                    : null,
              ),
            if (list == ItemList.artists && scopes.length > 1) ...[
              const SheetDivider(),
              _heading(context, s.whichArtists),
              for (final scope in ArtistScope.values)
                if (scopes.contains(scope))
                  RadioRow(
                    label: scope == ArtistScope.albumArtists
                        ? s.albumArtistsOnly
                        : s.allArtists,
                    selected: ref.watch(effectiveArtistScopeProvider) == scope,
                    onTap: () => ref
                        .read(appSettingsProvider.notifier)
                        .setValue(AppSetting.artistBrowseScope, scope.name),
                  ),
            ],
            if (canSave) ...[
              const SheetDivider(),
              SettingsSwitch(
                title: s.onlyOnThisPhone,
                value: narrowed.onPhone,
                onChanged: (value) =>
                    narrow.state = narrowed.copyWith(onPhone: value),
              ),
            ],
            if (list == ItemList.albums)
              SettingsSwitch(
                title: s.onlyUnfinishedAlbums,
                subtitle: s.onlyUnfinishedAlbumsNote,
                value: narrowed.unfinished,
                onChanged: (value) =>
                    narrow.state = narrowed.copyWith(unfinished: value),
              ),
          ],
        ),
      ),
    );
  }

  /// The plain name, or what the order became after turning it around.
  String _chosenLabel(S s, Filter filter) =>
      filter.desc == filter.orderBy.defaultDescending
      ? sortLabel(s, filter.orderBy)
      : currentSortLabel(s, filter);

  Widget _heading(BuildContext context, String text) => GroupLabel(
    text,
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
  );
}

class _LayoutChoices extends ConsumerWidget {
  const _LayoutChoices({required this.list});

  final ItemList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final current = ref.watch(browseLayoutOfProvider(list));
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final layout in BrowseLayout.values)
            if (list.layouts.contains(layout))
              Expanded(
                child: Semantics(
                  button: true,
                  selected: layout == current,
                  child: Material(
                    color: layout == current ? p.text : p.raised,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        ref
                            .read(appSettingsProvider.notifier)
                            .setBrowseLayout(list, layout);
                        unawaited(Navigator.of(context).maybePop());
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 84),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 8,
                            children: [
                              RondoIcon(
                                switch (layout) {
                                  BrowseLayout.cards => RondoIcons.grid,
                                  BrowseLayout.wall => RondoIcons.image,
                                  BrowseLayout.rows => RondoIcons.lines,
                                },
                                size: 24,
                                color: layout == current
                                    ? p.background
                                    : p.text,
                              ),
                              Text(
                                switch (layout) {
                                  BrowseLayout.cards => s.viewCovers,
                                  BrowseLayout.wall => s.viewWall,
                                  BrowseLayout.rows => s.viewList,
                                },
                                textAlign: TextAlign.center,
                                style: RondoText.chip.copyWith(
                                  color: layout == current
                                      ? p.background
                                      : p.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
