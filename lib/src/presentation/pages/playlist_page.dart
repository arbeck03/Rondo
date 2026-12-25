import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/backend/playlist_songs_batch.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/library_keeper_provider.dart';
import 'package:jplayer/src/domain/providers/offline_edits_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/collection_parts.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/playlist_editor.dart';
import 'package:jplayer/src/presentation/widgets/replaced_songs_banner.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_status.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_rules_sentence.dart';
import 'package:jplayer/src/presentation/widgets/song_list_page.dart';
import 'package:jplayer/src/presentation/widgets/song_order.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class PlaylistPage extends ConsumerStatefulWidget {
  const PlaylistPage({required this.playlist, super.key});
  final LibraryItem playlist;

  @override
  ConsumerState<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends ConsumerState<PlaylistPage> {
  late ValueNotifier<String?> _playingSongId;
  List<LibraryItem> songs = [];
  bool _songsLoaded = false;
  bool _songsLoading = false;

  /// The server gave every song. Saving an edit replaces them all, so a
  /// list that is only part of them must not be edited.
  bool _songsWhole = false;
  int? _expectedTotal;
  StreamSubscription<PlaylistSongsBatch>? _songsSubscription;
  SmartSnapshot? _snapshot;
  var _refreshing = false;

  late final ImageService _imageService;

  late DeviceType _device;

  @override
  void initState() {
    super.initState();
    _playingSongId = ValueNotifier<String?>(null);
    _imageService = ref.read(imageServiceProvider);
    unawaited(_getSongs());
    _playingSongId.value = ref.read(barSongProvider)?.id;
    ref.listenManual<String?>(barSongProvider.select((song) => song?.id), (
      _,
      songId,
    ) {
      if (!mounted) return;
      _playingSongId.value = songId;
      ref.read(imageSchemeProvider.notifier).state = _imageService.itemImage(
        widget.playlist,
      );
    });
    ref.listenManual<int>(
      offlineEditsSentProvider,
      (_, _) => unawaited(_getSongs()),
    );
    if (_smart) {
      ref.listenManual<DateTime?>(
        smartPlaylistProvider(
          widget.playlist.id,
        ).select((playlist) => playlist?.updatedAt),
        (previous, next) {
          if (!mounted || previous == next) return;
          if (next == null) {
            unawaited(Navigator.of(context).maybePop());
          } else {
            unawaited(_getSmartSongs());
          }
        },
      );
    }
  }

  Future<void> _getSongs() async {
    await _songsSubscription?.cancel();
    if (_smart) return _getSmartSongs();
    if (ref.read(isOfflineProvider)) {
      await _getDownloadedSongs();
      return;
    }
    if (songs.isEmpty) unawaited(_showDownloadedMeanwhile());
    final loaded = <LibraryItem>[];
    final progressive = songs.isEmpty;
    setState(() {
      _songsLoading = true;
      _expectedTotal = null;
    });
    void finish({bool whole = true}) {
      if (!mounted) return;
      if (whole && !widget.playlist.readOnly) {
        unawaited(
          ref
              .read(libraryKeeperProvider)
              .notePlaylist(widget.playlist.id, List.of(loaded)),
        );
      }
      setState(() {
        songs = loaded;
        _songsLoaded = true;
        _songsWhole = whole;
        _songsLoading = false;
        _expectedTotal = null;
      });
    }

    _songsSubscription = ref
        .read(mediaServerClientProvider)
        .streamPlaylistSongs(widget.playlist.id)
        .listen(
          (batch) {
            loaded.addAll(batch.songs);
            if (!mounted) return;
            setState(() {
              _expectedTotal = batch.expectedTotal;
              if (progressive) {
                songs = List.of(loaded);
                _songsLoaded = true;
              }
            });
          },
          onError: (Object _) {
            if (!mounted) return;
            if (loaded.isEmpty) {
              setState(() {
                _songsLoading = false;
                _songsWhole = false;
                _expectedTotal = null;
              });
              unawaited(_getDownloadedSongs());
            } else {
              finish(whole: false);
            }
          },
          onDone: finish,
          cancelOnError: true,
        );
  }

  /// Lists the downloaded songs until the server answers: one that is down can
  /// keep the page waiting.
  Future<void> _showDownloadedMeanwhile() async {
    final List<LibraryItem> downloaded;
    try {
      downloaded = await ref
          .read(playlistSongsSourceProvider)
          .downloadedSnapshot(widget.playlist.id);
    } on Object catch (error) {
      debugPrint('[PlaylistPage] could not read downloaded songs: $error');
      return;
    }
    if (!mounted || !_songsLoading || songs.isNotEmpty) return;
    if (downloaded.isEmpty) return;
    setState(() => songs = downloaded);
  }

  Future<void> _getSmartSongs({bool force = false}) async {
    if (songs.isEmpty) unawaited(_showDownloadedMeanwhile());
    setState(() {
      _songsLoading = true;
      _refreshing = force;
    });
    try {
      final snapshot = await ref
          .read(smartPlaylistRefresherProvider)
          .contents(widget.playlist.id, force: force);
      if (!mounted) return;
      if (snapshot == null) {
        await _getDownloadedSongs();
        return;
      }
      setState(() {
        _snapshot = snapshot;
        songs = snapshot.songs;
        _songsLoaded = true;
      });
    } on Object {
      if (!mounted) return;
      if (force) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).couldNotCheckRules)),
        );
      }
      if (songs.isEmpty) await _getDownloadedSongs();
    } finally {
      if (mounted) {
        setState(() {
          _songsLoading = false;
          _refreshing = false;
        });
      }
    }
  }

  bool get _smart => EphemeralPlaylistId.isSmart(widget.playlist.id);

  String get _name {
    if (!_smart) return widget.playlist.name;
    return ref.watch(smartPlaylistProvider(widget.playlist.id))?.name ??
        widget.playlist.name;
  }

  Duration get _duration => _smart
      ? songs.fold(Duration.zero, (total, song) => total + song.duration)
      : widget.playlist.duration;

  int get _songCount =>
      _songsLoading && _expectedTotal != null ? _expectedTotal! : songs.length;

  Future<void> _getDownloadedSongs() async {
    final downloaded = await ref
        .read(playlistSongsSourceProvider)
        .downloadedSnapshot(widget.playlist.id);
    if (!mounted) return;
    setState(() {
      songs = downloaded;
      _songsLoaded = true;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  ImageProvider get albumCover =>
      ref.watch(imageServiceProvider).itemImage(widget.playlist);

  VoidCallback? get _editCover =>
      PlaylistCoversNotifier.canCustomize(widget.playlist.id)
      ? () => unawaited(showPlaylistCoverEditor(context, widget.playlist))
      : null;

  PlaylistSongOrder get _order =>
      ref.watch(playlistSongOrderProvider(widget.playlist.id));

  /// "42 songs, 2 h 51" and "Made by you in 2023", as far as they are known.
  List<String> _lines(S s) {
    final count = _songCount;
    final length = lengthLabel(s, _duration);
    final owner = widget.playlist.owner;
    final year = widget.playlist.dateAdded?.year;
    final mine =
        owner != null && owner == ref.watch(currentUserProvider)?.userId;
    return [
      if (_songsLoaded || count > 0) [s.songCount(count), ?length].join(', '),
      if (mine)
        year == null ? s.madeByYou : s.madeByYouIn('$year')
      else if (owner != null && owner.isNotEmpty)
        year == null ? s.madeBy(owner) : s.madeByIn(owner, '$year'),
    ];
  }

  /// Its own cover, else those of the first four albums in it.
  List<ImageProvider> get _covers {
    final images = ref.watch(imageServiceProvider);
    final own = images.itemImageOrNull(
      widget.playlist,
      size: CollectionHeader.coverPixels,
    );
    if (own != null) return [own];
    final covers = <String, ImageProvider>{};
    for (final song in songs) {
      final album = song.albumId ?? song.id;
      if (covers.containsKey(album)) continue;
      final cover = images.itemImageOrNull(
        song,
        size: CollectionHeader.coverPixels ~/ 2,
      );
      if (cover != null) covers[album] = cover;
      if (covers.length == 4) break;
    }
    return covers.values.toList();
  }

  /// "Made by you" or "Made by sam"; null when the server doesn't say.
  String? _maker(S s) {
    final owner = widget.playlist.owner ?? '';
    if (owner.isEmpty) return null;
    return owner == ref.watch(currentUserProvider)?.userId
        ? s.madeByYou
        : s.madeBy(owner);
  }

  /// The boards `Playlist` and `Smart`, down to the songs.
  Widget _phoneTop(S s, SmartPlaylist? smart, GlobalKey titleKey) {
    final count = _songCount;
    final about = smart == null
        ? widget.playlist.overview?.trim() ?? ''
        : smartRulesLine(s, smart.rules);
    final edit = _editCover;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CollectionHeader(
          cover: Semantics(
            button: edit != null,
            label: edit == null ? null : s.editCoverOf(_name),
            excludeSemantics: true,
            child: GestureDetector(
              onTap: edit,
              child: CoverMosaic(
                images: _covers,
                borderRadius: CollectionHeader.coverRadius,
              ),
            ),
          ),
          title: _name,
          titleKey: titleKey,
          details: [
            CollectionInfo(gap: 5, [
              if (_smart)
                _refreshing ? s.checking : s.updatesItself
              else
                _maker(s),
              if (_songsLoaded || count > 0) s.songCount(count),
              longLengthLabel(s, _duration),
            ]),
            if (about.isNotEmpty) CollectionNote(about),
          ],
        ),
        CollectionActions(
          play: CollectionPlayButton(
            id: widget.playlist.id,
            name: _name,
            onPlay: songs.isEmpty
                ? null
                : () => unawaited(_onPlayPlaylistPressed()),
          ),
          children: [
            _downloadButton(smart),
            RondoIconButton(
              icon: RondoIcons.shuffle,
              label: s.shuffle,
              onPressed:
                  songs.isEmpty ||
                      ref.watch(setPlaybackProvider) == widget.playlist.id
                  ? null
                  : _onShuffle,
            ),
          ],
        ),
        _replacedSongs,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResumeSetButton(item: widget.playlist),
              if (smart != null)
                SmartPlaylistNotes(playlist: smart, snapshot: _snapshot),
            ],
          ),
        ),
      ],
    );
  }

  Widget get _replacedSongs => ReplacedSongsBanner(
    playlistId: widget.playlist.id,
    onRepaired: () => unawaited(_getSongs()),
  );

  Widget _downloadButton(SmartPlaylist? smart) => CollectionDownloadButton(
    item: widget.playlist,
    songs: () async => songs,
    songsKey: songs,
    canDownload: smart?.downloadable ?? true,
  );

  bool get _canEdit =>
      !_smart &&
      !widget.playlist.readOnly &&
      _songsWhole &&
      !_songsLoading &&
      !ref.watch(isOfflineProvider);

  Future<void> _onEdit() async {
    final changed = await showPlaylistEditor(context, widget.playlist, songs);
    if (changed && mounted) unawaited(_getSongs());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final smart = _smart
        ? ref.watch(smartPlaylistProvider(widget.playlist.id))
        : null;
    final ordered = _order.apply(songs);
    final shown = filterSongsByQuery(
      ordered,
      ref.watch(playlistSearchQueryProvider(widget.playlist.id)),
    );
    final order = playlistSongListOrder(context, ref, widget.playlist.id);
    return SongListPage(
      name: _name,
      covers: smart == null ? [albumCover] : const [],
      onCoverTap: _editCover,
      lines: _lines(s),
      intro: smart == null ? null : SmartRulesSentence(rules: smart.rules),
      onPlay: songs.isEmpty ? null : _onPlayPlaylistPressed,
      onShuffle: songs.isEmpty ? null : _onShuffle,
      isPlayLoading: ref.watch(setPlaybackProvider) == widget.playlist.id,
      phoneTop: (titleKey) => _phoneTop(s, smart, titleKey),
      saved: _downloadButton(smart),
      belowButtons: [
        _replacedSongs,
        ResumeSetButton(item: widget.playlist),
        if (smart != null)
          SmartPlaylistStatus(
            playlistId: widget.playlist.id,
            snapshot: _snapshot,
            refreshing: _refreshing,
            onRefresh: () => unawaited(_getSmartSongs(force: true)),
          ),
      ],
      order: order,
      onSearchChanged: (query) =>
          ref
                  .read(
                    playlistSearchQueryProvider(widget.playlist.id).notifier,
                  )
                  .state =
              query,
      actions: [
        if (smart != null)
          RondoIconButton(
            icon: RondoIcons.sliders,
            label: s.changeRules,
            onPressed: () =>
                unawaited(editSmartPlaylist(context, ref, widget.playlist.id)),
          )
        else if (_canEdit)
          RondoIconButton(
            icon: RondoIcons.edit,
            label: s.editThisPlaylist,
            onPressed: () => unawaited(_onEdit()),
          ),
        _optionsButton(s, order, smart),
      ],
      slivers: _songSlivers(ordered, shown, smart),
    );
  }

  /// The loading and empty states, and the songs.
  List<Widget> _songSlivers(
    List<LibraryItem> ordered,
    List<LibraryItem> shown,
    SmartPlaylist? smart,
  ) {
    final s = S.of(context);
    final byDate = smart?.rules.sort.field == SmartSortField.dateAdded;
    return [
      if (_songsLoading && songs.isEmpty)
        SliverToBoxAdapter(
          child: SongRowsShimmer(device: _device, count: 8, edgePadding: 20),
        ),
      if (_songsLoaded && songs.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateMessage(
            icon: RondoIcons.playlist,
            title: s.noSongsYetTitle,
            message: _smart ? s.noRulesMatch : s.noSongsYetNote,
          ),
        ),
      if (songs.isNotEmpty && shown.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateMessage(
            icon: RondoIcons.search,
            title: s.noSongsMatchTitle,
            message: s.tryAnotherWord,
          ),
        ),
      if (TabletLayout.of(context))
        SliverList.builder(
          itemBuilder: (context, index) => ValueListenableBuilder(
            valueListenable: _playingSongId,
            builder: (context, songId, other) {
              final song = shown[index];
              final added = song.dateAdded;
              return SongRowView(
                song: song,
                isPlaying: song.id == songId,
                onTap: (song) => _playSong(song, ordered),
                showCover: true,
                subtitleOverride: byDate && added != null
                    ? s.artistAdded(song.artistLabel, '${added.year}')
                    : null,
                edgePadding: 20,
                onLikePressed: _onSongLikePressed,
                onRatingChanged: _onSongRated,
                optionsBuilder: (context) => _songActions(context, song),
              );
            },
          ),
          itemCount: shown.length,
        )
      else
        // All rows are as high as this one, so a long list knows its length
        // and place without laying out what is above.
        SliverPrototypeExtentList.builder(
          prototypeItem: const CollectionSongRow(
            leading: SongCover(null),
            title: 'M',
            artists: 'M',
            note: 'M',
          ),
          itemBuilder: (context, index) => ValueListenableBuilder(
            valueListenable: _playingSongId,
            builder: (context, songId, other) {
              final song = shown[index];
              return LibraryCollectionRow(
                song: song,
                current: song.id == songId,
                onTap: () => _playSong(song, ordered),
                note: switch (song.dateAdded) {
                  final added? when byDate => s.addedIn('${added.year}'),
                  _ => null,
                },
                optionsBuilder: (context) => _songActions(context, song),
              );
            },
          ),
          itemCount: shown.length,
        ),
    ];
  }

  void _playSong(LibraryItem song, List<LibraryItem> ordered) => unawaited(
    ref
        .read(playbackProvider.notifier)
        .play(song, ordered, widget.playlist, sourceId: widget.playlist.id),
  );

  List<ContextMenuAction> _songActions(
    BuildContext context,
    LibraryItem song,
  ) => [
    if (!widget.playlist.readOnly)
      ContextMenuAction(
        entry: ContextMenuEntry.removeFromPlaylist,
        icon: const Icon(Icons.playlist_remove),
        label: Text(S.of(context).removeFromPlaylist),
        run: () => _onRemoveFromPlaylist(song),
      ),
    ...contextMenuActions(
      context,
      ref,
      song,
      scope: ContextMenuScope.playlistPage,
      onLike: _onSongLikePressed,
    ),
  ];

  /// The playlist's own menu: order, pin, cover, download, delete…
  Widget _optionsButton(S s, SongListOrder order, SmartPlaylist? smart) =>
      Builder(
        builder: (context) => MoreButton(
          itemName: _name,
          onTap: () => unawaited(
            showContextMenuSheet(
              context,
              actions: [
                ContextMenuAction(
                  entry: ContextMenuEntry.order,
                  icon: const Icon(Icons.sort),
                  label: Text(s.orderSongs),
                  run: () async => order.onTap(),
                ),
                if (smart != null)
                  ContextMenuAction(
                    entry: ContextMenuEntry.refreshSmart,
                    icon: const Icon(Icons.refresh),
                    label: Text(smartStatusLabel(s, smart, _snapshot)),
                    run: () => chooseSmartRefresh(
                      this.context,
                      ref,
                      smart,
                      onRefresh: _refreshing
                          ? null
                          : () => unawaited(_getSmartSongs(force: true)),
                    ),
                  ),
                ...contextMenuActions(
                  context,
                  ref,
                  widget.playlist,
                  scope: ContextMenuScope.playlistPage,
                  onDeleted: () {
                    if (mounted) Navigator.of(this.context).maybePop();
                  },
                ),
              ],
            ),
          ),
        ),
      );

  void _onShuffle() {
    final playback = ref.read(setPlaybackProvider.notifier);
    playback
        .shufflePlay(
          widget.playlist,
          () => playback.playlistSongs(widget.playlist.id),
        )
        .ignore();
  }

  Future<void> _onSongLikePressed(LibraryItem song) async {
    await ref
        .read(mediaServerClientProvider)
        .setFavorite(song.id, favorite: !song.userData.isFavorite);
    ref.read(favouritesChangedProvider.notifier).state++;
    unawaited(_getSongs());
  }

  Future<void> _onSongRated(LibraryItem song, int rating) async {
    await rateItem(ref, song, rating);
    unawaited(_getSongs());
  }

  Future<void> _onRemoveFromPlaylist(LibraryItem song) async {
    final entryId = song.playlistItemId;
    if (entryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).somethingWentWrong)),
      );
      return;
    }
    await ref
        .read(mediaServerClientProvider)
        .removePlaylistItem(playlistId: widget.playlist.id, entryId: entryId);
    ref.read(downloadSyncProvider).syncPlaylist(widget.playlist.id);
    unawaited(_getSongs());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ref
                  .read(pendingChangesProvider.notifier)
                  .hasPlaylistEdits(widget.playlist.id)
              ? S.of(context).takenOutWaiting
              : S.of(context).takenOut,
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    unawaited(_songsSubscription?.cancel());
    _playingSongId.dispose();
  }

  Future<void> _onPlayPlaylistPressed() async {
    try {
      final playback = ref.read(setPlaybackProvider.notifier);
      final order = ref.read(playlistSongOrderProvider(widget.playlist.id));
      final result = order.isDefault
          ? await playback.playPlaylist(widget.playlist)
          : await playback.playSongs(widget.playlist, order.apply(songs));
      if (result == SetPlaybackResult.empty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).nothingToPlay(widget.playlist.name)),
          ),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).couldNotPlay(widget.playlist.name)),
          ),
        );
      }
    }
  }
}
