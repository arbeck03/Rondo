import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/quick_search.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The panel under the search field: filters, what the words find while
/// they are typed (or what was opened before), and earlier searches.
class DeskSearchDropdown extends ConsumerWidget {
  const DeskSearchDropdown({
    required this.query,
    required this.highlighted,
    required this.onRunQuery,
    required this.onFillQuery,
    required this.onOpenItem,
    required this.onPlayMatch,
    required this.onClose,
    required this.keepOpenWhile,
    super.key,
  });

  /// The words in the field.
  final String query;

  /// The row the keyboard is on, counted over [entriesOf], or -1.
  final int highlighted;

  /// Runs the query: sets the field, remembers it and opens the results.
  final ValueChanged<String> onRunQuery;

  /// Puts the query in the field without running it.
  final ValueChanged<String> onFillQuery;
  final ValueChanged<LibraryItem> onOpenItem;

  /// Plays a song from the line that was found in its lyrics.
  final ValueChanged<LyricsMatch> onPlayMatch;
  final VoidCallback onClose;

  /// Runs a menu opened from the panel; the panel stays open meanwhile,
  /// though the menu takes the focus from the search field.
  final Future<void> Function(Future<void> Function() menu) keepOpenWhile;

  /// What the arrows walk: the rows, then the earlier searches.
  static List<Object> entriesOf(
    List<LibraryItem> found,
    List<LyricsMatch> lyrics,
    SearchHistory history,
    String query,
  ) => [
    if (query.trim().isEmpty)
      ...history.opened
    else ...[
      ...found,
      ...lyrics.take(quickLyricsRows),
    ],
    ...history.queries,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final history = ref.watch(searchHistoryProvider);
    final filters = ref.watch(searchFiltersProvider);
    final notifier = ref.read(searchHistoryProvider.notifier);
    final images = ref.watch(imageServiceProvider);
    final typing = query.trim().isNotEmpty;
    final results = typing ? ref.watch(quickResultsProvider(query)) : null;
    final rows = typing
        ? results?.valueOrNull ?? const <LibraryItem>[]
        : history.opened;
    final lyrics = typing
        ? ref.watch(shownLyricsMatchesProvider(query))
        : const <LyricsMatch>[];

    void setFilters(SearchFilters next) =>
        ref.read(searchFiltersProvider.notifier).state = next;

    var index = -1;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: DeskMetrics.searchDropdownWidth,
        constraints: const BoxConstraints(maxHeight: 620),
        decoration: BoxDecoration(
          color: palette.elevated,
          borderRadius: BorderRadius.circular(DeskRadius.card),
          border: Border.all(color: palette.divider),
          boxShadow: DeskShadow.floating(palette),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: s.searchOnlyIn,
                explicitChildNodes: true,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    DeskChip(
                      label: s.onThisComputer,
                      pressed: filters.downloaded,
                      onPressed: () => setFilters(
                        filters.copyWith(downloaded: !filters.downloaded),
                      ),
                    ),
                    DeskChip(
                      label: s.lossless,
                      pressed: filters.lossless,
                      onPressed: () => setFilters(
                        filters.copyWith(lossless: !filters.lossless),
                      ),
                    ),
                    DeskChip(
                      label: s.favourites,
                      pressed: filters.favourites,
                      onPressed: () => setFilters(
                        filters.copyWith(favourites: !filters.favourites),
                      ),
                    ),
                    _GenreChip(
                      keepOpenWhile: keepOpenWhile,
                      selected: filters.genre,
                      onChanged: (genre) =>
                          setFilters(filters.copyWith(genre: () => genre)),
                    ),
                    _YearChip(
                      keepOpenWhile: keepOpenWhile,
                      selected: filters.released,
                      onChanged: (released) =>
                          setFilters(filters.copyWith(released: released)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (!typing && rows.isNotEmpty)
                _Header(
                  label: s.recentlyOpened,
                  clearLabel: s.clearAll,
                  onClear: notifier.clearOpened,
                ),
              for (final item in rows)
                _ItemRow(
                  item: item,
                  highlighted: ++index == highlighted,
                  image: images.itemImageOrNull(item, size: 132),
                  onOpen: () => onOpenItem(item),
                  onRemove: typing ? null : () => notifier.removeOpened(item),
                ),
              for (final match in lyrics.take(quickLyricsRows))
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: ++index == highlighted ? palette.raised : null,
                    borderRadius: BorderRadius.circular(DeskRadius.button),
                  ),
                  child: DeskMediaRow(
                    title: match.song.name,
                    subtitle: lyricsLine(s, match),
                    image: images.itemImageOrNull(match.song, size: 132),
                    onPressed: () => onPlayMatch(match),
                    trailing: Text(
                      s.lyrics,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                  ),
                ),
              if (typing && rows.isEmpty && lyrics.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    results?.isLoading ?? false
                        ? s.searching
                        : s.searchNothingFound,
                    style: DeskText.menu.copyWith(color: palette.muted),
                  ),
                ),
              if (!typing && history.isEmpty)
                const SizedBox(height: 150, child: _EmptyHistory()),
              if (history.queries.isNotEmpty) ...[
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  color: palette.divider,
                ),
                _Header(
                  label: s.searchedBefore,
                  clearLabel: s.clearAll,
                  onClear: notifier.clearQueries,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final query in history.queries)
                      _QueryChip(
                        query: query,
                        highlighted: ++index == highlighted,
                        keepOpenWhile: keepOpenWhile,
                        onRun: () => onRunQuery(query),
                        onFill: () => onFillQuery(query),
                        onRemove: () => notifier.removeQuery(query),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                spacing: 12,
                children: [
                  DeskIcon(DeskIcons.search, size: 18, color: palette.muted),
                  Expanded(
                    child: Text(
                      s.searchKeysHint,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        DeskIcon(DeskIcons.search, size: 28, color: palette.muted),
        const SizedBox(height: 10),
        Text(
          s.searchHistoryTitle,
          style: DeskText.bodyStrong.copyWith(color: palette.text),
        ),
        const SizedBox(height: 4),
        Text(
          s.searchHistoryMessage,
          textAlign: TextAlign.center,
          style: DeskText.caption.copyWith(color: palette.muted),
        ),
      ],
    );
  }
}

class _GenreChip extends ConsumerWidget {
  const _GenreChip({
    required this.keepOpenWhile,
    required this.selected,
    required this.onChanged,
  });

  final Future<void> Function(Future<void> Function() menu) keepOpenWhile;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final genres = [
      for (final item
          in ref.watch(genresProvider).valueOrNull?.items ??
              const <LibraryItem>[])
        if (item.name.trim().isNotEmpty) item.name,
    ];
    if (selected case final chosen?
        when !genres.any((g) => g.toLowerCase() == chosen.toLowerCase())) {
      genres.insert(0, chosen);
    }
    return Builder(
      builder: (anchor) => DeskChip(
        label: selected ?? s.genre,
        pressed: selected != null,
        onPressed: () => unawaited(
          keepOpenWhile(
            () => showDeskMenu(
              anchor,
              position: menuAnchorBelow(anchor),
              entries: [
                DeskMenuItem(
                  label: s.anyLabel,
                  checked: selected == null,
                  onSelected: () => onChanged(null),
                ),
                const DeskMenuDivider(),
                for (final genre in genres)
                  DeskMenuItem(
                    label: genre,
                    checked: selected?.toLowerCase() == genre.toLowerCase(),
                    onSelected: () => onChanged(genre),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _YearChip extends StatelessWidget {
  const _YearChip({
    required this.keepOpenWhile,
    required this.selected,
    required this.onChanged,
  });

  final Future<void> Function(Future<void> Function() menu) keepOpenWhile;
  final ReleaseDecade selected;
  final ValueChanged<ReleaseDecade> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Builder(
      builder: (anchor) => DeskChip(
        label: selected == ReleaseDecade.any
            ? s.yearLabel
            : decadeLabel(s, selected),
        pressed: selected != ReleaseDecade.any,
        onPressed: () => unawaited(
          keepOpenWhile(
            () => showDeskMenu(
              anchor,
              position: menuAnchorBelow(anchor),
              entries: [
                for (final decade in ReleaseDecade.values)
                  DeskMenuItem(
                    label: decadeLabel(s, decade),
                    checked: decade == selected,
                    onSelected: () => onChanged(decade),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String decadeLabel(S s, ReleaseDecade decade) => switch (decade) {
  ReleaseDecade.any => s.anyLabel,
  ReleaseDecade.older => s.older,
  _ => decade.label,
};

class _Header extends StatelessWidget {
  const _Header({
    required this.label,
    required this.clearLabel,
    required this.onClear,
  });

  final String label;
  final String clearLabel;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: DeskText.caption.copyWith(
            color: AppPalette.from(context).muted,
          ),
        ),
      ),
      QuietButton(label: clearLabel, onPressed: onClear),
    ],
  );
}

/// An earlier search. A right click changes or forgets it.
class _QueryChip extends StatelessWidget {
  const _QueryChip({
    required this.query,
    required this.highlighted,
    required this.keepOpenWhile,
    required this.onRun,
    required this.onFill,
    required this.onRemove,
  });

  final String query;
  final bool highlighted;
  final Future<void> Function(Future<void> Function() menu) keepOpenWhile;
  final VoidCallback onRun;
  final VoidCallback onFill;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onRun,
      onSecondaryTap: (position) => unawaited(
        keepOpenWhile(
          () => showDeskMenu(
            context,
            position: position,
            width: 170,
            entries: [
              DeskMenuItem(
                label: s.edit,
                icon: DeskIcons.edit,
                onSelected: onFill,
              ),
              DeskMenuItem(
                label: s.remove,
                icon: DeskIcons.close,
                onSelected: onRemove,
              ),
            ],
          ),
        ),
      ),
      builder: (context, hovered) => Container(
        height: 32,
        constraints: const BoxConstraints(maxWidth: 260),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: hovered || highlighted
              ? Color.alphaBlend(hoverFill(palette), palette.raised)
              : palette.raised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: highlighted ? palette.accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            query,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DeskText.chip.copyWith(color: palette.text),
          ),
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.highlighted,
    required this.image,
    required this.onOpen,
    required this.onRemove,
  });

  final LibraryItem item;
  final bool highlighted;
  final ImageProvider? image;
  final VoidCallback onOpen;

  /// Null for a find: only what was opened before can be forgotten.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final song = item.kind == ItemKind.song;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlighted ? palette.raised : null,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: DeskMediaRow(
        title: item.name,
        subtitle: searchDetail(s, item),
        image: image,
        circle: item.kind == ItemKind.artist,
        onPressed: onOpen,
        trailing: onRemove != null
            ? DeskIconButton(
                icon: DeskIcons.close,
                label: s.removeItem(item.name),
                size: 32,
                iconSize: 14,
                color: palette.muted,
                onPressed: onRemove,
              )
            : highlighted || song
            ? Text(
                highlighted ? s.enterKey : formatDuration(item.duration),
                style: DeskText.time.copyWith(
                  fontSize: highlighted ? 12 : 14,
                  color: palette.muted,
                ),
              )
            : null,
      ),
    );
  }
}

/// The line of a song's lyrics that was found, and when it is sung.
String lyricsLine(S s, LyricsMatch match) => match.at == null
    ? s.lyricLine(match.line)
    : s.lyricLineAt(match.line, formatDuration(match.at!));

/// "Album, Marlow Vance, 2019".
String searchDetail(S s, LibraryItem item, {bool year = false}) => [
  switch (item.kind) {
    ItemKind.album => s.album,
    ItemKind.artist => s.artist,
    ItemKind.playlist => s.playlist,
    ItemKind.song => s.song,
    _ => '',
  },
  if (item.kind == ItemKind.song)
    item.artistLabel
  else if (item.kind == ItemKind.album)
    item.albumArtist ?? item.artistLabel,
  if (year && (item.productionYear ?? 0) > 0) '${item.productionYear}',
].where((part) => part.isNotEmpty).join(', ');
