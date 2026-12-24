import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Search before anything is typed (board `Search`): what was looked for,
/// then what was opened from results.
class SearchHistorySliver extends ConsumerWidget {
  const SearchHistorySliver({required this.onQueryPicked, super.key});

  /// Puts a recent search into the field. `run` is true when the row itself
  /// was tapped (search now), false when it was held (keep typing).
  final void Function(String query, {required bool run}) onQueryPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final history = ref.watch(searchHistoryProvider);
    final notifier = ref.read(searchHistoryProvider.notifier);

    return SliverMainAxisGroup(
      slivers: [
        if (history.isEmpty)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 320,
              child: StateMessage(
                horizontalPadding: 0,
                icon: RondoIcons.search,
                title: s.searchEverything,
                message: s.searchEverythingBody,
              ),
            ),
          ),
        if (history.queries.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionHeader(
              s.lookingFor,
              horizontalPadding: 0,
              topMargin: 0,
              actionLabel: s.clearAll,
              onAction: notifier.clearQueries,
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
                top: history.queries.isEmpty ? 0 : 4,
              ),
              child: SectionHeader(
                s.recentlyOpened,
                horizontalPadding: 0,
                actionLabel: s.clearAll,
                onAction: notifier.clearOpened,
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
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            // Holding it puts the words in the field, to go on typing.
            onLongPress: onFillIn,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                children: [
                  RondoIcon(RondoIcons.clock, size: 20, color: p.muted),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      query,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.rowTitle.copyWith(color: p.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        RondoIconButton(
          icon: RondoIcons.close,
          label: S.of(context).forgetNamed(query),
          size: 18,
          color: p.muted,
          onPressed: onRemove,
        ),
      ],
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

  String _subtitle(S s) {
    final artist = item.albumArtist ?? item.artistLabel;
    final kind = switch (item.kind) {
      ItemKind.album => s.kindAlbum,
      ItemKind.artist => s.kindArtist,
      ItemKind.playlist => s.kindPlaylist,
      _ => s.kindSong,
    };
    return switch (item.kind) {
      ItemKind.album ||
      ItemKind.song when artist.isNotEmpty => '$kind, $artist',
      _ => kind,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return ListRow(
      title: item.name,
      subtitle: _subtitle(s),
      horizontalPadding: 0,
      leading: CoverArt(
        size: 46,
        image: image,
        radius: item.kind == ItemKind.artist ? 23 : 8,
      ),
      trailing: RondoIconButton(
        icon: RondoIcons.close,
        label: s.forgetNamed(item.name),
        size: 18,
        color: p.muted,
        onPressed: onRemove,
      ),
      onTap: onTap,
    );
  }
}
