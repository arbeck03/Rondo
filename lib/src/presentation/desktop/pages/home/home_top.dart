import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/drift_ring.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/drift_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/tune_drift_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The top of Home: Drift, and beside it what was left unfinished.
class HomeTop extends StatelessWidget {
  const HomeTop({required this.drift, required this.leftOff, super.key});

  final bool drift;
  final bool leftOff;

  @override
  Widget build(BuildContext context) {
    if (!drift && !leftOff) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Beside each other while Drift's own part keeps room for its words.
        final beside = constraints.maxWidth >= 860;
        if (!drift) {
          return const LeftOff(wide: true);
        }
        if (!leftOff) return const DriftPart();
        if (beside) {
          return const Row(
            spacing: 32,
            children: [
              Expanded(child: DriftPart()),
              SizedBox(width: 320, child: LeftOff()),
            ],
          );
        }
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [DriftPart(), LeftOff(wide: true)],
        );
      },
    );
  }
}

/// The ring and its words: Drift chooses from the listener's own taste, with
/// a reason for the song that plays. While recommendations are switched off
/// the ring plays and pauses what plays, or shuffles the library.
class DriftPart extends ConsumerStatefulWidget {
  const DriftPart({super.key});

  @override
  ConsumerState<DriftPart> createState() => _DriftPartState();
}

class _DriftPartState extends ConsumerState<DriftPart> {
  static const _songs = 200;
  var _starting = false;

  Future<void> _press() async {
    if (ref.read(driftShownProvider)) return _pressDrift();
    if (ref.read(barHasQueueProvider)) {
      return ref.read(barControlsProvider).togglePlay();
    }
    final library = ref.read(currentLibraryProvider).valueOrNull;
    if (_starting || library == null) return;
    setState(() => _starting = true);
    final failed = S.of(context).couldNotStartDrift;
    try {
      final result = await ref.read(setPlaybackProvider.notifier).shufflePlay(
        library,
        () async {
          final page = await ref
              .read(mediaServerClientProvider)
              .getAllSongs(
                LibraryQuery(
                  libraryId: library.id,
                  sort: ItemSort.random,
                  limit: _songs,
                ),
              );
          return page.items;
        },
      );
      if (result == SetPlaybackResult.empty && mounted) {
        showDeskToast(context, failed);
      }
    } on Object {
      if (mounted) showDeskToast(context, failed);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _pressDrift() async {
    final result = await ref.read(driftProvider.notifier).press();
    if (!mounted || result == DriftResult.started) return;
    final s = S.of(context);
    showDeskToast(
      context,
      result == DriftResult.nothing ? s.driftNothing : s.driftUnavailable,
    );
  }

  /// Everything, and the moods there are songs for. Calm and Loud need the
  /// sound of the songs, which only some servers can tell.
  List<DriftStart> _starts() {
    final faces = ref.watch(driftFacesProvider).valueOrNull ?? const {};
    final hasSound = !(ref.watch(soundProvider)?.isEmpty ?? true);
    return [
      DriftStart.everything,
      if (hasSound) ...[DriftStart.calm, DriftStart.loud],
      for (final start in const [DriftStart.forgotten, DriftStart.neverPlayed])
        if (faces.containsKey(start)) start,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final shown = ref.watch(driftShownProvider);
    final drift = ref.watch(driftProvider);
    final on = ref.watch(driftOnProvider);
    final song = !shown || on ? ref.watch(barSongProvider) : null;
    final playing = ref.watch(barPlayingProvider) && (!shown || on);
    final why = song == null ? null : drift.why[song.id]?.firstOrNull;
    final cover = song == null
        ? null
        : ref.watch(imageServiceProvider).itemImageOrNull(song, size: 160);
    return Row(
      spacing: 32,
      children: [
        DriftRing(
          playing: playing,
          label: playing ? s.pause : s.playItem(s.drift),
          cover: cover,
          onPressed: _starting || drift.busy ? null : () => unawaited(_press()),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  s.drift,
                  style: DeskText.hero.copyWith(color: palette.text),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                song?.name ??
                    switch (drift.from) {
                      final from? => s.driftIdleFrom(from.name),
                      _ => s.driftIdle,
                    },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.body.copyWith(
                  fontSize: 18,
                  color: palette.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                song == null
                    ? drift.busy
                          ? s.driftChoosing
                          : s.driftIdleHint
                    : [
                        ItemText.artist(song),
                        if (on && why != null)
                          driftReasonText(
                            s,
                            why,
                            now: ref.watch(clockProvider)(),
                          ),
                      ].join('. '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DeskText.body.copyWith(
                  fontWeight: FontWeight.w400,
                  color: palette.muted,
                ),
              ),
              if (shown) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final start in _starts())
                      DeskChip(
                        label: driftName(s, start),
                        pressed: drift.start == start,
                        onPressed: drift.busy
                            ? null
                            : () => unawaited(startDrift(context, ref, start)),
                      ),
                    if (drift.from case final from?)
                      DeskChip(
                        label: from.name,
                        pressed: true,
                        onPressed: () =>
                            unawaited(showTuneDriftDialog(context)),
                      ),
                    PillButton(
                      label: s.tune,
                      style: PillStyle.ghost,
                      onPressed: () => unawaited(showTuneDriftDialog(context)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// How long the album or playlist of a resume point goes on after it, from
/// the songs' lengths. Null when the songs can't be read.
final AutoDisposeFutureProviderFamily<Duration?, ResumePoint>
_timeLeftProvider = FutureProvider.autoDispose.family((ref, point) async {
  try {
    final songs = await switch (point.item.kind) {
      ItemKind.album =>
        ref.watch(setPlaybackProvider.notifier).albumSongs(point.item.id),
      _ => Future.value(const <LibraryItem>[]),
    };
    final at = songs.indexWhere((song) => song.id == point.songId);
    if (at < 0) return null;
    final left = songs
        .skip(at)
        .fold(Duration.zero, (sum, song) => sum + song.duration);
    return left - point.position;
  } on Object {
    return null;
  }
});

/// The last two albums or playlists that were not finished.
class LeftOff extends ConsumerWidget {
  const LeftOff({this.wide = false, super.key});

  /// Side by side instead of one under the other.
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    // What plays now isn't left off.
    final points = ref
        .watch(jumpBackInProvider)
        .where((point) => !ref.watch(playingFromProvider(point.item.id)))
        .take(2)
        .toList();
    if (points.isEmpty) return const SizedBox.shrink();
    final rows = [for (final point in points) _LeftOffRow(point)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 0, 6),
          child: Semantics(
            header: true,
            child: Text(
              s.whereYouLeftOff,
              style: DeskText.body.copyWith(
                fontWeight: FontWeight.w400,
                color: palette.muted,
              ),
            ),
          ),
        ),
        if (wide)
          Row(
            spacing: 12,
            children: [for (final row in rows) Expanded(child: row)],
          )
        else
          ...rows,
      ],
    );
  }
}

class _LeftOffRow extends ConsumerWidget {
  const _LeftOffRow(this.point);

  final ResumePoint point;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final item = point.item;
    final left = ref.watch(_timeLeftProvider(point)).valueOrNull;
    final place = s.songOfSongs(point.songIndex + 1, point.songCount);
    final line = left == null || left.inMinutes < 1
        ? place
        : s.placeAndLeft(place, ItemText.length(s, left));
    return DeskPressable(
      onPressed: () =>
          unawaited(ref.read(setPlaybackProvider.notifier).resume(point)),
      onSecondaryTap: (position) =>
          unawaited(showItemMenu(context, ref, item, position: position)),
      label: s.goOnWith(item.name, line),
      radius: 18,
      builder: (context, hovered) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: hovered ? palette.surface : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ExcludeSemantics(
          child: Row(
            spacing: 14,
            children: [
              drawnCover(ref, item, size: 60, radius: 10) ??
                  DeskCover(
                    size: 60,
                    radius: 10,
                    image: ref
                        .watch(imageServiceProvider)
                        .itemImageOrNull(item, size: 180),
                  ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.playing.copyWith(color: palette.text),
                    ),
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                  ],
                ),
              ),
              DeskProgressRing(
                play: true,
                value: point.songCount == 0
                    ? 0
                    : point.songIndex / point.songCount,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
