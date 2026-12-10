import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Search before anything is typed (`B-SearchHistory`): quick filters, the
/// recent searches and what was recently opened from results.
class SearchHistorySliver extends ConsumerWidget {
  const SearchHistorySliver({required this.onQueryPicked, super.key});

  /// Puts a recent search into the field. `run` is true when the row itself
  /// was tapped (search now), false for the fill-in arrow (keep typing).
  final void Function(String query, {required bool run}) onQueryPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(searchHistoryProvider);
    final notifier = ref.read(searchHistoryProvider.notifier);

    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(child: SearchQuickFilters()),
        if (history.isEmpty)
          const SliverToBoxAdapter(
            child: SizedBox(
              height: 320,
              child: StateMessage(
                icon: Icons.search,
                title: 'Search everything',
                message: 'Playlists, albums, artists and songs.',
              ),
            ),
          ),
        if (history.queries.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _Header(
              'Recent searches',
              onClear: notifier.clearQueries,
            ),
          ),
          SliverList.builder(
            itemCount: history.queries.length,
            itemBuilder: (context, index) {
              final query = history.queries[index];
              return _QueryRow(
                query: query,
                onTap: () => onQueryPicked(query, run: true),
                onFillIn: () => onQueryPicked(query, run: false),
                onRemove: () => notifier.removeQuery(query),
              );
            },
          ),
        ],
        if (history.opened.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                top: history.queries.isEmpty ? 0 : 8,
              ),
              child: _Header(
                'Recently opened',
                onClear: notifier.clearOpened,
              ),
            ),
          ),
          SliverList.builder(
            itemCount: history.opened.length,
            itemBuilder: (context, index) {
              final item = history.opened[index];
              return _OpenedRow(
                item: item,
                image: ref.read(imageServiceProvider).itemImage(item),
                onTap: () => _open(context, ref, item),
                onRemove: () => notifier.removeOpened(item),
              );
            },
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }

  void _open(BuildContext context, WidgetRef ref, LibraryItem item) {
    switch (item.kind) {
      case ItemKind.album:
        openSearchResult(context, ref, ItemList.albums, item);
      case ItemKind.artist:
        openSearchResult(context, ref, ItemList.artists, item);
      case ItemKind.playlist:
        openSearchResult(context, ref, ItemList.playlists, item);
      case ItemKind.song:
        playSearchSong(ref, item, [item]);
      default:
        break;
    }
  }
}

/// `Recent searches` / `Recently opened` with a muted Clear all.
class _Header extends StatelessWidget {
  const _Header(this.title, {required this.onClear});

  final String title;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: RondoText.sectionTitle.copyWith(color: p.text),
              ),
            ),
          ),
          TextButton(
            onPressed: onClear,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              foregroundColor: p.muted,
            ),
            child: Text('Clear all', style: RondoText.label),
          ),
        ],
      ),
    );
  }
}

class _QueryRow extends StatelessWidget {
  const _QueryRow({
    required this.query,
    required this.onTap,
    required this.onFillIn,
    required this.onRemove,
  });

  final String query;
  final VoidCallback onTap;
  final VoidCallback onFillIn;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            const SizedBox(width: 4),
            RondoIcon(RondoIcons.clock, size: 18, color: p.muted),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                query,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RondoText.rowTitle.copyWith(color: p.text),
              ),
            ),
            _IconButton(
              icon: RondoIcons.fillIn,
              size: 18,
              tooltip: 'Put “$query” in the search field',
              onPressed: onFillIn,
            ),
            _IconButton(
              icon: RondoIcons.close,
              size: 16,
              tooltip: 'Remove “$query” from history',
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _OpenedRow extends StatelessWidget {
  const _OpenedRow({
    required this.item,
    required this.image,
    required this.onTap,
    required this.onRemove,
  });

  final LibraryItem item;
  final ImageProvider? image;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  String get _subtitle {
    final artist = item.albumArtist ?? item.artistLabel;
    return switch (item.kind) {
      ItemKind.album => artist.isEmpty ? 'Album' : 'Album · $artist',
      ItemKind.artist => 'Artist',
      ItemKind.playlist => 'Playlist',
      ItemKind.song =>
        item.artistLabel.isEmpty ? 'Song' : 'Song · ${item.artistLabel}',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final isArtist = item.kind == ItemKind.artist;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            const SizedBox(width: 4),
            CoverArt(
              size: 44,
              image: image,
              radius: isArtist ? 22 : null,
              placeholderIcon: switch (item.kind) {
                ItemKind.artist => Icons.person_outline,
                ItemKind.playlist => Icons.queue_music,
                ItemKind.song => Icons.music_note_outlined,
                _ => Icons.album_outlined,
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TitleLines(
                title: item.name,
                subtitle: _subtitle,
                titleStyle: RondoText.rowTitleStrong,
                titleColor: p.text,
              ),
            ),
            _IconButton(
              icon: RondoIcons.close,
              size: 16,
              tooltip: 'Remove ${item.name} from history',
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.size,
    required this.tooltip,
    required this.onPressed,
  });

  final RondoIcons icon;
  final double size;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    padding: EdgeInsets.zero,
    icon: RondoIcon(icon, size: size, color: AppPalette.from(context).muted),
  );
}
