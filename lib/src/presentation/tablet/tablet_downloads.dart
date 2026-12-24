import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/saved/saved_parts.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// A downloaded album or playlist, as the tablet Downloads page lists it.
typedef _Collection = ({LibraryItem item, int size, bool isPlaylist});

/// The downloaded songs of an album or playlist, in order.
final _collectionSongsProvider = FutureProvider.autoDispose
    .family<List<LibraryItem>, ({String id, bool isPlaylist})>((
      ref,
      key,
    ) async {
      ref.watch(downloadsRevisionProvider);
      final database = ref.watch(downloadDatabaseProvider);
      final songs = key.isPlaylist
          ? await database.getDownloadedPlaylistSongs(key.id)
          : await database.getDownloadedSongs(key.id);
      final items = [for (final song in songs) song.item];
      if (!key.isPlaylist) {
        items.sort(
          (a, b) => ((a.discNumber ?? 1) * 1000 + a.indexNumber).compareTo(
            (b.discNumber ?? 1) * 1000 + b.indexNumber,
          ),
        );
      }
      return items;
    });

/// Downloads on a tablet in landscape (`design/tablet/Downloads.dc.html`):
/// playlists, albums and songs on the left; the chosen album or playlist,
/// with its songs, on the right.
class TabletDownloads extends ConsumerStatefulWidget {
  const TabletDownloads({required this.counter, super.key});

  /// "2 albums • 1 playlist • 3 songs", as the phone page shows it.
  final Widget counter;

  @override
  ConsumerState<TabletDownloads> createState() => _TabletDownloadsState();
}

class _TabletDownloadsState extends ConsumerState<TabletDownloads> {
  String? _selectedId;
  final _playingSongId = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _playingSongId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final top = MediaQuery.paddingOf(context).top;
    _playingSongId.value = ref.watch(barSongProvider)?.id;
    final playlists = ref.watch(downloadedPlaylistsProvider).valueOrNull;
    final albums = ref.watch(downloadedAlbumsProvider).valueOrNull;
    final songs = ref.watch(standaloneDownloadedSongsProvider).valueOrNull;
    final collections = <_Collection>[
      for (final playlist in playlists ?? const <DownloadedPlaylist>[])
        (item: playlist.item, size: playlist.sizeInBytes, isPlaylist: true),
      for (final album in albums ?? const <DownloadedAlbum>[])
        (item: album.item, size: album.sizeInBytes, isPlaylist: false),
    ];
    final selected =
        collections.where((c) => c.item.id == _selectedId).firstOrNull ??
        collections.firstOrNull;
    final loading = playlists == null || albums == null || songs == null;

    return Scaffold(
      backgroundColor: p.background,
      body: TabletTwoPane(
        sideWidth: 441,
        side: ListView(
          padding: EdgeInsets.fromLTRB(28, 24 + top, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 0, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        s.onThisPhone,
                        style: RondoText.screenTitle.copyWith(
                          fontSize: 32,
                          height: 1.2,
                          color: p.text,
                        ),
                      ),
                    ),
                  ),
                  ...savedPageActions,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 0, 8),
              child: widget.counter,
            ),
            if (loading)
              SongRowsShimmer(
                device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
                count: 6,
              )
            else if (collections.isEmpty && songs.isEmpty)
              const NothingSaved()
            else
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 4, 0, 4),
                child: PackCard(),
              ),
            if (playlists case final list? when list.isNotEmpty) ...[
              _heading(p, s.playlists),
              for (final playlist in list)
                _row(
                  p,
                  item: playlist.item,
                  subtitle: s.playlistOne,
                  size: playlist.sizeInBytes,
                  selected: selected?.item.id == playlist.item.id,
                  onTap: () => setState(() => _selectedId = playlist.item.id),
                  onDelete: () => _delete(
                    playlist.item,
                    playlist.sizeInBytes,
                    () => ref
                        .read(downloadManagerProvider)
                        .deletePlaylist(playlist.item.id),
                  ),
                ),
            ],
            if (albums case final list? when list.isNotEmpty) ...[
              _heading(p, s.albums),
              for (final album in list)
                _row(
                  p,
                  item: album.item,
                  subtitle: album.item.albumArtist ?? '',
                  size: album.sizeInBytes,
                  selected: selected?.item.id == album.item.id,
                  onTap: () => setState(() => _selectedId = album.item.id),
                  onDelete: () => _delete(
                    album.item,
                    album.sizeInBytes,
                    () => ref
                        .read(downloadManagerProvider)
                        .deleteAlbum(album.item.id),
                  ),
                ),
            ],
            if (songs case final list? when list.isNotEmpty) ...[
              _heading(p, s.songs),
              for (final song in list)
                _row(
                  p,
                  item: song.item,
                  subtitle: song.item.albumArtist ?? song.item.artistLabel,
                  size: song.sizeInBytes,
                  selected: false,
                  onTap: () => unawaited(
                    ref.read(playbackProvider.notifier).play(
                      song.item,
                      [for (final s in list) s.item],
                      LibraryItem(
                        id: song.item.albumId ?? song.item.id,
                        name: song.item.albumName ?? '',
                        kind: ItemKind.album,
                        albumArtist: song.item.albumArtist,
                        images: song.item.images,
                      ),
                    ),
                  ),
                  onDelete: () => _delete(
                    song.item,
                    song.sizeInBytes,
                    () => ref
                        .read(downloadManagerProvider)
                        .deleteSong(song.item.id),
                  ),
                ),
            ],
          ],
        ),
        content: selected == null
            ? const SizedBox.shrink()
            : _detail(p, selected, top),
      ),
    );
  }

  Widget _heading(AppPalette p, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 16, 0, 6),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: p.muted,
      ),
    ),
  );

  Widget _row(
    AppPalette p, {
    required LibraryItem item,
    required String subtitle,
    required int size,
    required bool selected,
    required VoidCallback onTap,
    required VoidCallback onDelete,
  }) => Material(
    color: selected ? p.raised : Colors.transparent,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            CoverArt(
              size: 52,
              radius: 6,
              image: ref.watch(imageServiceProvider).itemImage(item),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                      color: p.text,
                    ),
                  ),
                  Text(
                    [
                      if (subtitle.isNotEmpty) subtitle,
                      QueueCachePage.formatBytes(size),
                    ].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: S.of(context).removeFromThisPhone,
              onPressed: onDelete,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              icon: RondoIcon(RondoIcons.trash, size: 20, color: p.muted),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _delete(
    LibraryItem item,
    int size,
    Future<void> Function() run,
  ) async {
    final s = S.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: s.removeSongFromPhone(item.name),
      message: s.freesText(QueueCachePage.formatBytes(size)),
      cancelLabel: s.keepIt,
      confirmLabel: s.remove,
      destructive: true,
    );
    if (confirmed) await run();
  }

  Widget _detail(AppPalette p, _Collection collection, double top) {
    final item = collection.item;
    final songs = ref.watch(
      _collectionSongsProvider((
        id: item.id,
        isPlaylist: collection.isPlaylist,
      )),
    );
    final list = songs.valueOrNull ?? const <LibraryItem>[];
    final busy = ref.watch(setPlaybackProvider) == item.id;
    return CustomScrollView(
      key: ValueKey(item.id),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(36, 32 + top, 40, 16),
          sliver: SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoverArt(
                  size: 200,
                  radius: 12,
                  image: ref.watch(imageServiceProvider).itemImage(item),
                ),
                const SizedBox(width: 28),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: RondoText.screenTitle.copyWith(
                            fontSize: 30,
                            height: 1.2,
                            color: p.text,
                          ),
                        ),
                        if (!collection.isPlaylist &&
                            (item.albumArtist?.isNotEmpty ?? false))
                          Text(
                            item.albumArtist!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                              color: p.accent,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          '${S.of(context).onThisPhone}, '
                          '${QueueCachePage.formatBytes(collection.size)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: p.muted,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            IconButton(
                              tooltip: S.of(context).removeFromThisPhone,
                              onPressed: () => _delete(
                                item,
                                collection.size,
                                () => collection.isPlaylist
                                    ? ref
                                          .read(downloadManagerProvider)
                                          .deletePlaylist(item.id)
                                    : ref
                                          .read(downloadManagerProvider)
                                          .deleteAlbum(item.id),
                              ),
                              icon: RondoIcon(
                                RondoIcons.trash,
                                size: 22,
                                color: p.muted,
                              ),
                            ),
                            IconButton(
                              tooltip: S.of(context).addToQueue,
                              onPressed: list.isEmpty
                                  ? null
                                  : () => unawaited(
                                      ref
                                          .read(playbackProvider.notifier)
                                          .addAllToQueue(list, set: item),
                                    ),
                              icon: RondoIcon(
                                RondoIcons.queue,
                                size: 22,
                                color: p.muted,
                              ),
                            ),
                            const Spacer(),
                            RondoIconButton(
                              icon: RondoIcons.shuffle,
                              label: S.of(context).shuffle,
                              color: p.text,
                              onPressed: list.isEmpty || busy
                                  ? null
                                  : () => unawaited(
                                      ref
                                          .read(setPlaybackProvider.notifier)
                                          .shufflePlay(item, () async => list),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            PrimaryButton(
                              icon: RondoIcons.play,
                              label: S.of(context).play,
                              expand: false,
                              busy: busy,
                              onPressed: list.isEmpty
                                  ? null
                                  : () => unawaited(
                                      ref
                                          .read(setPlaybackProvider.notifier)
                                          .playSongs(item, list),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverList.builder(
          itemCount: list.length,
          itemBuilder: (context, index) => ValueListenableBuilder(
            valueListenable: _playingSongId,
            builder: (context, playingId, _) {
              final song = list[index];
              return SongRowView(
                song: song,
                isPlaying: song.id == playingId,
                position: collection.isPlaylist
                    ? index + 1
                    : (song.indexNumber > 0 ? song.indexNumber : index + 1),
                showCover: collection.isPlaylist,
                edgePadding: 28,
                onTap: (song) => unawaited(
                  ref
                      .read(playbackProvider.notifier)
                      .play(song, list, item, sourceId: item.id),
                ),
                optionsBuilder: (context) => contextMenuActions(
                  context,
                  ref,
                  song,
                  scope: collection.isPlaylist
                      ? ContextMenuScope.playlistPage
                      : ContextMenuScope.albumPage,
                ),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}
