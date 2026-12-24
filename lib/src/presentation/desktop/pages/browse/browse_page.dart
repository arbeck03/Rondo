import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_items.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_source.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_toolbar.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/letter_ruler.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// "Downloaded" on a Browse view: what is on this computer instead of the
/// server's list. Kept per view while the app runs, like the phone's sort.
final StateProviderFamily<bool, ItemList> deskDownloadedOnlyProvider =
    StateProvider.family<bool, ItemList>(
      (ref, view) => false,
    );

/// Songs the Shuffle button plays at most, as many as a genre mix.
const _shuffleLimit = 200;

/// Albums, Artists, Genres, Playlists or Songs from the library.
class DeskBrowsePage extends ConsumerStatefulWidget {
  const DeskBrowsePage({required this.view, super.key});

  final ItemList view;

  @override
  ConsumerState<DeskBrowsePage> createState() => _DeskBrowsePageState();
}

class _DeskBrowsePageState extends ConsumerState<DeskBrowsePage> {
  final _scroll = ScrollController();
  var _sortReady = false;

  ItemList get _view => widget.view;

  @override
  void initState() {
    super.initState();
    // The sort is shared by all views, as on the phone: each view brings
    // back the one saved for it before its list loads.
    scheduleMicrotask(() {
      if (!mounted) return;
      final sort = _savedSort();
      final current = ref.read(filterProvider);
      if (current != sort) {
        ref
            .read(filterProvider.notifier)
            .filter(field: sort.orderBy, desc: sort.desc);
      }
      setState(() => _sortReady = true);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Filter _savedSort() {
    final saved = ref.read(browseSortProvider(_view));
    final offered = _view.sortOptions(
      albumRatingSort: ref.read(serverCapabilitiesProvider).albumRatingSort,
    );
    if (offered.contains(saved.orderBy)) return saved;
    return Filter(
      orderBy: _view.defaultSortField,
      desc: _view.defaultSortDescending,
    );
  }

  void _sortBy(Filter next) {
    ref
        .read(filterProvider.notifier)
        .filter(field: next.orderBy, desc: next.desc);
    final serverId = ref.read(currentServerIdProvider);
    if (serverId != null) {
      ref
          .read(appSettingsProvider.notifier)
          .setBrowseSort(serverId, _view, next);
    }
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _shuffle({required bool downloaded}) async {
    final library = ref.read(currentLibraryProvider).valueOrNull;
    if (library == null) return;
    final playback = ref.read(setPlaybackProvider.notifier);
    if (downloaded) {
      await playback.shufflePlay(library, () async {
        final songs = await ref.read(downloadedSongsProvider.future);
        return [for (final song in songs) song.item];
      });
      return;
    }
    await playback.shufflePlay(library, () async {
      final page = await ref
          .read(mediaServerClientProvider)
          .getAllSongs(
            LibraryQuery(
              libraryId: library.id,
              sort: ItemSort.random,
              limit: _shuffleLimit,
            ),
          );
      return page.items;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final downloaded = ref.watch(deskDownloadedOnlyProvider(_view));
    final layout = ref.watch(browseLayoutProvider);
    final offline = ref.watch(isOfflineProvider);
    // Offline, only what is on this computer can be shown.
    final local = downloaded || offline;

    var source = !_sortReady
        ? const BrowseSource.loading()
        : local
        ? BrowseSource.downloaded(ref, _view, ref.watch(filterProvider))
        : BrowseSource.server(ref, _view);
    // Liked songs is a playlist like the others, first in the list.
    if (_view == ItemList.playlists && !local) {
      source = source.withLead(ref.watch(likedSongsPlaylistProvider));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final ruler =
            !local &&
            _view != ItemList.genres &&
            source.length > 0 &&
            ref.watch(letterIndexAvailableProvider(_view)).valueOrNull == true;
        return Stack(
          children: [
            CustomScrollView(
              controller: _scroll,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    DeskMetrics.contentSide,
                    DeskMetrics.contentTop,
                    ruler ? 70 : DeskMetrics.contentSide,
                    20,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 18,
                      children: [
                        DeskPageHeader(
                          title: s.library,
                          actions: [
                            BrowseToolbar(
                              view: _view,
                              downloaded: downloaded,
                              offline: offline,
                              layout: layout,
                              onSort: _sortBy,
                              onDownloaded: (value) =>
                                  ref
                                          .read(
                                            deskDownloadedOnlyProvider(
                                              _view,
                                            ).notifier,
                                          )
                                          .state =
                                      value,
                              onLayout: (value) => ref
                                  .read(appSettingsProvider.notifier)
                                  .setValue(
                                    AppSetting.browseLayout,
                                    value.name,
                                  ),
                              onShuffle: () =>
                                  unawaited(_shuffle(downloaded: local)),
                            ),
                          ],
                        ),
                        _ViewTabs(view: _view),
                      ],
                    ),
                  ),
                ),
                if (_view == ItemList.playlists && !local)
                  const SmartPlaylistsSection(),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    DeskMetrics.contentSide,
                    0,
                    ruler ? 70 : DeskMetrics.contentSide,
                    DeskMetrics.contentBottom,
                  ),
                  sliver: BrowseItems(
                    view: _view,
                    source: source,
                    layout: layout,
                    width:
                        constraints.maxWidth -
                        DeskMetrics.contentSide -
                        (ruler ? 70 : DeskMetrics.contentSide),
                    onOpen: (item) => openItem(context, item),
                    onPlay: (item) => unawaited(playItem(context, ref, item)),
                    emptyState: _empty(s, local: local, offline: offline),
                  ),
                ),
              ],
            ),
            if (ruler)
              Positioned(
                right: 10,
                top: 150,
                child: LetterRuler(
                  view: _view,
                  controller: _scroll,
                  source: source,
                  width: constraints.maxWidth - DeskMetrics.contentSide - 70,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _empty(S s, {required bool local, required bool offline}) {
    if (local) {
      return DeskEmptyState(
        icon: offline ? DeskIcons.offline : DeskIcons.download,
        title: s.nothingDownloadedHere,
        message: offline ? s.offlineBrowseMessage : null,
      );
    }
    return DeskEmptyState(icon: DeskIcons.browse, title: s.nothingHereYet);
  }
}

/// Albums, Artists, Playlists, Songs, Genres: the views of Library.
class _ViewTabs extends StatelessWidget {
  const _ViewTabs({required this.view});

  final ItemList view;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tab in DeskBrowse.values)
          DeskChip(
            label: tab.label(s),
            pressed: tab.name == view.name,
            onPressed: () => GoRouter.of(context).go(tab.path),
          ),
      ],
    );
  }
}

/// Columns of [extent]-wide items with [gap] between them in [width].
int columnsFor(double width, double extent, double gap) =>
    math.max(1, ((width + gap) / (extent + gap)).floor());
