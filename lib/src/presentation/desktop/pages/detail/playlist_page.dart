import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_items.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/download_button.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/replaced_songs.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/cover_editor_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/rules_editor_dialog.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// A playlist, a smart playlist or a mix: its header, sort and search, and
/// its songs.
class DeskPlaylistPage extends ConsumerStatefulWidget {
  const DeskPlaylistPage({required this.playlist, super.key});

  final LibraryItem playlist;

  @override
  ConsumerState<DeskPlaylistPage> createState() => _DeskPlaylistPageState();
}

class _DeskPlaylistPageState extends ConsumerState<DeskPlaylistPage> {
  List<LibraryItem> _songs = const [];
  var _loaded = false;
  var _loading = false;
  int? _expected;
  StreamSubscription<PlaylistSongsBatch>? _stream;
  SmartSnapshot? _snapshot;
  var _refreshing = false;
  final _search = TextEditingController();

  LibraryItem get _playlist => widget.playlist;
  String get _id => _playlist.id;
  bool get _smart => EphemeralPlaylistId.isSmart(_id);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    // Edits made offline have reached the server.
    ref.listenManual<int>(offlineEditsSentProvider, (_, _) {
      if (mounted && !_smart) unawaited(_load());
    });
    if (_smart) {
      ref.listenManual<DateTime?>(
        smartPlaylistProvider(_id).select((playlist) => playlist?.updatedAt),
        (previous, next) {
          if (!mounted || previous == next || next == null) return;
          unawaited(_loadSmart());
        },
      );
    }
  }

  @override
  void didUpdateWidget(DeskPlaylistPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playlist.id != widget.playlist.id) {
      _songs = const [];
      _loaded = false;
      _snapshot = null;
      _search.clear();
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    unawaited(_stream?.cancel());
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _stream?.cancel();
    if (!mounted) return;
    if (_smart) return _loadSmart();
    if (ref.read(deskOfflineProvider)) return _loadDownloaded();
    final id = _id;
    final loaded = <LibraryItem>[];
    final progressive = _songs.isEmpty;
    setState(() {
      _loading = true;
      _expected = null;
    });
    void finish({bool whole = true}) {
      if (!mounted || id != _id) return;
      if (whole && !_playlist.readOnly) {
        unawaited(
          ref.read(libraryKeeperProvider).notePlaylist(id, List.of(loaded)),
        );
      }
      setState(() {
        _songs = loaded;
        _loaded = true;
        _loading = false;
        _expected = null;
      });
    }

    _stream = ref
        .read(mediaServerClientProvider)
        .streamPlaylistSongs(id)
        .listen(
          (batch) {
            loaded.addAll(batch.songs);
            if (!mounted || id != _id) return;
            setState(() {
              _expected = batch.expectedTotal;
              if (progressive) {
                _songs = List.of(loaded);
                _loaded = true;
              }
            });
          },
          onError: (Object _) {
            if (!mounted) return;
            if (loaded.isEmpty) {
              setState(() => _loading = false);
              unawaited(_loadDownloaded());
            } else {
              finish(whole: false);
            }
          },
          onDone: finish,
          cancelOnError: true,
        );
  }

  Future<void> _loadSmart({bool force = false}) async {
    setState(() {
      _loading = true;
      _refreshing = force;
    });
    try {
      final snapshot = await ref
          .read(smartPlaylistRefresherProvider)
          .contents(_id, force: force);
      if (!mounted) return;
      if (snapshot == null) {
        await _loadDownloaded();
        return;
      }
      setState(() {
        _snapshot = snapshot;
        _songs = snapshot.songs;
        _loaded = true;
      });
    } on Object {
      if (!mounted) return;
      if (force) showDeskToast(context, S.of(context).couldNotRefreshSmart);
      if (_songs.isEmpty) await _loadDownloaded();
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _refreshing = false;
        });
      }
    }
  }

  Future<void> _loadDownloaded() async {
    final downloaded = await ref
        .read(playlistSongsSourceProvider)
        .downloadedSnapshot(_id);
    if (!mounted) return;
    setState(() {
      _songs = downloaded;
      _loaded = true;
    });
  }

  Future<void> _likeSong(LibraryItem song) async {
    final updated = await toggleFavourite(ref, song);
    if (!mounted) return;
    setState(() {
      _songs = [
        for (final item in _songs)
          if (item.id == updated.id) updated else item,
      ];
    });
  }

  Future<void> _play(List<LibraryItem> ordered) async {
    final s = S.of(context);
    final playback = ref.read(setPlaybackProvider.notifier);
    final order = ref.read(playlistSongOrderProvider(_id));
    try {
      final result = order.isDefault
          ? await playback.playPlaylist(_playlist)
          : await playback.playSongs(_playlist, ordered);
      if (result == SetPlaybackResult.empty && mounted) {
        showDeskToast(context, s.nothingToPlay(_name));
      }
    } on Object {
      if (mounted) showDeskToast(context, s.couldNotPlay(_name));
    }
  }

  /// Songs can be removed: the user's own, not a smart playlist.
  bool get _editable => !_smart && !_playlist.readOnly;

  /// Saves [next] as the playlist's order, showing it at once.
  Future<void> _saveOrder(List<LibraryItem> next) async {
    final s = S.of(context);
    final before = _songs;
    final sync = _container.read(downloadSyncProvider);
    setState(() => _songs = next);
    try {
      await ref
          .read(mediaServerClientProvider)
          .replacePlaylistItems(
            playlistId: _id,
            itemIds: [for (final song in next) song.id],
          );
      sync.syncPlaylist(_id);
      if (!mounted) return;
      // The server numbers the entries again.
      unawaited(_load());
    } on Object {
      if (!mounted) return;
      setState(() => _songs = before);
      showDeskToast(context, s.couldNotReorderPlaylist);
    }
  }

  Future<void> _move(int from, int to) async {
    if (from == to || to < 0 || to >= _songs.length) return;
    final next = List.of(_songs);
    next.insert(to, next.removeAt(from));
    await _saveOrder(next);
  }

  Future<void> _remove(LibraryItem song) async {
    final s = S.of(context);
    final entryId = song.playlistItemId;
    final client = ref.read(mediaServerClientProvider);
    final sync = _container.read(downloadSyncProvider);
    final before = [for (final item in _songs) item.id];
    try {
      if (entryId == null) throw StateError('no playlist entry');
      await client.removePlaylistItem(playlistId: _id, entryId: entryId);
      sync.syncPlaylist(_id);
      if (!mounted) return;
      // Offline only the removal can wait for the server, not a new order.
      final canUndo = !ref.read(deskOfflineProvider);
      showDeskToast(
        context,
        s.removedFromPlaylist,
        actionLabel: canUndo ? s.undo : null,
        onAction: canUndo ? () => unawaited(_putBack(before)) : null,
      );
      unawaited(_load());
    } on Object {
      if (mounted) showDeskToast(context, s.couldNotRemoveFromPlaylist);
    }
  }

  /// Undo works after leaving the page too, so nothing here needs it open.
  Future<void> _putBack(List<String> ids) async {
    final id = _id;
    final container = _container;
    try {
      await container
          .read(mediaServerClientProvider)
          .replacePlaylistItems(playlistId: id, itemIds: ids);
      container.read(downloadSyncProvider).syncPlaylist(id);
      if (mounted) unawaited(_load());
    } on Object {
      if (mounted) {
        showDeskToast(context, S.of(context).couldNotReorderPlaylist);
      }
    }
  }

  late final ProviderContainer _container = ProviderScope.containerOf(
    context,
    listen: false,
  );

  String get _name => _smart
      ? ref.watch(smartPlaylistProvider(_id))?.name ?? _playlist.name
      : _playlist.name;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final order = ref.watch(playlistSongOrderProvider(_id));
    final query = ref.watch(playlistSearchQueryProvider(_id));
    final ordered = order.apply(_songs);
    final shown = filterSongsByQuery(ordered, query);
    final count = _loading && _expected != null ? _expected! : _songs.length;
    final length = _smart || _loaded || _songs.isNotEmpty
        ? _songs.fold(Duration.zero, (total, song) => total + song.duration)
        : _playlist.duration;
    final smart = _smart ? ref.watch(smartPlaylistProvider(_id)) : null;
    final resume = ref.watch(resumeOfferProvider(_id));
    final pinned = ref.watch(isPinnedProvider(_id));
    final own = images.itemImageOrNull(_playlist, size: 416);

    final hero = DetailHero(
      title: _name,
      cover: SizedBox.square(
        dimension: 208,
        child: own == null
            ? drawnCover(ref, _playlist, size: 208, radius: 18) ??
                  DeskMosaic(images: _covers(), radius: 18)
            : DeskCover(size: 208, radius: 18, image: own),
      ),
      meta: [
        if (smart != null) refreshText(s, smart.refresh),
        if (count > 0) s.songCount(count),
        if (length > Duration.zero) ItemText.length(s, length),
      ].join(', '),
      actions: [
        HeroPlayButton(
          label: s.playItem(_name),
          sourceId: _id,
          busy: ref.watch(setPlaybackProvider) == _id,
          onPressed: () => unawaited(_play(ordered)),
        ),
        HeroIconButton(
          label: s.shuffle,
          icon: DeskIcons.shuffle,
          onPressed: () {
            final playback = ref.read(setPlaybackProvider.notifier);
            unawaited(
              playback.shufflePlay(
                _playlist,
                () => playback.playlistSongs(_id),
              ),
            );
          },
        ),
        CollectionDownloadIcon(
          item: _playlist,
          canDownload: smart?.downloadable ?? true,
          songs: () async => _songs,
          songsKey: _songs,
        ),
        if (PlaylistCoversNotifier.canCustomize(_id))
          HeroIconButton(
            icon: DeskIcons.edit,
            label: s.editCover,
            onPressed: () =>
                unawaited(showCoverEditorDialog(context, _playlist)),
          ),
        if (hasItemAction(context, ref, _playlist, ContextMenuEntry.pin))
          HeroIconButton(
            icon: DeskIcons.pin,
            label: pinned ? s.unpin : s.pinToSidebar,
            toggled: pinned,
            color: pinned ? palette.accent : null,
            onPressed: () =>
                runItemAction(context, ref, _playlist, ContextMenuEntry.pin),
          ),
        Builder(
          builder: (anchor) => HeroIconButton(
            icon: DeskIcons.more,
            label: s.moreForPlaylist,
            onPressed: () => unawaited(
              showItemMenu(
                context,
                ref,
                _playlist,
                position: menuAnchorBelow(anchor),
                scope: ContextMenuScope.playlistPage,
                // A deleted playlist's page has nothing left to show.
                onDeleted: () {
                  if (mounted) context.go(DeskBrowse.playlists.path);
                },
              ),
            ),
          ),
        ),
        if (smart != null)
          PillButton(
            label: s.changeTheRules,
            icon: DeskIcons.settings,
            height: 40,
            onPressed: () => unawaited(showRulesEditor(context, smart)),
          ),
        if (resume != null)
          PillButton(
            label: s.resumeSong(
              resume.songName,
              formatDuration(resume.position),
            ),
            icon: DeskIcons.play,
            height: 40,
            onPressed: () => unawaited(
              ref.read(setPlaybackProvider.notifier).resume(resume),
            ),
          ),
      ],
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          DeskFilterField(
            hint: s.searchInPlaylist,
            controller: _search,
            width: 230,
            height: 40,
            onChanged: (value) =>
                ref.read(playlistSearchQueryProvider(_id).notifier).state =
                    value,
          ),
          _OrderSelect(
            order: order,
            onChanged: (next) =>
                ref.read(playlistSongOrderProvider(_id).notifier).state = next,
          ),
        ],
      ),
    );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DeskMetrics.contentSide,
            DeskMetrics.contentTop,
            DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
            DeskMetrics.contentBottom,
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(child: hero),
              SliverToBoxAdapter(
                child: DeskReplacedSongs(
                  playlistId: _id,
                  onRepaired: () => unawaited(_load()),
                ),
              ),
              if (smart != null)
                SliverToBoxAdapter(
                  child: _SmartRow(
                    playlist: smart,
                    snapshot: _snapshot,
                    refreshing: _refreshing,
                    onRefresh: () => unawaited(_loadSmart(force: true)),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 22)),
              ..._table(s, shown, ordered, query: query),
            ],
          ),
        ),
      ],
    );
  }

  /// The covers of the first four albums, for a playlist without its own.
  List<ImageProvider> _covers() {
    final images = ref.read(imageServiceProvider);
    final covers = <String, ImageProvider>{};
    for (final song in _songs.take(60)) {
      final image = images.itemImageOrNull(song, size: 208);
      if (image != null) covers[song.albumId ?? song.id] ??= image;
      if (covers.length == 4) break;
    }
    return covers.values.toList();
  }

  List<Widget> _table(
    S s,
    List<LibraryItem> shown,
    List<LibraryItem> ordered, {
    required String query,
  }) {
    if (shown.isEmpty) {
      if (!_loaded) return const [SliverToBoxAdapter(child: SizedBox())];
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 48),
            child: query.isNotEmpty
                ? DeskEmptyState(
                    icon: DeskIcons.search,
                    title: s.noSongsMatch,
                  )
                : DeskEmptyState(
                    icon: DeskIcons.lines,
                    title: s.noSongsYet,
                    message: _editable ? s.emptyPlaylistHint : null,
                  ),
          ),
        ),
      ];
    }
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    final palette = AppPalette.from(context);
    final columns = songColumns(
      s,
      artist: true,
      plays: ItemText.anyPlays(shown),
    );
    final saved = ref.watch(savedSongIdsProvider);
    final editable = _editable;
    // Dragging needs the playlist's own order, unfiltered and all loaded.
    final reorderable =
        editable &&
        !ref.watch(deskOfflineProvider) &&
        !_loading &&
        query.isEmpty &&
        ref.watch(playlistSongOrderProvider(_id)).isDefault;

    Widget row(BuildContext context, int index) {
      final song = shown[index];
      return SongTableColumns(
        key: ValueKey(song.playlistItemId ?? '$index:${song.id}'),
        columns: columns,
        child: SongRow(
          leading: reorderable
              ? ReorderableDragStartListener(
                  index: index,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Tooltip(
                      message: s.dragToReorder(song.name),
                      child: Center(
                        child: DeskIcon(
                          DeskIcons.drag,
                          size: 18,
                          color: palette.muted,
                        ),
                      ),
                    ),
                  ),
                )
              : null,
          playing: song.id == playing,
          data: SongRowData(
            number: '${index + 1}',
            title: song.name,
            artist: ItemText.artist(song),
            duration: formatDuration(song.duration),
            image: images.itemImageOrNull(song, size: 80),
            values: [
              ItemText.artist(song),
              ItemText.plays(song),
              ItemText.format(song),
            ],
            favourite: song.userData.isFavorite,
            downloaded: saved.contains(song.id),
          ),
          onPressed: () => unawaited(
            ref
                .read(playbackProvider.notifier)
                .play(song, ordered, _playlist, sourceId: _id),
          ),
          onFavourite: () => unawaited(_likeSong(song)),
          onMenu: (position) => unawaited(
            showItemMenu(
              context,
              ref,
              song,
              position: position,
              scope: ContextMenuScope.playlistPage,
              onLike: _likeSong,
              extra: [
                // The keyboard's way to reorder.
                if (reorderable && index > 0)
                  DeskMenuItem(
                    label: s.moveUp,
                    icon: DeskIcons.arrowUp,
                    onSelected: () => unawaited(_move(index, index - 1)),
                  ),
                if (reorderable && index < shown.length - 1)
                  DeskMenuItem(
                    label: s.moveDown,
                    icon: DeskIcons.arrowDown,
                    onSelected: () => unawaited(_move(index, index + 1)),
                  ),
                if (editable)
                  DeskMenuItem(
                    label: s.removeFromPlaylist,
                    icon: DeskIcons.trash,
                    onSelected: () => unawaited(_remove(song)),
                  ),
              ],
            ),
          ),
          favouriteLabel: song.userData.isFavorite
              ? s.removeFromFavourites
              : s.addToFavourites,
          menuLabel: s.optionsFor(song.name),
        ),
      );
    }

    return [
      SliverToBoxAdapter(
        child: SongTableHeader(
          titleLabel: s.title,
          columns: columns,
          grips: reorderable,
          durationLabel: s.time,
        ),
      ),
      if (reorderable)
        SliverReorderableList(
          itemExtent: SongRow.heightOf(context),
          itemCount: shown.length,
          itemBuilder: row,
          onReorderItem: (from, to) => unawaited(_move(from, to)),
          proxyDecorator: (child, _, _) => DecoratedBox(
            decoration: BoxDecoration(
              color: palette.elevated,
              borderRadius: BorderRadius.circular(DeskRadius.button),
              boxShadow: DeskShadow.floating(palette),
            ),
            child: Material(color: Colors.transparent, child: child),
          ),
        )
      else
        SliverFixedExtentList.builder(
          itemExtent: SongRow.heightOf(context),
          itemCount: shown.length,
          itemBuilder: row,
        ),
    ];
  }
}

class _OrderSelect extends StatelessWidget {
  const _OrderSelect({required this.order, required this.onChanged});

  final PlaylistSongOrder order;
  final ValueChanged<PlaylistSongOrder> onChanged;

  static String label(S s, PlaylistSongSort sort) => switch (sort) {
    PlaylistSongSort.playlistOrder => s.myOrder,
    PlaylistSongSort.title => s.title,
    PlaylistSongSort.artist => s.artist,
    PlaylistSongSort.album => s.album,
    PlaylistSongSort.rating => s.sortRating,
  };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Builder(
      builder: (anchor) => QuietButton(
        label: label(s, order.sort),
        icon: DeskIcons.sort,
        onPressed: () => unawaited(
          showDeskMenu(
            anchor,
            position: menuAnchorBelow(anchor),
            entries: [
              DeskMenuHeader(s.sortBy),
              for (final sort in PlaylistSongSort.values)
                DeskMenuItem(
                  label: label(s, sort),
                  checked: sort == order.sort,
                  onSelected: () => onChanged(
                    sort == order.sort
                        ? order
                        : PlaylistSongOrder(
                            sort: sort,
                            descending: sort == PlaylistSongSort.rating,
                          ),
                  ),
                ),
              if (order.sort != PlaylistSongSort.playlistOrder) ...[
                const DeskMenuDivider(),
                DeskMenuHeader(s.order),
                DeskMenuItem(
                  label: s.ascending,
                  checked: !order.descending,
                  onSelected: () => onChanged(
                    PlaylistSongOrder(sort: order.sort),
                  ),
                ),
                DeskMenuItem(
                  label: s.descending,
                  checked: order.descending,
                  onSelected: () => onChanged(
                    PlaylistSongOrder(sort: order.sort, descending: true),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A smart playlist's freshness: when it was worked out, how often it is,
/// and Refresh now.
class _SmartRow extends ConsumerWidget {
  const _SmartRow({
    required this.playlist,
    required this.snapshot,
    required this.refreshing,
    required this.onRefresh,
  });

  final SmartPlaylist playlist;
  final SmartSnapshot? snapshot;
  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final snapshot = this.snapshot;
    final style = DeskText.menu.copyWith(color: palette.muted);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (snapshot != null) ...[
                DeskIcon(DeskIcons.clock, size: 15, color: palette.muted),
                Text(
                  smartUpdatedLabel(snapshot.refreshedAt, now: DateTime.now()),
                  style: style,
                ),
              ],
              Builder(
                builder: (anchor) => QuietButton(
                  trailing: DeskIcons.chevronDown,
                  label: s.updatesEvery(smartRefreshLabel(playlist.refresh)),
                  onPressed: () => unawaited(
                    showDeskMenu(
                      anchor,
                      position: menuAnchorBelow(anchor),
                      entries: [
                        for (final refresh in SmartRefresh.values)
                          DeskMenuItem(
                            label: smartRefreshLabel(refresh),
                            checked: refresh == playlist.refresh,
                            onSelected: () => unawaited(() async {
                              if (refresh == playlist.refresh) return;
                              if (refresh == SmartRefresh.live &&
                                  !await confirmEveryTimeRefresh(
                                    context,
                                    ref,
                                    playlist,
                                  )) {
                                return;
                              }
                              await ref
                                  .read(smartPlaylistsProvider.notifier)
                                  .edit(playlist.id, refresh: refresh);
                            }()),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              QuietButton(
                label: s.refreshNow,
                icon: DeskIcons.refresh,
                onPressed: refreshing ? null : onRefresh,
              ),
            ],
          ),
          if (snapshot != null && snapshot.truncated)
            Text(s.smartTruncated, style: style),
        ],
      ),
    );
  }
}
