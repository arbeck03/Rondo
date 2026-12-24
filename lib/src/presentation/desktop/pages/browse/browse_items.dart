import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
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
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Sizes from the Browse boards.
abstract final class BrowseMetrics {
  static const card = 160.0;
  static const cardGap = 26.0;
  static const cardRowGap = 22.0;
  static const artist = 140.0;
  static const artistGap = 18.0;
  static const tileWidth = 264.0;
  static const tileHeight = 170.0;
  static const tileGap = 24.0;
  static const row = 60.0;
  static const songRow = 54.0;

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
    super.key,
  });

  final ItemList view;
  final BrowseSource source;
  final BrowseLayout layout;
  final double width;
  final ValueChanged<LibraryItem> onOpen;
  final ValueChanged<LibraryItem> onPlay;
  final Widget emptyState;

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
      ref.read(itemListProvider(view).notifier).updateItem(updated);
    }

    void menu(LibraryItem item, Offset position) => unawaited(
      showItemMenu(context, ref, item, position: position, onLike: like),
    );

    if (view == ItemList.songs) {
      return SongsTable(source: source, onMenu: menu, onLike: like);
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
      artists: view == ItemList.artists,
      onOpen: onOpen,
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
    required this.artists,
    required this.onOpen,
    required this.onMenu,
  });

  final BrowseSource source;
  final double width;
  final bool artists;
  final ValueChanged<LibraryItem> onOpen;
  final void Function(LibraryItem item, Offset position) onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final extent = artists ? BrowseMetrics.artist : BrowseMetrics.card;
    final gap = artists ? BrowseMetrics.artistGap : BrowseMetrics.cardGap;
    final columns = columnsFor(width, extent, gap);
    final cell = (width - gap * (columns - 1)) / columns;
    final images = ref.watch(imageServiceProvider);
    final pixels = (cell * MediaQuery.devicePixelRatioOf(context)).round();

    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: gap,
        mainAxisSpacing: artists ? 26 : BrowseMetrics.cardRowGap,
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
          subtitle: artists ? null : ItemText.cardSubtitle(s, item),
          image: images.itemImageOrNull(item, size: pixels),
          circle: artists,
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
        if (genre == null) return const _Placeholder(radius: 18);
        return GenreTile(
          genre: genre,
          onPressed: () => onOpen(genre),
          onMenu: (position) => onMenu(genre, position),
        );
      },
    );
  }
}

/// A genre in its own colours with its drawn art, as on the phone.
class GenreTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final style = GenreArtStyle.of(genre.name);
    return DeskPressable(
      onPressed: onPressed,
      onSecondaryTap: onMenu,
      label: genre.name,
      radius: 18,
      builder: (context, hovered) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(child: GenreArt(name: genre.name)),
            if (hovered) ColoredBox(color: style.tone.withValues(alpha: 0.12)),
            Positioned(
              left: 20,
              top: 18,
              right: 20,
              child: Text(
                genre.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DeskText.pageTitle.copyWith(
                  fontSize: 24,
                  letterSpacing: -0.24,
                  color: DeskInk.on(style.ground),
                ),
              ),
            ),
          ],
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
        return Stack(
          children: [
            DeskPressable(
              onPressed: () => onOpen(item),
              onSecondaryTap: (position) => onMenu(item, position),
              radius: DeskRadius.cover,
              builder: (context, hovered) => Container(
                height: BrowseMetrics.row,
                padding: const EdgeInsets.only(left: 10, right: 52),
                decoration: BoxDecoration(
                  color: hovered ? hoverFill(palette) : null,
                  borderRadius: BorderRadius.circular(DeskRadius.cover),
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    SizedBox.square(
                      dimension: 44,
                      child: genre
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(
                                DeskRadius.smallCover,
                              ),
                              child: GenreArt(name: item.name),
                            )
                          : DeskCover(
                              size: 44,
                              radius: DeskRadius.smallCover,
                              circle: item.kind == ItemKind.artist,
                              image: images.itemImageOrNull(item, size: pixels),
                            ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DeskText.body.copyWith(color: palette.text),
                          ),
                          if (!genre)
                            Text(
                              ItemText.cardSubtitle(s, item),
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
            Positioned(
              right: 10,
              top: 14,
              child: Builder(
                builder: (anchor) => DeskIconButton(
                  icon: DeskIcons.more,
                  label: s.optionsFor(item.name),
                  size: 32,
                  iconSize: 18,
                  color: palette.muted,
                  onPressed: () => onMenu(item, menuAnchorBelow(anchor)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The Songs view: a table with a header, multi-select and the song menu.
class SongsTable extends ConsumerStatefulWidget {
  const SongsTable({
    required this.source,
    required this.onMenu,
    required this.onLike,
    super.key,
  });

  final BrowseSource source;
  final void Function(LibraryItem item, Offset position) onMenu;
  final Future<void> Function(LibraryItem item) onLike;

  @override
  ConsumerState<SongsTable> createState() => _SongsTableState();
}

class _SongsTableState extends ConsumerState<SongsTable> {
  final _selected = <String, LibraryItem>{};
  int? _anchor;

  void _press(LibraryItem song, int index) {
    final keys = HardwareKeyboard.instance;
    final toggle = keys.isControlPressed || keys.isMetaPressed;
    if (keys.isShiftPressed && _anchor != null) {
      final from = _anchor! < index ? _anchor! : index;
      final to = _anchor! < index ? index : _anchor!;
      setState(() {
        for (var i = from; i <= to; i++) {
          final item = widget.source.at(i);
          if (item != null) _selected[item.id] = item;
        }
      });
      return;
    }
    if (toggle || _selected.isNotEmpty) {
      setState(() {
        _anchor = index;
        if (_selected.remove(song.id) == null) _selected[song.id] = song;
      });
      return;
    }
    _anchor = index;
    playSong(ref, song, widget.source.loaded);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final images = ref.watch(imageServiceProvider);
    final pixels = (40 * MediaQuery.devicePixelRatioOf(context)).round();
    final playingId = ref.watch(barSongProvider)?.id;
    final columns = [
      SongColumn(label: s.album, width: 220),
      SongColumn(label: s.genre, width: 110),
    ];

    return SliverMainAxisGroup(
      slivers: [
        if (_selected.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 16),
            sliver: SliverToBoxAdapter(
              child: SongSelectionBar(
                songs: _selected.values.toList(),
                onClear: () => setState(_selected.clear),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: SongTableHeader(titleLabel: s.title, columns: columns),
        ),
        SliverFixedExtentList.builder(
          itemExtent: BrowseMetrics.songRow,
          itemCount: widget.source.loading ? 10 : widget.source.length,
          itemBuilder: (context, index) {
            final song = widget.source.at(index);
            if (song == null) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: _Placeholder(radius: DeskRadius.button),
              );
            }
            final favourite = song.userData.isFavorite;
            return SongTableColumns(
              columns: columns,
              child: SongRow(
                selected: _selected.containsKey(song.id),
                playing: song.id == playingId,
                data: SongRowData(
                  number: '${index + 1}',
                  title: song.name,
                  artist: ItemText.artist(song),
                  duration: formatDuration(song.duration),
                  image: images.itemImageOrNull(song, size: pixels),
                  values: [song.albumName ?? '', song.genres.firstOrNull ?? ''],
                  favourite: favourite,
                ),
                onPressed: () => _press(song, index),
                onFavourite: () => unawaited(widget.onLike(song)),
                onMenu: (position) => widget.onMenu(song, position),
                favouriteLabel: favourite
                    ? s.removeFromFavourites
                    : s.addToFavourites,
                menuLabel: s.optionsFor(song.name),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Smart playlists above the Playlists grid, as on the board.
class SmartPlaylistsSection extends ConsumerWidget {
  const SmartPlaylistsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final smart = ref.watch(smartPlaylistsProvider);
    if (smart.isEmpty) return const SliverToBoxAdapter();

    String refresh(SmartRefresh value) => switch (value) {
      SmartRefresh.live => s.updatesLive,
      SmartRefresh.daily => s.updatesDaily,
      SmartRefresh.weekly => s.updatesWeekly,
      SmartRefresh.manual => s.updatesByHand,
    };

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        0,
        DeskMetrics.contentSide,
        28,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            DeskSectionHeader(title: s.smartPlaylists),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                for (final playlist in smart)
                  SizedBox(
                    width: 360,
                    child: DeskPressable(
                      onPressed: () => context.go(
                        '/playlist/${Uri.encodeComponent(playlist.id)}',
                      ),
                      radius: DeskRadius.card,
                      builder: (context, hovered) => Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: hovered
                              ? Color.alphaBlend(
                                  hoverFill(palette),
                                  palette.surface,
                                )
                              : palette.surface,
                          borderRadius: BorderRadius.circular(DeskRadius.card),
                          border: Border.all(color: palette.divider),
                        ),
                        child: Row(
                          spacing: 16,
                          children: [
                            SizedBox.square(
                              dimension: 72,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  DeskRadius.cover,
                                ),
                                child: ColoredBox(
                                  color: palette.raised,
                                  child: Center(
                                    child: DeskIcon(
                                      DeskIcons.filter,
                                      size: 28,
                                      color: palette.accent,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    playlist.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DeskText.bodyStrong.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: palette.text,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    spacing: 6,
                                    children: [
                                      DeskIcon(
                                        DeskIcons.refresh,
                                        size: 13,
                                        color: palette.accent,
                                      ),
                                      Text(
                                        refresh(playlist.refresh),
                                        style: DeskText.columnHeader.copyWith(
                                          color: palette.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            DeskIconButton(
                              icon: DeskIcons.play,
                              label: s.playItem(playlist.name),
                              size: 40,
                              iconSize: 18,
                              background: palette.accent,
                              color: palette.onAccent,
                              onPressed: () => unawaited(
                                playItem(context, ref, playlist.item),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DeskSectionHeader(title: s.playlists),
          ],
        ),
      ),
    );
  }
}
