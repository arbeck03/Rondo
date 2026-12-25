import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The saved albums and songs with every word of [query] in their name,
/// artist or album; those whose name starts with it first.
({List<LibraryItem> albums, List<LibraryItem> songs}) searchSaved(
  String query, {
  required Iterable<LibraryItem> albums,
  required Iterable<LibraryItem> songs,
}) {
  final asked = query.trim().toLowerCase();
  final words = asked.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
  List<LibraryItem> found(Iterable<LibraryItem> items) {
    if (words.isEmpty) return const [];
    final matches = [
      for (final item in items)
        if ([
              item.name,
              ItemText.artist(item),
              item.albumName ?? '',
            ].join(' ').toLowerCase()
            case final text when words.every(text.contains))
          item,
    ];
    int rank(LibraryItem item) {
      final name = item.name.toLowerCase();
      return name.startsWith(asked)
          ? 0
          : name.contains(asked)
          ? 1
          : 2;
    }

    return matches..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0
          ? byRank
          : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  }

  return (albums: found(albums), songs: found(songs));
}

/// What is found on this computer, while the server can't be asked.
final AutoDisposeProviderFamily<
  ({List<LibraryItem> albums, List<LibraryItem> songs}),
  String
>
savedSearchProvider = Provider.autoDispose.family(
  (ref, query) => searchSaved(
    query,
    albums: [
      for (final album
          in ref.watch(downloadedAlbumsProvider).valueOrNull ??
              const <DownloadedAlbum>[])
        album.item,
    ],
    songs: [
      for (final song
          in ref.watch(downloadedSongsProvider).valueOrNull ??
              const <DownloadedSong>[])
        song.item,
    ],
  ),
);

/// The results page without the server: the saved albums and songs.
class OfflineSearch extends ConsumerWidget {
  const OfflineSearch({required this.query, super.key});

  final String query;

  static const _albums = 12;
  static const _songs = 200;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final (:albums, :songs) = ref.watch(savedSearchProvider(query));
    final images = ref.watch(imageServiceProvider);
    if (albums.isEmpty && songs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 60),
        child: DeskEmptyState(
          icon: DeskIcons.offline,
          title: s.nothingSavedMatches(query),
          message: s.offlineSearchHint,
        ),
      );
    }
    final playing = ref.watch(barSongProvider)?.id;
    final columns = [
      SongColumn(label: s.artist, width: 200, artist: true, hideBelow: 640),
      SongColumn(label: s.album, width: 220, hideBelow: 760),
      SongColumn(label: s.format, width: 88, hideBelow: 900),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.offlineSearchHint,
          style: DeskText.menu.copyWith(color: palette.muted),
        ),
        const SizedBox(height: 24),
        if (albums.isNotEmpty) ...[
          DeskSectionHeader(title: s.albums),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 24,
            children: [
              for (final album in albums.take(_albums))
                SizedBox(
                  width: 160,
                  child: DeskMediaCard(
                    title: album.name,
                    subtitle: ItemText.artist(album),
                    image: images.itemImageOrNull(album, size: 320),
                    playLabel: s.playItem(album.name),
                    onPlay: () => unawaited(playItem(context, ref, album)),
                    onPressed: () => openItem(context, album),
                    onSecondaryTap: (position) => unawaited(
                      showItemMenu(context, ref, album, position: position),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),
        ],
        if (songs.isNotEmpty) ...[
          DeskSectionHeader(title: s.songs),
          const SizedBox(height: 8),
          SongTableHeader(
            titleLabel: s.title,
            columns: columns,
            durationLabel: s.time,
          ),
          for (final (index, song) in songs.take(_songs).indexed)
            SizedBox(
              height: SongRow.heightOf(context),
              child: SongTableColumns(
                columns: columns,
                child: SongRow(
                  playing: song.id == playing,
                  data: SongRowData(
                    number: '${index + 1}',
                    title: song.name,
                    artist: ItemText.artist(song),
                    duration: formatDuration(song.duration),
                    image: images.itemImageOrNull(song, size: 80),
                    values: [
                      ItemText.artist(song),
                      song.albumName ?? '',
                      ItemText.format(song),
                    ],
                    favourite: song.userData.isFavorite,
                    downloaded: true,
                  ),
                  onPressed: () => playSong(ref, song, songs),
                  onFavourite: () => unawaited(toggleFavourite(ref, song)),
                  onMenu: (position) => unawaited(
                    showItemMenu(context, ref, song, position: position),
                  ),
                  favouriteLabel: song.userData.isFavorite
                      ? s.removeFromFavourites
                      : s.addToFavourites,
                  menuLabel: s.optionsFor(song.name),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
