import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// What was left halfway, the latest first; offline only what is saved.
final leftOffProvider = FutureProvider<List<ResumePoint>>((ref) async {
  final points = ref.watch(jumpBackInProvider);
  if (points.isEmpty || !ref.watch(isOfflineProvider)) return points;
  final albums = await wholeSavedAlbums(
    ref,
    points.map((point) => point.item.id),
  );
  final playlists = {
    for (final list in await ref.watch(downloadedPlaylistsProvider.future))
      list.item.id,
  };
  return [
    for (final point in points)
      if (albums.contains(point.item.id) || playlists.contains(point.item.id))
        point,
  ];
});

/// What is left of an album: the rest of the song and the songs after it.
/// Null when its songs aren't known.
Duration? timeLeft(ResumePoint point, Map<String, HistoryAlbum> albums) {
  final album = albums[point.item.id];
  if (album == null) return null;
  final index = album.positionOf(point.songId) - 1;
  if (index < 0) return null;
  final rest = album.songs
      .skip(index)
      .fold(Duration.zero, (sum, song) => sum + song.duration);
  final left = rest - point.position;
  return left.isNegative ? Duration.zero : left;
}

double leftOffProgress(ResumePoint point) =>
    point.songCount == 0 ? 0 : (point.songIndex + 0.5) / point.songCount;

/// "Where you left off": the last album large, the ones before it as small
/// cards (board `Home`).
class LeftOffSection extends ConsumerWidget {
  const LeftOffSection({
    required this.points,
    this.edge = 20,
    this.topMargin = 6,
    super.key,
  });

  final List<ResumePoint> points;
  final double edge;
  final double topMargin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = points.skip(1).take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(edge, topMargin, edge, 0),
          child: _Hero(point: points.first),
        ),
        if (next.isNotEmpty) ...[
          const SizedBox(height: 22),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: edge),
            child: Row(
              spacing: 14,
              children: [for (final point in next) _NextCard(point: point)],
            ),
          ),
        ],
      ],
    );
  }
}

Future<void> _carryOn(WidgetRef ref, ResumePoint point) async {
  final toggled = toggleQueueSource(ref, point.item.id);
  if (toggled != null) return toggled;
  final messenger = ScaffoldMessenger.maybeOf(ref.context);
  final s = S.of(ref.context);
  final name = point.item.name;
  try {
    final result = await ref.read(setPlaybackProvider.notifier).resume(point);
    if (result == SetPlaybackResult.empty) {
      messenger?.showSnackBar(SnackBar(content: Text(s.nothingToPlay(name))));
    }
  } on Object {
    messenger?.showSnackBar(SnackBar(content: Text(s.couldNotPlay(name))));
  }
}

void _open(BuildContext context, WidgetRef ref, LibraryItem item) {
  final (route, key) = switch (item.kind) {
    ItemKind.artist => (Routes.artist, 'artist'),
    ItemKind.playlist when isLikedSongsId(item.id) => (
      Routes.favouriteSongs,
      '',
    ),
    ItemKind.playlist when isInstantMixId(item.id) => (
      Routes.instantMix,
      'mix',
    ),
    ItemKind.playlist => (Routes.playlist, 'playlist'),
    _ => (Routes.album, 'album'),
  };
  if (key == 'playlist') {
    ref.read(currentPlaylistProvider.notifier).setPlaylist(item);
  }
  unawaited(
    context.pushNamed(branchAwareName(context, route), extra: {key: item}),
  );
}

bool _isPlaying(WidgetRef ref, ResumePoint point) => switch (ref.watch(
  queueSourceStatus(point.item.id),
)) {
  PlaybackStatus.playing || PlaybackStatus.buffering => true,
  _ => false,
};

class _Hero extends ConsumerWidget {
  const _Hero({required this.point});

  final ResumePoint point;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final item = point.item;
    final albums = ref.watch(libraryAlbumsProvider).valueOrNull ?? const {};
    final left = timeLeft(point, albums);
    final artist = item.kind == ItemKind.album
        ? item.albumArtist ?? item.artistLabel
        : '';
    final image = ref.watch(imageServiceProvider).itemImage(item);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        // Large text needs the width more than the cover does.
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final cover = wide
            ? 236.0
            : (constraints.maxWidth * (scale > 1.4 ? 0.34 : 0.48)).clamp(
                96.0,
                178.0,
              );
        final ring = wide ? 68.0 : 58.0;
        final soft = RondoText.caption.copyWith(
          fontSize: wide ? 15 : 14,
          color: p.soft,
        );
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Semantics(
                  button: true,
                  label: item.name,
                  child: GestureDetector(
                    onTap: () => _open(context, ref, item),
                    child: CoverArt(
                      size: cover,
                      radius: wide ? 18 : 16,
                      image: image,
                    ),
                  ),
                ),
              ),
              SizedBox(width: wide ? 26 : 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.whereYouLeftOff, style: soft),
                    SizedBox(height: wide ? 6 : 4),
                    GestureDetector(
                      onTap: () => _open(context, ref, item),
                      child: Text(
                        item.name,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.heroTitle.copyWith(
                          fontSize: wide ? 44 : 25,
                          height: wide ? 1.02 : 1.12,
                          color: p.text,
                        ),
                      ),
                    ),
                    if (artist.isNotEmpty) ...[
                      SizedBox(height: wide ? 8 : 6),
                      Text(
                        artist,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: soft.copyWith(fontSize: wide ? 17 : 14),
                      ),
                    ],
                    const Spacer(),
                    const SizedBox(height: 12),
                    MergeSemantics(
                      child: Semantics(
                        button: true,
                        label: s.carryOnPlaying,
                        child: InkWell(
                          onTap: () => unawaited(_carryOn(ref, point)),
                          borderRadius: BorderRadius.circular(ring / 2),
                          child: Row(
                            children: [
                              ProgressRing(
                                size: ring,
                                value: leftOffProgress(point),
                                child: RondoIcon(
                                  _isPlaying(ref, point)
                                      ? RondoIcons.pause
                                      : RondoIcons.play,
                                  size: wide ? 26 : 22,
                                  color: p.text,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  [
                                    s.songOfSongs(
                                      point.songIndex + 1,
                                      '${point.songCount}',
                                    ),
                                    if (left != null)
                                      if (lengthLabel(s, left) case final time?)
                                        s.minutesLeft(time),
                                  ].join('\n'),
                                  style: RondoText.caption.copyWith(
                                    fontSize: wide ? 15 : 13,
                                    height: 1.4,
                                    color: p.soft,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NextCard extends ConsumerWidget {
  const _NextCard({required this.point});

  final ResumePoint point;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return SizedBox(
      width: 236,
      child: Semantics(
        button: true,
        hint: s.carryOnPlaying,
        child: InkWell(
          onTap: () => unawaited(_carryOn(ref, point)),
          onLongPress: () => _open(context, ref, point.item),
          borderRadius: BorderRadius.circular(12),
          child: Row(
            children: [
              CoverArt(
                size: 60,
                radius: 12,
                image: ref.watch(imageServiceProvider).itemImage(point.item),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TitleLines(
                  title: point.item.name,
                  subtitle: s.songOfSongs(
                    point.songIndex + 1,
                    '${point.songCount}',
                  ),
                  titleStyle: RondoText.button,
                ),
              ),
              const SizedBox(width: 12),
              ProgressRing(
                size: 38,
                value: leftOffProgress(point),
                child: RondoIcon(
                  _isPlaying(ref, point) ? RondoIcons.pause : RondoIcons.play,
                  size: 12,
                  color: p.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
