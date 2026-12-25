import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/genre_art.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_source.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/song_selection.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Sizes from the Browse boards.
abstract final class BrowseMetrics {
  static const row = 60.0;

  /// A song's height with the gap to the next, in the chosen row size.
  static double songRow(BuildContext context) => SongRow.heightOf(context) + 2;
  static const tileWidth = 240.0;
  static const tileHeight = 134.0;
  static const tileGap = 18.0;

  /// The least width of a cover, and the gap around it: five albums, six
  /// artists or six playlists in the default window.
  static ({double extent, double gap}) cards(ItemList view) => switch (view) {
    ItemList.artists => (extent: 160, gap: 26),
    ItemList.playlists => (extent: 160, gap: 20),
    _ => (extent: 200, gap: 22),
  };

  /// Card text under the cover: 10 px gap, a title and one line.
  static const double cardText = 10 + 21 + 1 + 18;
}

/// The items of a Browse view as a sliver: cards, tiles, rows or the songs
/// table, with their loading, error and empty states.
class BrowseItems extends ConsumerWidget {
  const BrowseItems({
    required this.view,
    required this.source,
    required this.layout,
    required this.width,
    required this.onOpen,
    required this.onPlay,
    required this.emptyState,
    required this.selection,
    super.key,
  });

  final ItemList view;
  final BrowseSource source;
  final BrowseLayout layout;
  final double width;
  final ValueChanged<LibraryItem> onOpen;
  final ValueChanged<LibraryItem> onPlay;
  final Widget emptyState;

  /// The songs picked in the Songs view.
  final SongSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (source.error != null && source.length == 0) {
      return SliverToBoxAdapter(
        child: DeskSectionError(onRetry: source.retry ?? () {}),
      );
    }
    if (source.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 80),
          child: emptyState,
        ),
      );
    }

    Future<void> like(LibraryItem item) async {
      final updated = await toggleFavourite(ref, item);
      if (!context.mounted) return;
      ref.read(itemListProvider(view).notifier).updateItem(updated);
    }

    void menu(LibraryItem item, Offset position) => unawaited(
      showItemMenu(context, ref, item, position: position, onLike: like),
    );

    if (view == ItemList.songs) {
      return SongsTable(
        source: source,
        selection: selection,
        // A menu on one of several selected songs is for all of them.
        onMenu: (song, position) =>
            selection.contains(song) && selection.songs.length > 1
            ? unawaited(
                showSelectionMenu(
                  context,
                  ref,
                  selection: selection,
                  position: position,
                ),
              )
            : menu(song, position),
        onLike: like,
      );
    }
    if (layout == BrowseLayout.rows) {
      return _Rows(source: source, onOpen: onOpen, onMenu: menu);
    }
    if (view == ItemList.genres) {
      return _GenreTiles(
        source: source,
        width: width,
        onOpen: onOpen,
        onMenu: menu,
      );
    }
    return _Cards(
      source: source,
      width: width,
      view: view,
      onOpen: onOpen,
      onPlay: onPlay,
      onMenu: menu,
    );
  }
}

/// A grey square where an item's page hasn't loaded yet.
class _Placeholder extends StatelessWidget {
  const _Placeholder({this.circle = false, this.radius = DeskRadius.cover});

  final bool circle;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppPalette.from(context).surface,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(radius),
    ),
  );
}

class _Cards extends ConsumerWidget {
  const _Cards({
    required this.source,
    required this.width,
    required this.view,
    required this.onOpen,
    required this.onPlay,
    required this.onMenu,
  });

  final BrowseSource source;
  final double width;
  final ItemList view;
  final ValueChanged<LibraryItem> onOpen;
  final ValueChanged<LibraryItem> onPlay;
  final void Function(LibraryItem item, Offset position) onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final artists = view == ItemList.artists;
    final (:extent, :gap) = BrowseMetrics.cards(view);
    final columns = columnsFor(width, extent, gap);
    final cell = (width - gap * (columns - 1)) / columns;
    final images = ref.watch(imageServiceProvider);
    final pixels = (cell * MediaQuery.devicePixelRatioOf(context)).round();

    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: gap,
        mainAxisSpacing: gap,
        mainAxisExtent: cell + BrowseMetrics.cardText,
      ),
      itemCount: source.loading ? columns * 3 : source.length,
      itemBuilder: (context, index) {
        final item = source.at(index);
        if (item == null) {
          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox.square(
              dimension: cell,
              child: _Placeholder(circle: artists),
            ),
          );
        }
        return DeskMediaCard(
          title: item.name,
          subtitle: artists
              ? null
              : isOnRepeatId(item.id)
              ? s.last30Days
              : ItemText.cardSubtitle(s, item),
          image: images.itemImageOrNull(item, size: pixels),
          cover: drawnCover(ref, item),
          circle: artists,
          playing: ref.watch(playingFromProvider(item.id)),
          onPlay: () => onPlay(item),
          playLabel: s.playItem(item.name),
          onPressed: () => onOpen(item),
          onSecondaryTap: (position) => onMenu(item, position),
        );
      },
    );
  }
}

class _GenreTiles extends StatelessWidget {
  const _GenreTiles({
    required this.source,
    required this.width,
    required this.onOpen,
    required this.onMenu,
  });

  final BrowseSource source;
  final double width;
  final ValueChanged<LibraryItem> onOpen;
  final void Function(LibraryItem item, Offset position) onMenu;

  @override
  Widget build(BuildContext context) {
    final columns = columnsFor(
      width,
      BrowseMetrics.tileWidth,
      BrowseMetrics.tileGap,
    );
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: BrowseMetrics.tileGap,
        mainAxisSpacing: BrowseMetrics.tileGap,
        mainAxisExtent: BrowseMetrics.tileHeight,
      ),
      itemCount: source.loading ? columns * 2 : source.length,
      itemBuilder: (context, index) {
        final genre = source.at(index);
        if (genre == null) return const _Placeholder(radius: 20);
        return GenreTile(
          key: ValueKey(genre.id),
          genre: genre,
          onPressed: () => onOpen(genre),
          onMenu: (position) => onMenu(genre, position),
        );
      },
    );
  }
}

/// The newest album of a genre and how many albums it has, for its tile.
final AutoDisposeFutureProviderFamily<
  ({LibraryItem? album, int? count}),
  String
>
_genreAlbumProvider = FutureProvider.autoDispose.family((ref, genreId) async {
  final link = ref.keepAlive();
  try {
    final page = await ref
        .watch(mediaServerClientProvider)
        .getAlbums(
          LibraryQuery(
            libraryId: ref.watch(currentLibraryProvider).valueOrNull?.id,
            genreIds: [genreId],
            sort: ItemSort.dateCreated,
            direction: SortDirection.descending,
            limit: 1,
          ),
        );
    // Some servers only count what they sent.
    final total = page.totalRecordCount;
    return (
      album: page.items.firstOrNull,
      count: total > page.items.length ? total : null,
    );
  } on Object {
    // Offline or refused: asked again when the tile comes back.
    link.close();
    return (album: null, count: null);
  }
});

/// A genre on its own colour, with the cover of its newest album leaning in
/// from the corner.
class GenreTile extends ConsumerWidget {
  const GenreTile({
    required this.genre,
    required this.onPressed,
    required this.onMenu,
    super.key,
  });

  final LibraryItem genre;
  final VoidCallback onPressed;
  final void Function(Offset position) onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final style = GenreArtStyle.of(genre.name);
    final ink = DeskInk.on(style.ground);
    final details = ref.watch(_genreAlbumProvider(genre.id)).valueOrNull;
    final album = details?.album;
    final count = details?.count;
    final image = album == null
        ? null
        : ref.watch(imageServiceProvider).itemImageOrNull(album, size: 220);
    return DeskPressable(
      onPressed: onPressed,
      onSecondaryTap: onMenu,
      label: genre.name,
      radius: 20,
      builder: (context, hovered) => ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ColoredBox(
          color: hovered
              ? Color.alphaBlend(ink.withValues(alpha: 0.08), style.ground)
              : style.ground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image != null)
                Positioned(
                  right: -18,
                  bottom: -22,
                  child: Transform.rotate(
                    angle: 14 * math.pi / 180,
                    child: DeskCover(size: 108, radius: 12, image: image),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Text(
                        genre.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.sectionTitle.copyWith(
                          fontSize: 19,
                          color: ink,
                        ),
                      ),
                      if (count != null && count > 0)
                        Text(
                          s.countAlbums(count, '$count'),
                          style: DeskText.menu.copyWith(
                            fontWeight: FontWeight.w400,
                            color: ink,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rows extends ConsumerWidget {
  const _Rows({
    required this.source,
    required this.onOpen,
    required this.onMenu,
  });

  final BrowseSource source;
  final ValueChanged<LibraryItem> onOpen;
  final void Function(LibraryItem item, Offset position) onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final pixels = (44 * MediaQuery.devicePixelRatioOf(context)).round();

    return SliverFixedExtentList.builder(
      itemExtent: BrowseMetrics.row,
      itemCount: source.loading ? 8 : source.length,
      itemBuilder: (context, index) {
        final item = source.at(index);
        if (item == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: _Placeholder(),
          );
        }
        final genre = item.kind == ItemKind.genre;
        return DeskMediaRow(
          title: item.name,
          subtitle: genre || item.kind == ItemKind.artist
              ? null
              : ItemText.cardSubtitle(s, item),
          image: images.itemImageOrNull(item, size: pixels),
          cover: genre
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(DeskRadius.smallCover),
                  child: GenreArt(name: item.name),
                )
              : drawnCover(ref, item, size: 44, radius: 8),
          circle: item.kind == ItemKind.artist,
          playing: ref.watch(playingFromProvider(item.id)),
          onPressed: () => onOpen(item),
          onSecondaryTap: (position) => onMenu(item, position),
          trailing: Builder(
            builder: (anchor) => DeskIconButton(
              icon: DeskIcons.more,
              label: s.optionsFor(item.name),
              iconSize: 18,
              color: palette.muted,
              onPressed: () => onMenu(item, menuAnchorBelow(anchor)),
            ),
          ),
        );
      },
    );
  }
}

/// The Songs view: a table with a header, multi-select and the song menu.
class SongsTable extends ConsumerStatefulWidget {
  const SongsTable({
    required this.source,
    required this.selection,
    required this.onMenu,
    required this.onLike,
    super.key,
  });

  final BrowseSource source;
  final SongSelection selection;
  final void Function(LibraryItem item, Offset position) onMenu;
  final Future<void> Function(LibraryItem item) onLike;

  @override
  ConsumerState<SongsTable> createState() => _SongsTableState();
}

class _SongsTableState extends ConsumerState<SongsTable> {
  int? _anchor;

  void _press(LibraryItem song, int index) {
    final keys = HardwareKeyboard.instance;
    final toggle = keys.isControlPressed || keys.isMetaPressed;
    final selection = widget.selection;
    if (keys.isShiftPressed && _anchor != null) {
      final (from, to) = _anchor! < index
          ? (_anchor!, index)
          : (index, _anchor!);
      selection.addAll([
        for (var i = from; i <= to; i++) ?widget.source.at(i),
      ]);
      return;
    }
    _anchor = index;
    if (toggle || selection.isNotEmpty) {
      selection.toggle(song);
      return;
    }
    playSong(ref, song, widget.source.around(index));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final images = ref.watch(imageServiceProvider);
    final pixels = (40 * MediaQuery.devicePixelRatioOf(context)).round();
    final playingId = ref.watch(barSongProvider)?.id;
    final saved = ref.watch(savedSongIdsProvider);
    final columns = [
      SongColumn(label: s.artist, width: 150, artist: true, hideBelow: 700),
      SongColumn(label: s.album, width: 160, hideBelow: 560),
      SongColumn(label: s.genre, width: 100, hideBelow: 1080),
      SongColumn(
        label: s.plays,
        width: 44,
        numeric: true,
        hideBelow: ItemText.anyPlays(widget.source.loaded)
            ? 900
            : double.infinity,
      ),
      SongColumn(label: s.format, width: 84, hideBelow: 900),
    ];

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SongTableHeader(
            titleLabel: s.title,
            columns: columns,
            durationLabel: s.time,
          ),
        ),
        ListenableBuilder(
          listenable: widget.selection,
          builder: (context, _) => SliverFixedExtentList.builder(
            itemExtent: BrowseMetrics.songRow(context),
            itemCount: widget.source.loading ? 10 : widget.source.length,
            itemBuilder: (context, index) {
              final song = widget.source.at(index);
              if (song == null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: _Placeholder(radius: DeskRadius.item),
                );
              }
              final favourite = song.userData.isFavorite;
              return Align(
                child: SongTableColumns(
                  columns: columns,
                  child: SongRow(
                    selected: widget.selection.contains(song),
                    playing: song.id == playingId,
                    data: SongRowData(
                      number: '${index + 1}',
                      title: song.name,
                      artist: ItemText.artist(song),
                      duration: formatDuration(song.duration),
                      image: images.itemImageOrNull(song, size: pixels),
                      values: [
                        ItemText.artist(song),
                        song.albumName ?? '',
                        song.genres.firstOrNull ?? '',
                        ItemText.plays(song),
                        ItemText.format(song),
                      ],
                      favourite: favourite,
                      downloaded: saved.contains(song.id),
                    ),
                    onPressed: () => _press(song, index),
                    onFavourite: () => unawaited(widget.onLike(song)),
                    onMenu: (position) => widget.onMenu(song, position),
                    favouriteLabel: favourite
                        ? s.removeFromFavourites
                        : s.addToFavourites,
                    menuLabel: s.optionsFor(song.name),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Playlists that follow rules, under the others.
class SmartPlaylistsSection extends ConsumerWidget {
  const SmartPlaylistsSection({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final smart = ref.watch(smartPlaylistsProvider);
    if (smart.isEmpty) return const SliverToBoxAdapter();
    final (:extent, :gap) = BrowseMetrics.cards(ItemList.playlists);
    final columns = columnsFor(width, extent, gap);
    final cell = (width - gap * (columns - 1)) / columns;
    final images = ref.watch(imageServiceProvider);
    final pixels = (cell * MediaQuery.devicePixelRatioOf(context)).round();

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        30,
        DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
        0,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            DeskSectionHeader(title: s.keepUpToDate),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final playlist in smart)
                  SizedBox(
                    width: cell,
                    child: DeskMediaCard(
                      title: playlist.name,
                      subtitle: refreshText(s, playlist.refresh),
                      image: images.itemImageOrNull(
                        playlist.item,
                        size: pixels,
                      ),
                      cover: drawnCover(ref, playlist.item),
                      playing: ref.watch(playingFromProvider(playlist.id)),
                      onPressed: () => context.go(
                        '/playlist/${Uri.encodeComponent(playlist.id)}',
                      ),
                      onPlay: () =>
                          unawaited(playItem(context, ref, playlist.item)),
                      playLabel: s.playItem(playlist.name),
                      onSecondaryTap: (position) => unawaited(
                        showItemMenu(
                          context,
                          ref,
                          playlist.item,
                          position: position,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// How often a playlist with rules looks for new songs.
String refreshText(S s, SmartRefresh value) => switch (value) {
  SmartRefresh.live => s.updatesLive,
  SmartRefresh.daily => s.updatesDaily,
  SmartRefresh.weekly => s.updatesWeekly,
  SmartRefresh.manual => s.updatesByHand,
};
