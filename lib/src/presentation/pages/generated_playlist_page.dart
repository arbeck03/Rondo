import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/recommendations/mix_maker.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_filter.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/song_list_page.dart';
import 'package:jplayer/src/presentation/widgets/song_order.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/widgets/collection_download_button.dart';
import 'package:jplayer/src/presentation/widgets/line_slider.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// A mix (board `Mix`): why it is there, two sliders that draw it anew, and
/// the reason beside every song. The server's own genre mixes have neither.
class GeneratedPlaylistPage extends ConsumerWidget {
  const GeneratedPlaylistPage({required this.playlist, super.key});

  final LibraryItem playlist;

  String _intro(S s, String slug, String songs) => switch (MixMaker.partOf(
    slug,
  )) {
    DayPart.morning => s.mixIntroMorning(songs),
    DayPart.afternoon => s.mixIntroAfternoon(songs),
    DayPart.evening => s.mixIntroEvening(songs),
    DayPart.night => s.mixIntroNight(songs),
    null when slug == MixMaker.waiting => s.mixIntroWaiting(songs),
    null when slug.startsWith(MixMaker.steadyPrefix) => s.mixIntroSteady(
      songs,
      playlist.name.toLowerCase(),
    ),
    null => switch (playlist.overview) {
      final about? when about.isNotEmpty => s.mixIntroOther(songs, about),
      _ => songs,
    },
  };

  static String _why(S s, MixReason reason) => switch (reason.kind) {
    MixReasonKind.neverPlayed => s.whyNeverPlayed,
    MixReasonKind.lovedLongAgo => s.whyLovedLongAgo(reason.count),
    MixReasonKind.notForLong => s.whyNotForLong(reason.count),
    MixReasonKind.partOfDay => switch (reason.part!) {
      DayPart.morning => s.whyMorning,
      DayPart.afternoon => s.whyAfternoon,
      DayPart.evening => s.whyEvening,
      DayPart.night => s.whyNight,
    },
    MixReasonKind.loved => s.whyLoved,
    MixReasonKind.played => s.whyPlayed(reason.count),
    MixReasonKind.artist => s.whyArtist,
    MixReasonKind.likeArtist => s.whyLikeArtist(reason.name!),
    MixReasonKind.family => s.whyGenre(reason.name!.toLowerCase()),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    const edgePadding = 20.0;
    final s = S.of(context);
    final isOffline = ref.watch(isOfflineProvider);
    final today = ref.watch(todaysPlaylistSongsProvider(playlist.id));
    final downloaded = ref.watch(downloadedPlaylistSongsProvider(playlist.id));
    final items =
        today.valueOrNull ?? downloaded.valueOrNull ?? const <LibraryItem>[];
    final order = ref.watch(playlistSongOrderProvider(playlist.id));
    final ordered = order.apply(items);
    final shown = filterSongsByQuery(
      ordered,
      ref.watch(playlistSearchQueryProvider(playlist.id)),
    );
    final coverSongs = ref
        .watch(todaysPlaylistsProvider)
        .valueOrNull
        ?.firstWhereOrNull((candidate) => candidate.item.id == playlist.id)
        ?.coverSongs;
    final imageService = ref.read(imageServiceProvider);
    final isLoading = today.isLoading || downloaded.isLoading;
    final slug = mixSlugOf(playlist.id);
    final maker = slug == null ? null : ref.watch(mixMakerProvider);

    return SongListPage(
      name: playlist.name,
      intro: slug == null || items.isEmpty
          ? null
          : Text(
              _intro(s, slug, s.songCount(items.length)),
              style: RondoText.body.copyWith(
                fontSize: 15,
                height: 1.45,
                color: AppPalette.from(context).soft,
              ),
            ),
      belowButtons: [
        if (maker != null &&
            today.hasValue &&
            MixMaker.isTunable(slug) &&
            items.isNotEmpty)
          _MixSliders(playlistId: playlist.id, slug: slug!, maker: maker),
      ],
      lines: [
        [
          if (items.isNotEmpty) s.songCount(items.length),
          ?lengthLabel(
            s,
            items.fold(Duration.zero, (sum, song) => sum + song.duration),
          ),
        ].join(', '),
      ],
      covers: switch (ref.watch(
        customPlaylistCoverProvider(playlist.id),
      )) {
        final custom? => [FileImage(custom)],
        // A mix says why it is there instead of showing covers.
        null when slug != null => const [],
        null => [
          for (final song in (coverSongs ?? items).take(4))
            imageService.itemImage(song),
        ],
      },
      isPlayLoading: ref.watch(setPlaybackProvider) == playlist.id,
      onPlay: () {
        final playback = ref.read(setPlaybackProvider.notifier);
        (order.isDefault
                ? playback.playGeneratedPlaylist(playlist)
                : playback.playSongs(playlist, ordered))
            .ignore();
      },
      onShuffle: () {
        final playback = ref.read(setPlaybackProvider.notifier);
        playback
            .shufflePlay(
              playlist,
              () => playback.generatedPlaylistSongs(playlist.id),
            )
            .ignore();
      },
      actions: [
        SongListOrderButton(playlistSongListOrder(context, ref, playlist.id)),
      ],
      order: playlistSongListOrder(context, ref, playlist.id),
      onSearchChanged: (query) =>
          ref.read(playlistSearchQueryProvider(playlist.id).notifier).state =
              query,
      saved: CollectionDownloadButton(
        item: playlist,
        songs: () => ref.read(playlistSongsSourceProvider).songsOf(playlist.id),
      ),
      slivers: [
        if (items.isNotEmpty && shown.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: StateMessage(
              icon: RondoIcons.search,
              title: s.noSongsMatchTitle,
              message: s.tryAnotherWord,
            ),
          )
        else if (items.isNotEmpty)
          SongListSliver(
            songs: shown,
            queue: ordered,
            set: today.hasValue ? null : playlist,
            showCover: true,
            edgePadding: edgePadding,
            showMore: slug == null,
            subtitleOf: maker == null
                ? null
                : (song) => [
                    song.artistLabel,
                    if (maker.reasonOf(song, slug!) case final reason?)
                      _why(s, reason),
                  ].where((part) => part.isNotEmpty).join('. '),
            trailingOf: slug == null || !today.hasValue
                ? null
                : (song) => RondoIconButton(
                    icon: RondoIcons.close,
                    size: 18,
                    label: s.notInThisMix(song.name),
                    color: AppPalette.from(context).muted,
                    onPressed: () => unawaited(
                      ref
                          .read(
                            todaysPlaylistSongsProvider(playlist.id).notifier,
                          )
                          .remove(song),
                    ),
                  ),
            onItemUpdated: today.hasValue
                ? ref
                      .read(todaysPlaylistSongsProvider(playlist.id).notifier)
                      .updateItem
                : (_) {},
          )
        else if (isLoading)
          SliverToBoxAdapter(
            child: SongRowsShimmer(
              device: device,
              count: 8,
              edgePadding: edgePadding,
            ),
          )
        else
          SliverFillRemaining(
            hasScrollBody: false,
            child: isOffline
                ? StateMessage(
                    icon: RondoIcons.cloudOff,
                    title: s.listNeedsConnection,
                  )
                : StateMessage(
                    icon: RondoIcons.playlist,
                    title: today.hasError
                        ? s.couldNotLoadSongs
                        : s.noSongsYetTitle,
                    isError: today.hasError,
                    actionLabel: today.hasError ? s.tryAgain : null,
                    onAction: today.hasError
                        ? () => ref.invalidate(
                            todaysPlaylistSongsProvider(playlist.id),
                          )
                        : null,
                  ),
          ),
      ],
    );
  }
}

class _MixSliders extends ConsumerWidget {
  const _MixSliders({
    required this.playlistId,
    required this.slug,
    required this.maker,
  });

  final String playlistId;
  final String slug;
  final MixMaker maker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final tuning = ref.watch(mixTuningProvider(playlistId));
    void set(MixTuning next) =>
        ref.read(mixTuningProvider(playlistId).notifier).state = next;
    void draw(double _) {
      final songs = maker.songs(
        slug,
        tuning: ref.read(mixTuningProvider(playlistId)),
      );
      if (songs.isEmpty) return;
      unawaited(
        ref
            .read(todaysPlaylistSongsProvider(playlistId).notifier)
            .replace(songs),
      );
    }

    final sliders = [
      // All of "Never played" is as forgotten as can be.
      if (slug != MixMaker.waiting)
        _MixSlider(
          left: s.mixKnown,
          right: s.mixForgotten,
          label: s.mixKnownSlider,
          value: tuning.forgotten,
          onChanged: (value) =>
              set(MixTuning(forgotten: value, loud: tuning.loud)),
          onChangeEnd: draw,
        ),
      // Needs the loudness in the files.
      if (ref.watch(libraryLoudnessKnownProvider))
        _MixSlider(
          left: s.mixCalm,
          right: s.mixLoud,
          label: s.mixCalmSlider,
          value: tuning.loud,
          onChanged: (value) =>
              set(MixTuning(forgotten: tuning.forgotten, loud: value)),
          onChangeEnd: draw,
        ),
    ];
    return sliders.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(children: sliders),
          );
  }
}

class _MixSlider extends StatelessWidget {
  const _MixSlider({
    required this.left,
    required this.right,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String left;
  final String right;
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final style = RondoText.caption.copyWith(
      fontSize: 14,
      color: AppPalette.from(context).soft,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        spacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 74),
            child: ExcludeSemantics(child: Text(left, style: style)),
          ),
          Expanded(
            child: LineSlider(
              value: value,
              semanticLabel: label,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 74),
            child: ExcludeSemantics(
              child: Text(right, textAlign: TextAlign.end, style: style),
            ),
          ),
        ],
      ),
    );
  }
}
