import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/song_list_page.dart';
import 'package:jplayer/src/presentation/widgets/song_order.dart';
import 'package:jplayer/src/presentation/widgets/collection_download_button.dart';
import 'package:jplayer/src/presentation/widgets/resume_set_button.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class InstantMixPage extends ConsumerStatefulWidget {
  const InstantMixPage({required this.mix, super.key});

  final LibraryItem mix;

  @override
  ConsumerState<InstantMixPage> createState() => _InstantMixPageState();
}

class _InstantMixPageState extends ConsumerState<InstantMixPage> {
  @override
  void initState() {
    super.initState();
    ref.read(instantMixesProvider.notifier).refresh(widget.mix.id).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final mixId = widget.mix.id;
    final mix = ref.watch(
      instantMixesProvider.select(
        (mixes) => mixes.where((mix) => mix.item.id == mixId).firstOrNull,
      ),
    );
    final downloaded = mix == null
        ? ref.watch(downloadedPlaylistSongsProvider(mixId))
        : null;
    final s = S.of(context);
    final songs =
        mix?.songs ?? downloaded?.valueOrNull ?? const <LibraryItem>[];
    final imageService = ref.read(imageServiceProvider);
    final isLoading = mix == null && (downloaded?.isLoading ?? false);
    final order = ref.watch(playlistSongOrderProvider(mixId));
    final shown = order.apply(songs);

    return SongListPage(
      name: widget.mix.name,
      lines: [
        [
          if (songs.isNotEmpty) s.songCount(songs.length),
          ?lengthLabel(
            s,
            songs.fold(Duration.zero, (sum, song) => sum + song.duration),
          ),
        ].join(', '),
        if (mix != null &&
            !isSoundMixSeed(mix.seed) &&
            !isGenreRadioSeed(mix.seed) &&
            !isGenreShuffleSeed(mix.seed))
          s.basedOn(mix.seed.name),
      ],
      covers: switch (ref.watch(imageServiceProvider).ownCover(widget.mix)) {
        final own? => [own],
        null => [
          for (final song in songs.take(4)) imageService.itemImage(song),
        ],
      },
      onCoverTap: () => unawaited(
        showPlaylistCoverEditor(context, widget.mix, songs: songs),
      ),
      isPlayLoading: ref.watch(setPlaybackProvider) == mixId,
      belowButtons: [ResumeSetButton(item: widget.mix)],
      onPlay: () {
        final playback = ref.read(setPlaybackProvider.notifier);
        if (!order.isDefault && shown.isNotEmpty) {
          playback.playSongs(widget.mix, shown).ignore();
        } else if (mix != null) {
          playback.playInstantMix(mix).ignore();
        } else if (songs.isNotEmpty) {
          playback.playPlaylist(widget.mix).ignore();
        }
      },
      onShuffle: () => ref
          .read(setPlaybackProvider.notifier)
          .shufflePlay(widget.mix, () async => songs)
          .ignore(),
      actions: [
        SongListOrderButton(
          playlistSongListOrder(context, ref, mixId, ownOrderLabel: s.mixOrder),
        ),
      ],
      order: playlistSongListOrder(
        context,
        ref,
        mixId,
        ownOrderLabel: s.mixOrder,
      ),
      saved: CollectionDownloadButton(
        item: widget.mix,
        songs: () async => songs,
        songsKey: songs,
      ),
      slivers: [
        if (songs.isEmpty && !isLoading)
          SliverFillRemaining(
            hasScrollBody: false,
            child: StateMessage(
              icon: RondoIcons.mix,
              title: s.mixGone,
              message: s.mixGoneNote,
            ),
          )
        else
          SongListSliver(
            songs: shown,
            set: widget.mix,
            showCover: true,
            edgePadding: 20,
            onItemUpdated: (song) =>
                ref.read(instantMixesProvider.notifier).updateSong(mixId, song),
          ),
      ],
    );
  }
}
