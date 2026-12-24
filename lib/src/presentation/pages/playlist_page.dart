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
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/playlist_editor.dart';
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
    void finish() {
      if (!mounted) return;
      setState(() {
        songs = loaded;
        _songsLoaded = true;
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
                _expectedTotal = null;
              });
              unawaited(_getDownloadedSongs());
            } else {
              finish();
            }
          },
          onDone: finish,
          cancelOnError: true,
        );
  }

  /// Lists the downloaded songs until the server answers: one that is down can
  /// keep the page waiting.
  Future<void> _showDownloadedMeanwhile() async {
    final List<DownloadedSong> downloaded;
    try {
      downloaded = await ref
          .read(downloadDatabaseProvider)
          .getDownloadedPlaylistSongs(widget.playlist.id);
    } on Object catch (error) {
      debugPrint('[PlaylistPage] could not read downloaded songs: $error');
      return;
    }
    if (!mounted || !_songsLoading || songs.isNotEmpty) return;
    if (downloaded.isEmpty) return;
    setState(() => songs = [for (final song in downloaded) song.item]);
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
        .read(downloadDatabaseProvider)
        .getDownloadedPlaylistSongs(widget.playlist.id);
    if (!mounted) return;
    setState(() {
      songs = downloaded.map((s) => s.item).toList();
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

  bool get _canEdit =>
      !_smart &&
      !widget.playlist.readOnly &&
      _songsLoaded &&
      !_songsLoading &&
      songs.isNotEmpty &&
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
      saved: CollectionDownloadButton(
        item: widget.playlist,
        songs: () async => songs,
        songsKey: songs,
        canDownload: smart?.downloadable ?? true,
      ),
      belowButtons: [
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
        _optionsButton(s, order),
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
      SliverList.builder(
        itemBuilder: (context, index) => ValueListenableBuilder(
          valueListenable: _playingSongId,
          builder: (context, songId, other) {
            final song = shown[index];
            final added = song.dateAdded;
            return SongRowView(
              song: song,
              isPlaying: song.id == songId,
              onTap: (song) => ref
                  .read(playbackProvider.notifier)
                  .play(
                    song,
                    ordered,
                    widget.playlist,
                    sourceId: widget.playlist.id,
                  ),
              showCover: true,
              subtitleOverride: byDate && added != null
                  ? s.artistAdded(song.artistLabel, '${added.year}')
                  : null,
              edgePadding: 20,
              onLikePressed: _onSongLikePressed,
              onRatingChanged: _onSongRated,
              optionsBuilder: (context) => [
                if (!widget.playlist.readOnly)
                  ContextMenuAction(
                    entry: ContextMenuEntry.removeFromPlaylist,
                    icon: const Icon(Icons.playlist_remove),
                    label: Text(s.removeFromPlaylist),
                    run: () => _onRemoveFromPlaylist(song),
                  ),
                ...contextMenuActions(
                  context,
                  ref,
                  song,
                  scope: ContextMenuScope.playlistPage,
                  onLike: _onSongLikePressed,
                ),
              ],
            );
          },
        ),
        itemCount: shown.length,
      ),
    ];
  }

  /// The playlist's own menu: order, pin, cover, download, delete…
  Widget _optionsButton(S s, SongListOrder order) => Builder(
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
      SnackBar(content: Text(S.of(context).takenOut)),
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
