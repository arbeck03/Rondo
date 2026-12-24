import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The panel under the search field (`D-SearchDrop`): quick filters, recent
/// searches and what was opened from them.
class DeskSearchDropdown extends ConsumerWidget {
  const DeskSearchDropdown({
    required this.highlighted,
    required this.onRunQuery,
    required this.onFillQuery,
    required this.onOpenItem,
    required this.onClose,
    required this.keepOpenWhile,
    super.key,
  });

  /// The row the keyboard is on: recent searches, then opened items, or -1.
  final int highlighted;

  /// Runs the query: sets the field, remembers it and opens the results.
  final ValueChanged<String> onRunQuery;

  /// Puts the query in the field without running it.
  final ValueChanged<String> onFillQuery;
  final ValueChanged<LibraryItem> onOpenItem;
  final VoidCallback onClose;

  /// Runs a menu opened from the panel; the panel stays open meanwhile,
  /// though the menu takes the focus from the search field.
  final Future<void> Function(Future<void> Function() menu) keepOpenWhile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final history = ref.watch(searchHistoryProvider);
    final filters = ref.watch(searchFiltersProvider);
    final notifier = ref.read(searchHistoryProvider.notifier);
    final images = ref.watch(imageServiceProvider);
    final empty = history.isEmpty;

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Label(s.searchOnlyIn),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        DeskChip(
                          label: s.downloaded,
                          icon: DeskIcons.download,
                          pressed: filters.downloaded,
                          onPressed: () => setFilters(
                            filters.copyWith(
                              downloaded: !filters.downloaded,
                            ),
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
                      ],
                    ),
                    if (!empty) ...[
                      if (history.queries.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _Header(
                          label: s.recentSearches,
                          clearLabel: s.clearAll,
                          onClear: notifier.clearQueries,
                        ),
                        for (final query in history.queries)
                          _QueryRow(
                            query: query,
                            highlighted: ++index == highlighted,
                            onRun: () => onRunQuery(query),
                            onFill: () => onFillQuery(query),
                            onRemove: () => notifier.removeQuery(query),
                          ),
                      ],
                      if (history.opened.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _Header(
                          label: s.recentlyOpened,
                          clearLabel: s.clearAll,
                          onClear: notifier.clearOpened,
                        ),
                        for (final item in history.opened)
                          _OpenedRow(
                            item: item,
                            highlighted: ++index == highlighted,
                            image: images.itemImageOrNull(item, size: 80),
                            onOpen: () => onOpenItem(item),
                            onRemove: () => notifier.removeOpened(item),
                          ),
                      ],
                    ] else ...[
                      const SizedBox(height: 18),
                      const SizedBox(height: 150, child: _EmptyHistory()),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: palette.divider)),
              ),
              child: Row(
                spacing: 6,
                children: [
                  const KeyCap('↑'),
                  const KeyCap('↓'),
                  Text(
                    s.searchMove,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                  const SizedBox(width: 6),
                  const KeyCap('Enter'),
                  Text(
                    s.searchOpen,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                  const SizedBox(width: 6),
                  const KeyCap('Esc'),
                  Text(
                    s.close,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
          ],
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
        trailing: DeskIcons.chevronDown,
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

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Text(
      text,
      style: DeskText.overline.copyWith(color: palette.muted),
    );
  }
}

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
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 4),
      child: Row(
        children: [
          Expanded(child: _Label(label)),
          DeskPressable(
            onPressed: onClear,
            radius: 6,
            builder: (context, hovered) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                clearLabel,
                style: DeskText.caption.copyWith(
                  color: hovered ? palette.text : palette.muted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueryRow extends StatelessWidget {
  const _QueryRow({
    required this.query,
    required this.highlighted,
    required this.onRun,
    required this.onFill,
    required this.onRemove,
  });

  final String query;
  final bool highlighted;
  final VoidCallback onRun;
  final VoidCallback onFill;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: highlighted ? hoverFill(palette) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: DeskPressable(
              onPressed: onRun,
              label: query,
              radius: 8,
              builder: (context, hovered) => Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: hovered && !highlighted ? hoverFill(palette) : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    DeskIcon(DeskIcons.clock, size: 17, color: palette.muted),
                    Expanded(
                      child: Text(
                        query,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.menu.copyWith(color: palette.text),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          DeskIconButton(
            icon: DeskIcons.useQuery,
            label: s.edit,
            size: 32,
            iconSize: 15,
            radius: 6,
            color: palette.muted,
            onPressed: onFill,
          ),
          DeskIconButton(
            icon: DeskIcons.close,
            label: s.remove,
            size: 32,
            iconSize: 14,
            radius: 6,
            color: palette.muted,
            onPressed: onRemove,
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}

class _OpenedRow extends StatelessWidget {
  const _OpenedRow({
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
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final kind = switch (item.kind) {
      ItemKind.album => s.album,
      ItemKind.artist => s.artist,
      ItemKind.playlist => s.playlist,
      ItemKind.song => s.song,
      _ => '',
    };
    final detail = [
      kind,
      if (item.kind == ItemKind.song)
        item.artistLabel
      else if (item.albumArtist case final artist? when artist.isNotEmpty)
        artist,
    ].where((part) => part.isNotEmpty).join(' · ');
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: highlighted ? hoverFill(palette) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: DeskPressable(
              onPressed: onOpen,
              label: item.name,
              radius: 8,
              builder: (context, hovered) => Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: hovered && !highlighted ? hoverFill(palette) : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    DeskCover(size: 32, image: image),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DeskText.menu.copyWith(color: palette.text),
                          ),
                          if (detail.isNotEmpty)
                            Text(
                              detail,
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
          ),
          DeskIconButton(
            icon: DeskIcons.close,
            label: s.remove,
            size: 32,
            iconSize: 14,
            radius: 6,
            color: palette.muted,
            onPressed: onRemove,
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}
