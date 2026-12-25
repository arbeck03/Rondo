import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
import 'package:jplayer/src/presentation/desktop/pages/browse/library_lists.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/song_selection.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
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
  final _selection = SongSelection();
  final _items = GlobalKey();
  var _sortReady = false;

  ItemList get _view => widget.view;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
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
    HardwareKeyboard.instance.removeHandler(_onKey);
    _scroll.dispose();
    _selection.dispose();
    super.dispose();
  }

  /// Esc lets go of the selected songs, unless a menu or dialog is open.
  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !_selection.isNotEmpty ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }
    _selection.clear();
    return true;
  }

  Filter _savedSort() {
    final saved = ref.read(chosenBrowseSortProvider(_view));
    final offered = _view.sortOptions(
      albumRatingSort: ref.read(serverCapabilitiesProvider).albumRatingSort,
    );
    if (saved != null && offered.contains(saved.orderBy)) return saved;
    // Names start at A here; the phone's playlists and songs start at Z.
    return Filter(
      orderBy: _view.defaultSortField,
      desc: _view.defaultSortField.defaultDescending,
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
    final offline = ref.watch(deskOfflineProvider);
    // Offline, only what is on this computer can be shown.
    final local = downloaded || offline;

    var source = !_sortReady
        ? const BrowseSource.loading()
        : local
        ? BrowseSource.downloaded(ref, _view, ref.watch(filterProvider))
        : _view == ItemList.songs && ref.watch(songsSortedHereProvider)
        ? BrowseSource.sorted(ref)
        : BrowseSource.server(ref, _view);
    // Liked songs and On Repeat are playlists like the others, first in the
    // list.
    if (_view == ItemList.playlists && !local) {
      source = source.withLeads([
        ?ref.watch(likedSongsPlaylistProvider),
        ?ref.watch(onRepeatCardProvider).valueOrNull,
      ]);
    }

    const side = DeskMetrics.contentSide;
    const end = side + DeskMetrics.contentEndExtra;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - side - end;
        final ruler =
            (source.total ?? 1000) >= 30 &&
            !local &&
            _view != ItemList.genres &&
            source.length > 0 &&
            (source.knowsLetters
                ? ref.watch(settingProvider(AppSetting.letterRuler)) &&
                      ref.watch(filterProvider).orderBy == EntityFilter.sortName
                : ref.watch(letterIndexAvailableProvider(_view)).valueOrNull ==
                      true);
        return Stack(
          children: [
            CustomScrollView(
              controller: _scroll,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    side,
                    DeskMetrics.contentTop,
                    end,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DeskPageHeader(
                          title: s.library,
                          actions: [
                            BrowseActions(
                              view: _view,
                              downloaded: downloaded,
                              offline: offline,
                              onDownloaded: (value) =>
                                  ref
                                          .read(
                                            deskDownloadedOnlyProvider(
                                              _view,
                                            ).notifier,
                                          )
                                          .state =
                                      value,
                              onShuffle: () =>
                                  unawaited(_shuffle(downloaded: local)),
                              onPlayAll: source.loaded.isEmpty
                                  ? null
                                  : () => playSong(
                                      ref,
                                      source.loaded.first,
                                      source.around(0),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 18,
                          runSpacing: 8,
                          children: [
                            _ViewTabs(view: _view),
                            BrowseToolbar(
                              view: _view,
                              offline: offline,
                              layout: layout,
                              onSort: _sortBy,
                              onLayout: (value) => ref
                                  .read(appSettingsProvider.notifier)
                                  .setValue(
                                    AppSetting.browseLayout,
                                    value.name,
                                  ),
                            ),
                          ],
                        ),
                        if (source.total case final total? when total > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Text(
                              _count(s, total),
                              style: DeskText.menu.copyWith(
                                fontWeight: FontWeight.w400,
                                color: AppPalette.from(context).muted,
                              ),
                            ),
                          ),
                        SizedBox(height: _view == ItemList.songs ? 6 : 14),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(left: side, right: end),
                  sliver: BrowseItems(
                    key: _items,
                    view: _view,
                    source: source,
                    layout: layout,
                    width: width,
                    selection: _selection,
                    onOpen: (item) => openItem(context, item),
                    onPlay: (item) => unawaited(playItem(context, ref, item)),
                    emptyState: _empty(s, local: local, offline: offline),
                  ),
                ),
                if (_view == ItemList.playlists && !local)
                  SmartPlaylistsSection(width: width),
                const SliverToBoxAdapter(
                  child: SizedBox(height: DeskMetrics.contentBottom),
                ),
              ],
            ),
            if (ruler)
              Positioned(
                right: 8,
                top: 12,
                bottom: 24,
                child: LetterRuler(
                  view: _view,
                  layout: layout,
                  controller: _scroll,
                  source: source,
                  width: width,
                  items: _items,
                ),
              ),
            if (_view == ItemList.songs)
              Positioned(
                left: 0,
                right: 0,
                bottom: DeskMetrics.contentFade,
                child: Center(child: SongSelectionBar(selection: _selection)),
              ),
          ],
        );
      },
    );
  }

  String _count(S s, int total) {
    final number = NumberFormat.decimalPattern('en_US').format(total);
    return switch (_view) {
      ItemList.albums => s.countAlbums(total, number),
      ItemList.artists => s.countArtists(total, number),
      ItemList.playlists => s.countPlaylists(total, number),
      ItemList.songs => s.countSongs(total, number),
      ItemList.genres => s.countGenres(total, number),
    };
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
