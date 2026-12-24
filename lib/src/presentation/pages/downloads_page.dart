import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/trip_pack_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/saved/saved_parts.dart';
import 'package:jplayer/src/presentation/tablet/tablet_downloads.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

@visibleForTesting
class DownloadsPageKeys {
  @visibleForTesting
  const DownloadsPageKeys({
    required this.counterText,
  });

  final Key counterText;
}

/// `Offline`: what is on this phone, `OfflineNone` when that is nothing.
class DownloadsPage extends StatelessWidget {
  const DownloadsPage({
    @visibleForTesting this.testKeys,
    super.key,
  });

  final DownloadsPageKeys? testKeys;

  void _onAlbumTap(BuildContext context, DownloadedAlbum album) =>
      context.pushNamed(
        branchAwareName(context, Routes.album),
        extra: {'album': album.item},
      );

  void _onPlaylistTap(BuildContext context, DownloadedPlaylist playlist) {
    final item = playlist.item;
    switch (EphemeralPlaylistId.parse(item.id)?.kind) {
      case EphemeralPlaylistKind.likedSongs:
        context.pushNamed(branchAwareName(context, Routes.favouriteSongs));
      case EphemeralPlaylistKind.onRepeat:
        context.pushNamed(branchAwareName(context, Routes.onRepeat));
      case EphemeralPlaylistKind.instantMix:
      case EphemeralPlaylistKind.soundMix:
      case EphemeralPlaylistKind.genreInstantMix:
        context.pushNamed(
          branchAwareName(context, Routes.instantMix),
          extra: {'mix': item},
        );
      case EphemeralPlaylistKind.genreMix:
      case EphemeralPlaylistKind.genreDiscovery:
      case EphemeralPlaylistKind.dailyMix:
        context.pushNamed(
          branchAwareName(context, Routes.generatedPlaylist),
          extra: {'playlist': item},
        );
      case EphemeralPlaylistKind.drift:
        break;
      case EphemeralPlaylistKind.smart:
      case null:
        context.pushNamed(Routes.playlist.name, extra: {'playlist': item});
    }
  }

  Future<void> _play(
    BuildContext context,
    LibraryItem item,
    Future<SetPlaybackResult> Function() start,
  ) async {
    try {
      final result = await start();
      if (result == SetPlaybackResult.empty && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).nothingToPlay(item.name))),
        );
      }
    } on Object catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).couldNotPlay(item.name))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => TabletLayout.of(context)
      ? TabletDownloads(counter: _Counter(textKey: testKeys?.counterText))
      : Consumer(builder: _phone);

  Widget _phone(BuildContext context, WidgetRef ref, Widget? _) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final albums = ref.watch(downloadedAlbumsProvider);
    final playlists = ref.watch(downloadedPlaylistsProvider);
    final songs = ref.watch(downloadedSongsProvider);
    final loaded = albums.hasValue && playlists.hasValue && songs.hasValue;
    final error = albums.error ?? playlists.error ?? songs.error;
    final empty =
        loaded &&
        albums.requireValue.isEmpty &&
        playlists.requireValue.isEmpty &&
        songs.requireValue.isEmpty;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const BackHeader(actions: savedPageActions),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  if (empty)
                    const SliverToBoxAdapter(child: NothingSaved())
                  else ...[
                    SliverToBoxAdapter(child: PageTitle(s.onThisPhone)),
                    if (!loaded && error != null)
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 420,
                          child: StateMessage(
                            icon: RondoIcons.warning,
                            title: s.savedMusicUnreadable,
                            message: '$error',
                            isError: true,
                          ),
                        ),
                      )
                    else if (!loaded)
                      SliverToBoxAdapter(
                        child: SongRowsShimmer(
                          device: DeviceType.fromScreenSize(
                            MediaQuery.sizeOf(context),
                          ),
                          count: 6,
                        ),
                      )
                    else
                      ..._saved(
                        context,
                        ref,
                        albums.requireValue,
                        playlists.requireValue,
                        songs.requireValue,
                      ),
                  ],
                  const SliverBarInset(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _saved(
    BuildContext context,
    WidgetRef ref,
    List<DownloadedAlbum> albums,
    List<DownloadedPlaylist> playlists,
    List<DownloadedSong> songs,
  ) {
    final s = S.of(context);
    final auto = ref.watch(autoSaverProvider);
    // Songs a playlist needs stay with it, so an album made of nothing else
    // can't be removed on its own.
    final whole = ref.watch(wholeAlbumIdsProvider).valueOrNull;
    final loose = {
      for (final song
          in ref.watch(standaloneDownloadedSongsProvider).valueOrNull ??
              const <DownloadedSong>[])
        song.item.albumId,
    };
    final entries = <(DateTime, Widget)>[
      for (final playlist in playlists)
        (
          playlist.downloadDate,
          _playlistRow(context, ref, playlist),
        ),
      for (final album in albums)
        (
          album.downloadDate,
          DownloadedAlbumView(
            key: ValueKey(album.item.id),
            album: album,
            onTap: (album) => _onAlbumTap(context, album),
            onPlayPressed: (album) => _play(
              context,
              album.item,
              () =>
                  ref.read(setPlaybackProvider.notifier).playAlbum(album.item),
            ),
            onDelete:
                whole == null ||
                    whole.contains(album.item.id) ||
                    loose.contains(album.item.id)
                ? (album) => ref
                      .read(downloadManagerProvider)
                      .deleteAlbum(album.item.id)
                : null,
            menu: [
              if (auto.albums.containsKey(album.item.id))
                SheetAction(
                  icon: RondoIcons.bookmark,
                  label: s.keepForGood,
                  onTap: () => unawaited(
                    ref.read(autoSaverProvider.notifier).keep(album.item.id),
                  ),
                ),
            ],
          ),
        ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    return [
      SliverToBoxAdapter(
        child: SavedOverview(
          key: testKeys?.counterText,
          albums: albums.length,
          songs: songs,
        ),
      ),
      if (entries.isNotEmpty)
        SliverToBoxAdapter(child: SectionHeader(s.savedList)),
      SliverList.builder(
        itemCount: entries.length,
        itemBuilder: (_, index) => entries[index].$2,
      ),
      if (songs.isNotEmpty) ...[
        if (entries.isNotEmpty)
          SliverToBoxAdapter(
            child: SectionHeader(
              s.songs,
              trailing: Text(
                '${songs.length}',
                style: RondoText.body.copyWith(
                  color: AppPalette.from(context).muted,
                ),
              ),
            ),
          ),
        SongListSliver(
          songs: [for (final song in songs) song.item],
          edgePadding: 20,
          onItemUpdated: (_) {},
        ),
      ],
    ];
  }

  Widget _playlistRow(
    BuildContext context,
    WidgetRef ref,
    DownloadedPlaylist playlist,
  ) => Consumer(
    key: ValueKey(playlist.item.id),
    builder: (context, ref, _) {
      final s = S.of(context);
      final count = ref
          .watch(savedPlaylistSongCountProvider(playlist.item.id))
          .valueOrNull;
      return DownloadedPlaylistView(
        playlist: playlist,
        subtitle: count == null
            ? null
            : s.playlistWithSongs(s.songCount(count)),
        onTap: (playlist) => _onPlaylistTap(context, playlist),
        onPlayPressed: (playlist) => _play(
          context,
          playlist.item,
          () => ref
              .read(setPlaybackProvider.notifier)
              .playPlaylist(playlist.item),
        ),
        onDelete: (playlist) =>
            ref.read(downloadManagerProvider).deletePlaylist(playlist.item.id),
      );
    },
  );
}

class _Counter extends ConsumerWidget {
  const _Counter({this.textKey});

  final Key? textKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final albums = ref.watch(downloadedAlbumsProvider).valueOrNull ?? const [];
    final playlists =
        ref.watch(downloadedPlaylistsProvider).valueOrNull ?? const [];
    final songs = ref.watch(downloadedSongsProvider).valueOrNull ?? const [];
    return Text(
      [
        s.albumCount(albums.length),
        if (playlists.isNotEmpty) s.playlistCount(playlists.length),
        if (songs.isNotEmpty) s.songCount(songs.length),
      ].join(', '),
      key: textKey,
      style: RondoText.caption.copyWith(
        color: AppPalette.from(context).muted,
      ),
    );
  }
}
