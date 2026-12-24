import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/drift_ring.dart';
import 'package:jplayer/src/presentation/pages/home/drift_sheets.dart';
import 'package:jplayer/src/presentation/pages/home/drift_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Drift on top of Home (boards `Drift` and `DriftOn`): the ring that starts
/// and pauses it, the song with its reason, and where to start from.
class DriftSection extends ConsumerWidget {
  const DriftSection({this.edge = 20, super.key});

  final double edge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(driftOnProvider);
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Padding(
            padding: const EdgeInsets.only(top: 20),
            child: _Ring(
              size: min(DriftRing.boardSize, constraints.maxWidth - 2 * edge),
              on: on,
            ),
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: max(0, edge - 8)),
            child: on ? const _Playing() : const _Waiting(),
          ),
        ),
        _StartFrom(edge: edge),
      ],
    );
  }
}

/// Starts Drift through [action] and says so when it can't.
Future<void> _run(
  WidgetRef ref,
  Future<DriftResult> Function(DriftNotifier drift) action,
) async {
  final messenger = ScaffoldMessenger.maybeOf(ref.context);
  final s = S.of(ref.context);
  final result = await action(ref.read(driftProvider.notifier));
  final text = switch (result) {
    DriftResult.started => null,
    DriftResult.nothing => s.driftNothing,
    DriftResult.unavailable => s.driftUnavailable,
  };
  if (text != null) messenger?.showSnackBar(SnackBar(content: Text(text)));
}

class _Ring extends ConsumerWidget {
  const _Ring({required this.size, required this.on});

  final double size;
  final bool on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final (start, busy) = ref.watch(
      driftProvider.select((state) => (state.start, state.busy)),
    );
    final playing = on && ref.watch(barPlayingProvider);
    final song = ref.watch(barSongProvider);
    final name = driftName(s, start);
    final k = size / DriftRing.boardSize;
    final long =
        start == DriftStart.forgotten || start == DriftStart.neverPlayed;
    return DriftRing(
      size: size,
      colours: driftColours(start),
      running: playing,
      cover: song == null
          ? null
          : Semantics(
              button: true,
              label: s.openPlayer,
              child: GestureDetector(
                onTap: () => requestPlayer(ref),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: ClipOval(
                    key: ValueKey(song.id),
                    child: CoverArt(
                      size: 74 * k,
                      radius: 0,
                      image: ref.watch(imageServiceProvider).itemImage(song),
                    ),
                  ),
                ),
              ),
            ),
      child: Semantics(
        button: true,
        label: playing ? s.pause : s.driftPlay(name),
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: busy
                ? null
                : () => unawaited(_run(ref, (drift) => drift.press())),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12 * k,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14 * k),
                  // The ring does not grow with the letters.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: (long ? 30 : 40) * k,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        letterSpacing: (long ? -1.2 : -1.6) * k,
                        color: p.text,
                      ),
                    ),
                  ),
                ),
                SizedBox.square(
                  dimension: 66 * k,
                  child: Center(
                    child: busy
                        ? WaitingRing(size: 44 * k, color: p.text)
                        : RondoIcon(
                            playing ? RondoIcons.pause : RondoIcons.play,
                            size: (playing ? 62 : 66) * k,
                            color: p.text,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the ring would do, while Drift isn't what plays.
class _Waiting extends ConsumerWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final song = ref.watch(barSongProvider);
    // The mixes of forgotten or new songs don't go on from what plays.
    final goesOn =
        song != null &&
        !song.isRadioStream &&
        ref.watch(barPlayingProvider) &&
        !ref.watch(playingElsewhereProvider) &&
        !const {
          DriftStart.song,
          DriftStart.artist,
          DriftStart.forgotten,
          DriftStart.neverPlayed,
        }.contains(ref.watch(driftProvider.select((state) => state.start)));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        goesOn ? s.driftGoesOnFrom(song.name) : s.driftIntro,
        textAlign: TextAlign.center,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: RondoText.caption.copyWith(
          fontSize: 14,
          height: 1.45,
          color: AppPalette.from(context).muted,
        ),
      ),
    );
  }
}

/// The song Drift plays: loved or not, its reason, and the next.
class _Playing extends ConsumerWidget {
  const _Playing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final song = ref.watch(barSongProvider);
    if (song == null) return const SizedBox.shrink();
    final reason = ref.watch(
      driftProvider.select((state) => state.why[song.id]?.firstOrNull),
    );
    final liked = song.userData.isFavorite;
    return Row(
      children: [
        RondoIconButton(
          icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
          label: liked ? s.removeFavourite : s.addFavourite,
          size: 25,
          color: liked ? p.favourite : p.text,
          onPressed: () => unawaited(_like(ref, song)),
        ),
        Expanded(
          child: Semantics(
            button: true,
            liveRegion: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => unawaited(showDriftWhy(context, song)),
              child: Column(
                children: [
                  Text(
                    song.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: RondoText.itemTitle.copyWith(
                      height: 1.3,
                      letterSpacing: -0.27,
                      color: p.text,
                    ),
                  ),
                  if (song.artistLabel.isNotEmpty)
                    Text(
                      song.artistLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: RondoText.caption.copyWith(
                        fontSize: 14,
                        height: 1.45,
                        color: p.muted,
                      ),
                    ),
                  if (reason != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              driftReasonText(
                                s,
                                reason,
                                now: ref.watch(clockProvider)(),
                              ).title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: RondoText.caption.copyWith(
                                height: 1.4,
                                color: p.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          RondoIcon(
                            RondoIcons.chevronRight,
                            size: 13,
                            stroke: 2.2,
                            color: p.text,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        RondoIconButton(
          icon: RondoIcons.next,
          label: s.nextTrack,
          onPressed: () => unawaited(ref.read(barControlsProvider).next()),
        ),
      ],
    );
  }

  Future<void> _like(WidgetRef ref, LibraryItem song) async {
    final messenger = ScaffoldMessenger.maybeOf(ref.context);
    if (await ref.read(barControlsProvider).toggleFavourite(song)) return;
    messenger?.showSnackBar(
      const SnackBar(content: Text('This action needs a connection')),
    );
  }
}

/// The row of places to start from, and the way to Tune.
class _StartFrom extends ConsumerWidget {
  const _StartFrom({required this.edge});

  final double edge;

  static const List<DriftStart> _order = [
    DriftStart.everything,
    DriftStart.song,
    DriftStart.calm,
    DriftStart.loud,
    DriftStart.forgotten,
    DriftStart.neverPlayed,
    DriftStart.artist,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final state = ref.watch(driftProvider);
    final hasSound = ref.watch(
      soundProvider.select((sound) => sound != null && !sound.isEmpty),
    );
    final faces = ref.watch(driftFacesProvider).valueOrNull;
    final tuned = !state.tune.isUsual;
    final large = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

    bool offered(DriftStart start) {
      if (start == DriftStart.song || start == DriftStart.artist) return true;
      if (start.needsSound && !hasSound) return false;
      return faces == null || faces.isEmpty || faces.containsKey(start);
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: EdgeInsets.fromLTRB(edge, 0, max(0, edge - 8), 0),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    s.driftStartFrom,
                    style: RondoText.sectionTitle.copyWith(color: p.text),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => unawaited(showDriftTune(context, ref)),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: tuned ? p.accent : p.text,
                  textStyle: RondoText.button.copyWith(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.labelLarge?.fontFamily,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 7,
                  children: [
                    const RondoIcon(RondoIcons.sliders, size: 19),
                    Text(s.driftTune),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: max(0, edge - 5)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                for (final start in _order)
                  if (offered(start))
                    _Start(
                      start: start,
                      width: 82 * large,
                      selected: state.start == start,
                      face: faces?[start],
                      onTap: state.busy
                          ? null
                          : () => unawaited(_choose(context, ref, start)),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    DriftStart start,
  ) async {
    LibraryItem? from;
    if (start == DriftStart.song || start == DriftStart.artist) {
      from = await showDriftFrom(
        context,
        artists: start == DriftStart.artist,
      );
      if (from == null || !ref.context.mounted) return;
    }
    await _run(ref, (drift) => drift.start(start, from: from));
  }
}

class _Start extends ConsumerWidget {
  const _Start({
    required this.start,
    required this.width,
    required this.selected,
    required this.face,
    required this.onTap,
  });

  final DriftStart start;
  final double width;
  final bool selected;
  final LibraryItem? face;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final icon = switch (start) {
      DriftStart.song => RondoIcons.disc,
      DriftStart.artist => RondoIcons.user,
      _ => null,
    };
    final song = face;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: width,
          child: Column(
            children: [
              if (icon != null)
                Container(
                  width: DriftMixRing.size,
                  height: DriftMixRing.size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: p.ringTrack, width: 2),
                  ),
                  child: RondoIcon(icon, size: 26, color: p.text),
                )
              else
                DriftMixRing(
                  colours: driftColours(start),
                  child: CoverArt(
                    size: 54,
                    radius: 0,
                    image: song == null
                        ? null
                        : ref.watch(imageServiceProvider).itemImage(song),
                  ),
                ),
              const SizedBox(height: 9),
              Text(
                driftStartName(S.of(context), start),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: RondoText.chip.copyWith(
                  fontSize: 13,
                  color: selected ? p.text : p.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
