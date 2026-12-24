import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/audio/quality_extras.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/motion.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/shell/now_panel.dart';
import 'package:jplayer/src/presentation/desktop/shell/play_on_popover.dart';
import 'package:jplayer/src/presentation/desktop/shell/sleep_timer_popover.dart';
import 'package:jplayer/src/presentation/desktop/shell/stage_view.dart';
import 'package:jplayer/src/presentation/desktop/system/system_host.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/presentation/widgets/playback_target_picker.dart'
    show activeDeviceProvider;
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio/just_audio.dart';

/// "3:07", or "1:03:07" past an hour.
String playerTime(Duration value) {
  final seconds = value.inSeconds % 60;
  final minutes = value.inMinutes % 60;
  final hours = value.inHours;
  final tail = seconds.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:$tail'
      : '$minutes:$tail';
}

/// The floating player bar.
class DeskPlayerBar extends ConsumerWidget {
  const DeskPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final playing = ref.watch(barMediaItemProvider) != null;
    // A click on the bar outside its buttons and sliders opens Stage view;
    // those take their own clicks first.
    return DeskPopoverShelf(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: playing
            ? () => ref.read(stageViewProvider.notifier).state = true
            : null,
        child: Container(
          height: DeskMetrics.playerBarHeight,
          padding: const EdgeInsets.only(left: 12, right: 16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.panel),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Narrow windows give the seek bar the room of the codec badge and
              // the volume slider, which then shows with the pointer.
              final narrow = constraints.maxWidth < 1160;
              return Row(
                children: [
                  const SizedBox(width: 288, child: _Song()),
                  const SizedBox(width: 12),
                  const _Transport(),
                  const SizedBox(width: 22),
                  const Expanded(child: _Seek()),
                  const SizedBox(width: 22),
                  _Extras(narrow: narrow),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Song extends ConsumerWidget {
  const _Song();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final item = ref.watch(barMediaItemProvider);
    final song = ref.watch(barSongProvider);
    final images = item == null ? null : ref.watch(imageServiceProvider);
    final favourite = song?.userData.isFavorite ?? false;
    // Where the music plays when it isn't this computer.
    final device = ref.watch(activeDeviceProvider);

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: MouseRegion(
            cursor: item == null ? MouseCursor.defer : SystemMouseCursors.click,
            child: Row(
              spacing: 14,
              children: [
                // The cover cross-fades when the song changes; the titles fade
                // through (old out, then new in).
                AnimatedSwitcher(
                  duration: DeskMotion.standard,
                  switchInCurve: DeskMotion.curve,
                  switchOutCurve: DeskMotion.curve,
                  child: DeskCover(
                    key: ValueKey(item?.artUri),
                    size: 60,
                    radius: DeskRadius.button,
                    image: images?.artworkImageOrNull(
                      item?.artUri,
                      size: (60 * MediaQuery.devicePixelRatioOf(context))
                          .round(),
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: DeskMotion.standard,
                    // Linear here: deskFadeThrough splits the time in halves,
                    // and an eased out-curve would keep the old title visible
                    // well into the new one's half.
                    // The old title is gone before the new one shows.
                    transitionBuilder: deskFadeThrough,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.centerLeft,
                      children: [...previous, ?current],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(item?.id),
                      child: item == null
                          ? Text(
                              s.nothingPlaying,
                              style: DeskText.menu.copyWith(
                                color: palette.muted,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DeskText.playing.copyWith(
                                    color: palette.text,
                                  ),
                                ),
                                if (device != null)
                                  Row(
                                    spacing: 4,
                                    children: [
                                      DeskIcon(
                                        DeskIcons.playOn,
                                        size: 12,
                                        color: palette.accent,
                                      ),
                                      Flexible(
                                        child: Text(
                                          s.playingOn(device.name),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DeskText.caption.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: palette.accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  Row(
                                    spacing: 6,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.artist ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: DeskText.caption.copyWith(
                                            color: palette.muted,
                                          ),
                                        ),
                                      ),
                                      if (song?.octoExternal ?? false)
                                        const NotInLibraryBadge(fontSize: 9),
                                    ],
                                  ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (song != null)
          DeskIconButton(
            icon: favourite ? DeskIcons.heartFilled : DeskIcons.heart,
            label: favourite ? s.removeFavourite : s.addFavourite,
            size: 40,
            iconSize: 21,
            color: favourite ? palette.favourite : palette.text,
            toggled: favourite,
            onPressed: () =>
                ref.read(barControlsProvider).toggleFavourite(song),
          ),
      ],
    );
  }
}

class _Transport extends ConsumerWidget {
  const _Transport();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final active = ref.watch(barHasQueueProvider);
    final playing = ref.watch(barPlayingProvider);
    final shuffle = ref.watch(barShuffleProvider);
    final repeat = ref.watch(barRepeatProvider);
    final controls = ref.read(barControlsProvider);
    VoidCallback? when(VoidCallback action) => active ? action : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        DeskIconButton(
          icon: DeskIcons.shuffle,
          label: s.shuffle,
          size: 40,
          toggled: shuffle,
          color: shuffle ? palette.accent : palette.text,
          onPressed: when(() => controls.setShuffle(enabled: !shuffle)),
        ),
        DeskIconButton(
          icon: DeskIcons.previous,
          label: s.previousTrack,
          size: 44,
          iconSize: 26,
          onPressed: when(controls.previous),
        ),
        DeskIconButton(
          icon: playing ? DeskIcons.pause : DeskIcons.play,
          label: playing ? s.pause : s.play,
          size: 52,
          iconSize: 34,
          onPressed: when(controls.togglePlay),
        ),
        DeskIconButton(
          icon: DeskIcons.next,
          label: s.nextTrack,
          size: 44,
          iconSize: 26,
          onPressed: when(controls.next),
        ),
        DeskIconButton(
          icon: repeat == LoopMode.one ? DeskIcons.repeatOne : DeskIcons.repeat,
          label: s.repeat,
          size: 40,
          toggled: repeat != LoopMode.off,
          color: repeat == LoopMode.off ? palette.text : palette.accent,
          onPressed: when(
            () => controls.setRepeat(switch (repeat) {
              LoopMode.off => LoopMode.all,
              LoopMode.all => LoopMode.one,
              LoopMode.one => LoopMode.off,
            }),
          ),
        ),
      ],
    );
  }
}

class _Seek extends ConsumerWidget {
  const _Seek();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final progress = ref.watch(barProgressProvider);
    final total = progress.duration.inMilliseconds;
    final style = DeskText.time.copyWith(color: palette.muted);
    Duration at(double fraction) =>
        Duration(milliseconds: (total * fraction).round());

    return Row(
      spacing: 12,
      children: [
        if (total > 0) Text(playerTime(progress.position), style: style),
        Expanded(
          child: DeskSlider(
            label: s.playbackPosition,
            value: total == 0 ? 0 : progress.position.inMilliseconds / total,
            step: total == 0 ? 0 : 5000 / total,
            semanticValue: (v) => playerTime(at(v)),
            onChanged: total == 0 ? null : (_) {},
            onChangeEnd: (v) => ref.read(barControlsProvider).seek(at(v)),
          ),
        ),
        if (total > 0) Text('-${playerTime(progress.remaining)}', style: style),
      ],
    );
  }
}

class _Extras extends ConsumerWidget {
  const _Extras({required this.narrow});

  final bool narrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final item = ref.watch(barMediaItemProvider);
    final codec = item == null ? null : QualityExtras.heard(item.extras).codec;
    final panel = ref.watch(nowPanelProvider);

    Widget tab(DeskIcons icon, String label, NowTab value) => DeskIconButton(
      icon: icon,
      label: label,
      size: 40,
      iconSize: 21,
      toggled: panel == value,
      color: panel == value ? palette.accent : palette.text,
      onPressed: () => ref.read(nowPanelProvider.notifier).toggle(value),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!narrow && codec != null && codec.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: DeskBadge(codec.toUpperCase()),
          ),
        tab(DeskIcons.lyrics, s.lyrics, NowTab.lyrics),
        tab(DeskIcons.queue, s.queue, NowTab.queue),
        const _PlayOnButton(),
        const _SleepButton(),
        DeskVolume(folded: narrow),
        DeskIconButton(
          icon: DeskIcons.expand,
          label: s.stageView,
          size: 40,
          iconSize: 21,
          onPressed: () => ref.read(stageViewProvider.notifier).state = true,
        ),
      ],
    );
  }
}

/// Mute and the volume slider. [folded], the slider shows only while the
/// pointer, the keyboard focus or a drag is on them.
class DeskVolume extends ConsumerStatefulWidget {
  const DeskVolume({required this.folded, this.size = 40, super.key});

  /// The mute button's.
  final double size;

  final bool folded;

  @override
  ConsumerState<DeskVolume> createState() => _DeskVolumeState();
}

class _DeskVolumeState extends ConsumerState<DeskVolume> {
  var _hovered = false;
  var _focused = false;
  var _dragging = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final volume = ref.watch(volumeProvider);
    final notifier = ref.read(volumeProvider.notifier);
    final open = !widget.folded || _hovered || _focused || _dragging;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (value) => setState(() => _focused = value),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DeskIconButton(
              icon: volume.isSilent ? DeskIcons.volumeOff : DeskIcons.volume,
              label: volume.muted ? s.unmute : s.mute,
              size: 40,
              iconSize: 21,
              onPressed: notifier.toggleMute,
            ),
            AnimatedContainer(
              duration: DeskMotion.quick,
              curve: DeskMotion.curve,
              width: open ? 96 : 0,
              padding: EdgeInsets.only(
                left: open ? 2 : 0,
                right: open ? 10 : 0,
              ),
              child: open
                  ? DeskSlider(
                      label: s.volume,
                      value: volume.effectiveLevel,
                      onChanged: (v) {
                        if (!_dragging) setState(() => _dragging = true);
                        unawaited(notifier.setLevel(v, persist: false));
                      },
                      onChangeEnd: (v) {
                        setState(() => _dragging = false);
                        unawaited(notifier.setLevel(v));
                      },
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the music plays, lit while that is another device.
class _PlayOnButton extends ConsumerWidget {
  const _PlayOnButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final away = ref.watch(activeDeviceProvider) != null;
    return Consumer(
      builder: (anchor, ref, _) {
        ref.listen(systemRequestProvider, (_, request) {
          if (request != SystemRequest.playOn) return;
          ref.read(systemRequestProvider.notifier).state = null;
          unawaited(showPlayOnPopover(anchor));
        });
        return DeskIconButton(
          icon: DeskIcons.playOn,
          label: s.playOn,
          size: 40,
          iconSize: 21,
          toggled: away,
          color: away ? palette.accent : palette.text,
          onPressed: () => unawaited(showPlayOnPopover(anchor)),
        );
      },
    );
  }
}

/// The moon: opens the sleep timer, lit while one runs.
class _SleepButton extends ConsumerWidget {
  const _SleepButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final timer = ref.watch(sleepTimerProvider);
    final on = timer != null;
    return Consumer(
      builder: (anchor, ref, _) {
        ref.listen(systemRequestProvider, (_, request) {
          if (request != SystemRequest.sleepTimer) return;
          ref.read(systemRequestProvider.notifier).state = null;
          unawaited(showSleepTimerPopover(anchor));
        });
        return DeskIconButton(
          icon: DeskIcons.moon,
          label: on ? s.sleepTimerOn(sleepTimerState(s, timer)) : s.sleepTimer,
          size: 40,
          iconSize: 21,
          toggled: on,
          color: on ? palette.accent : palette.text,
          onPressed: () => unawaited(showSleepTimerPopover(anchor)),
        );
      },
    );
  }
}
