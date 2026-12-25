import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/genre_art.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_items.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// A genre: its drawn art in its colours, Play, Shuffle and a mix, and its
/// albums.
class DeskGenrePage extends ConsumerWidget {
  const DeskGenrePage({required this.genre, super.key});

  final LibraryItem genre;

  static final ({double extent, double gap}) _cards = BrowseMetrics.cards(
    ItemList.albums,
  );

  /// Asks for the next page once, and only when the last one was full.
  static final _askedAt = <String, int>{};

  void _more(WidgetRef ref, ItemsPage page) {
    final length = page.items.length;
    if (length < page.currentPage * page.totalPerPage) return;
    if (_askedAt[genre.id] == length) return;
    _askedAt[genre.id] = length;
    scheduleMicrotask(
      () => unawaited(
        ref.read(genreAlbumsProvider(genre.id).notifier).loadMore(),
      ),
    );
  }

  Future<void> _like(WidgetRef ref, LibraryItem album) async {
    final updated = await toggleFavourite(ref, album);
    ref.read(genreAlbumsProvider(genre.id).notifier).updateItem(updated);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final albums = ref.watch(genreAlbumsProvider(genre.id));
    final images = ref.watch(imageServiceProvider);
    final pixels = (_cards.extent * MediaQuery.devicePixelRatioOf(context))
        .round();

    final hero = DetailHero(
      title: genre.name,
      cover: SizedBox.square(
        dimension: 208,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ExcludeSemantics(child: GenreArt(name: genre.name)),
        ),
      ),
      meta: switch (albums.valueOrNull?.items.length) {
        final count? when count > 0 => s.albumCount(count),
        _ => '',
      },
      actions: [
        HeroPlayButton(
          label: s.playItem(genre.name),
          sourceId: genre.id,
          busy: ref.watch(setPlaybackProvider) == genre.id,
          onPressed: () => unawaited(playItem(context, ref, genre)),
        ),
        if (hasItemAction(context, ref, genre, ContextMenuEntry.genreMix))
          PillButton(
            height: 44,
            label: s.startGenreMix,
            icon: DeskIcons.mix,
            onPressed: () =>
                runItemAction(context, ref, genre, ContextMenuEntry.genreMix),
          ),
        Builder(
          builder: (anchor) => HeroIconButton(
            icon: DeskIcons.more,
            label: s.optionsFor(genre.name),
            onPressed: () => unawaited(
              showItemMenu(
                context,
                ref,
                genre,
                position: menuAnchorBelow(anchor),
              ),
            ),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth -
            2 * DeskMetrics.contentSide -
            DeskMetrics.contentEndExtra;
        final columns = columnsFor(
          width,
          _cards.extent,
          _cards.gap,
        );
        final cell = (width - _cards.gap * (columns - 1)) / columns;
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                DeskMetrics.contentTop,
                DeskMetrics.contentSide,
                24,
              ),
              sliver: SliverToBoxAdapter(child: hero),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                0,
                DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
                DeskMetrics.contentBottom,
              ),
              sliver: switch (albums) {
                AsyncData(:final value) when value.items.isEmpty =>
                  SliverToBoxAdapter(
                    child: DeskEmptyState(
                      icon: DeskIcons.browse,
                      title: s.nothingHereYet,
                    ),
                  ),
                AsyncData(:final value) => SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: _cards.gap,
                    mainAxisSpacing: _cards.gap,
                    mainAxisExtent: cell + BrowseMetrics.cardText,
                  ),
                  itemCount: value.items.length,
                  itemBuilder: (context, index) {
                    if (index >= value.items.length - columns * 2) {
                      _more(ref, value);
                    }
                    final album = value.items[index];
                    return DeskMediaCard(
                      title: album.name,
                      subtitle: ItemText.cardSubtitle(s, album),
                      image: images.itemImageOrNull(album, size: pixels),
                      playing: ref.watch(playingFromProvider(album.id)),
                      onPlay: () => unawaited(playItem(context, ref, album)),
                      playLabel: s.playItem(album.name),
                      onPressed: () => openItem(context, album),
                      onSecondaryTap: (position) => unawaited(
                        showItemMenu(
                          context,
                          ref,
                          album,
                          position: position,
                          onLike: (item) => _like(ref, item),
                        ),
                      ),
                    );
                  },
                ),
                AsyncError() => SliverToBoxAdapter(
                  child: ref.watch(deskOfflineProvider)
                      ? DeskEmptyState(
                          icon: DeskIcons.offline,
                          title: s.genreNeedsConnection,
                        )
                      : DeskSectionError(
                          onRetry: () =>
                              ref.invalidate(genreAlbumsProvider(genre.id)),
                        ),
                ),
                _ => const SliverToBoxAdapter(child: SizedBox(height: 200)),
              },
            ),
          ],
        );
      },
    );
  }
}
