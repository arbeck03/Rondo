import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/album_view.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Things side by side that scroll sideways. As tall as the tallest, so
/// large letters fit.
class SideScroller extends StatelessWidget {
  const SideScroller({required this.children, this.gap = 14, super.key});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gap,
      children: children,
    ),
  );
}

/// A titled row of albums or playlists ("You play these most"), with "See
/// all" when there are more than fit.
class CoverRow extends ConsumerWidget {
  const CoverRow({
    required this.title,
    required this.items,
    this.note,
    this.size = 150,
    this.limit = 12,
    this.onLike,
    this.showArtist = true,
    super.key,
  });

  final String title;
  final String? note;
  final List<LibraryItem> items;
  final double size;
  final int limit;
  final bool showArtist;
  final Future<void> Function(LibraryItem item)? onLike;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) return const SizedBox.shrink();
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title,
          actionLabel: items.length > 3 ? s.seeAll : null,
          onAction: () => openItemGrid(context, title: title, items: items),
        ),
        if (note case final note?)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              note,
              style: RondoText.chip.copyWith(
                fontWeight: FontWeight.w400,
                color: AppPalette.from(context).muted,
              ),
            ),
          ),
        SideScroller(
          children: [
            for (final item in items.take(limit))
              SizedBox(
                width: size,
                height: LibraryItemCover.heightOf(context, size),
                child: LibraryItemCover(
                  item: item,
                  showArtist: showArtist,
                  onLike: onLike,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// An album or playlist as a cover that opens it, with its menu on a hold.
class LibraryItemCover extends ConsumerWidget {
  const LibraryItemCover({
    required this.item,
    this.showArtist = true,
    this.onLike,
    super.key,
  });

  /// A cover [width] wide with its two lines.
  static double heightOf(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    return width +
        AlbumView.coverTextSpacing +
        (scaler.scale(AlbumView.titleFontSize) +
                scaler.scale(AlbumView.subtitleFontSize)) *
            AlbumView.lineHeight +
        4;
  }

  final LibraryItem item;
  final bool showArtist;
  final Future<void> Function(LibraryItem item)? onLike;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AlbumView(
    album: item,
    showArtist: showArtist,
    onTap: (item) => openLibraryItem(context, item),
    optionsBuilder: (context) => contextMenuActions(
      context,
      ref,
      item,
      scope: ContextMenuScope.browse,
      onLike: onLike ?? (item) => toggleFavourite(ref, item),
    ),
  );
}

/// Artists as circles with their names, side by side.
class ArtistRow extends ConsumerWidget {
  const ArtistRow({
    required this.title,
    required this.artists,
    this.size = 96,
    this.limit = 12,
    super.key,
  });

  final String title;
  final List<LibraryItem> artists;
  final double size;
  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (artists.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title,
          actionLabel: artists.length > limit ? S.of(context).seeAll : null,
          onAction: () => openItemGrid(context, title: title, items: artists),
        ),
        SideScroller(
          children: [
            for (final artist in artists.take(limit))
              ArtistCircle(artist: artist, size: size),
          ],
        ),
      ],
    );
  }
}

class ArtistCircle extends ConsumerWidget {
  const ArtistCircle({required this.artist, required this.size, super.key});

  final LibraryItem artist;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.read(imageServiceProvider).itemImage(artist);
    return SizedBox(
      width: size,
      child: InkWell(
        onTap: () => openLibraryItem(context, artist),
        onLongPress: () => showLongPressContextMenuSheet(
          context,
          actions: contextMenuActions(
            context,
            ref,
            artist,
            scope: ContextMenuScope.browse,
            onLike: (artist) => toggleFavourite(ref, artist),
          ),
          header: ContextMenuHeader(
            title: artist.name,
            image: image,
            round: true,
          ),
        ),
        borderRadius: BorderRadius.circular(size / 2),
        child: Column(
          children: [
            CoverArt(
              size: size,
              radius: size / 2,
              image: image,
              placeholderIcon: Icons.person_outline,
            ),
            const SizedBox(height: 8),
            Text(
              artist.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: RondoText.chip.copyWith(
                height: 1.3,
                color: AppPalette.from(context).text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page behind "See all".
void openItemGrid(
  BuildContext context, {
  required String title,
  required List<LibraryItem> items,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => ItemGridPage(title: title, items: items),
  ),
);

/// Every item of a row, as covers.
class ItemGridPage extends StatelessWidget {
  const ItemGridPage({required this.title, required this.items, super.key});

  final String title;
  final List<LibraryItem> items;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppPalette.from(context).background,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          const BackHeader(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: PageTitle(title)),
                CoverGridSliver(items: items),
                const SliverBarInset(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Covers in as many columns as fit, two on a phone.
class CoverGridSliver extends StatelessWidget {
  const CoverGridSliver({
    required this.items,
    this.showArtist = true,
    this.onLike,
    this.itemBuilder,
    super.key,
  });

  final List<LibraryItem> items;
  final bool showArtist;
  final Future<void> Function(LibraryItem item)? onLike;

  /// Draws an item in its own way; null draws the usual cover.
  final Widget? Function(LibraryItem item)? itemBuilder;

  static const double _gap = 15;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final columns = (width / 200).ceil().clamp(2, 8);
          final size = (width - _gap * (columns - 1)) / columns;
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: _gap,
              mainAxisSpacing: 18,
              mainAxisExtent: LibraryItemCover.heightOf(context, size),
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              if (itemBuilder?.call(item) case final own?) return own;
              if (item.kind == ItemKind.artist) {
                return ArtistCircle(artist: item, size: size);
              }
              return LibraryItemCover(
                item: item,
                showArtist: showArtist,
                onLike: onLike,
              );
            },
          );
        },
      ),
    );
  }
}
