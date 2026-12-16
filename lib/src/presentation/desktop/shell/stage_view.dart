import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/audio/quality_extras.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/lyrics_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/queue_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/player_bar.dart';
import 'package:jplayer/src/presentation/desktop/shell/sleep_timer_popover.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/keep_screen_awake.dart';
import 'package:jplayer/src/presentation/widgets/lyrics_overlay.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio/just_audio.dart';

/// What Stage view shows beside the cover.
enum StageSide { lyrics, queue, none }

/// Whether Stage view fills the window.
final stageViewProvider = StateProvider<bool>((ref) => false);

/// Lyrics, the queue or nothing beside the cover; lyrics by default.
final stageSideProvider = StateProvider<StageSide>((ref) => StageSide.lyrics);

/// Stage view: the playing song across the whole window, with its lyrics.
class DeskStageView extends ConsumerWidget {
  const DeskStageView({super.key});

  static const look = LyricsLook(
    size: 32,
    activeSize: 38,
    gap: 22,
    unsyncedGap: 22,
    height: 1.2,
    letterSpacing: -0.32,
    fade: deskLyricsFade,
    scrollAlignment: 0.2,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final item = ref.watch(barMediaItemProvider);
    final tint = artworkTint(context, ref, item?.artUri) ?? palette.background;
    void leave() => ref.read(stageViewProvider.notifier).state = false;

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): leave},
      child: FocusScope(
        autofocus: true,
        child: ColoredBox(
          color: tint,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              const side = 96.0;
              // The cover keeps the board's 500 px at 1440 × 900, and
              // shrinks to leave the song and controls their room.
              final cover = [
                500.0,
                height - 356,
                (width - 2 * side) * 0.4,
              ].reduce((a, b) => a < b ? a : b).clamp(160.0, 500.0);
              final sideMode = ref.watch(stageSideProvider);
              return Stack(
                children: [
                  // Settings › Player › Keep the screen on.
                  const KeepScreenAwake(),
                  Positioned(
                    left: 28,
                    right: 28,
                    top: 14,
                    child: _TopRow(onLeave: leave),
                  ),
                  Positioned(
                    left: side,
                    top: 92,
                    right: sideMode == StageSide.none ? side : null,
                    child: Align(
                      alignment: sideMode == StageSide.none
                          ? Alignment.topCenter
                          : Alignment.topLeft,
                      child: _Cover(size: cover),
                    ),
                  ),
                  if (sideMode != StageSide.none)
                    Positioned(
                      left: side + cover + 84,
                      right: side,
                      top: 104,
                      bottom: 216,
                      child: sideMode == StageSide.lyrics
                          ? const _Lyrics()
                          : const _Queue(),
                    ),
                  const Positioned(
                    left: side,
                    right: side,
                    bottom: 30,
                    child: _Controls(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopRow extends ConsumerWidget {
  const _TopRow({required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final source = ref.watch(playbackProvider.select((state) => state.album));
    final song = ref.watch(barSongProvider);
    final from = switch (source?.kind) {
      ItemKind.album => s.playingFromAlbum,
      ItemKind.playlist => s.playingFromPlaylist,
      ItemKind.artist => s.playingFromArtist,
      ItemKind.genre => s.playingFromGenre,
      _ => s.playingFrom,
    };

    return Row(
      spacing: 10,
      children: [
        DeskIconButton(
          icon: DeskIcons.minimize,
          label: s.leaveStageView,
          size: 40,
          iconSize: 20,
          background: palette.heroButton,
          onPressed: onLeave,
        ),
        Expanded(
          child: source == null
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    Text(
                      from.toUpperCase(),
                      style: DeskText.overline.copyWith(
                        letterSpacing: 0.88,
                        color: palette.heroSoft,
                      ),
                    ),
                    Text(
                      source.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.bodyStrong.copyWith(color: palette.text),
                    ),
                  ],
                ),
        ),
        // The mini player comes with Milestone 9.
        DeskIconButton(
          icon: DeskIcons.restore,
          label: s.miniPlayer,
          size: 40,
          iconSize: 20,
          background: palette.heroButton,
          onPressed: null,
        ),
        Builder(
          builder: (anchor) => DeskIconButton(
            icon: DeskIcons.more,
            label: s.moreOptions,
            size: 40,
            iconSize: 20,
            background: palette.heroButton,
            onPressed: song == null
                ? null
                : () {
                    final box = anchor.findRenderObject()! as RenderBox;
                    unawaited(
                      showItemMenu(
                        anchor,
                        ref,
                        song,
                        position: box.localToGlobal(
                          Offset(box.size.width - 248, box.size.height + 4),
                        ),
                        scope: ContextMenuScope.nowPlaying,
                      ),
                    );
                  },
          ),
        ),
      ],
    );
  }
}

class _Cover extends ConsumerWidget {
  const _Cover({required this.size});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(barMediaItemProvider);
    final art = item?.artUri;
    final glow = art == null
        ? null
        : ref.watch(artworkEdgeColorProvider(art)).valueOrNull;
    final images = ref.watch(imageServiceProvider);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: glow == null
            ? DeskShadow.cover
            : [
                BoxShadow(
                  color: glow.withValues(alpha: 0.18),
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: glow.withValues(alpha: 0.22),
                  blurRadius: 140,
                  offset: const Offset(0, 40),
                ),
              ],
      ),
      child: DeskCover(
        size: size,
        radius: 24,
        image: images.artworkImageOrNull(
          art,
          size: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        ),
      ),
    );
  }
}

class _Lyrics extends ConsumerWidget {
  const _Lyrics();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LyricsToolbar(controls: false, sourceLabel: S.of(context).lyrics),
        Expanded(
          child: ShaderMask(
            // The lines fade out at the bottom edge instead of being cut.
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                palette.text.withValues(alpha: 0),
                palette.text,
                palette.text,
                palette.text.withValues(alpha: 0),
              ],
              stops: const [0, 0.06, 0.85, 1],
            ).createShader(rect),
            blendMode: BlendMode.dstIn,
            child: LyricsView(
              padding: const EdgeInsets.only(top: 22, bottom: 120),
              color: palette.text,
              look: DeskStageView.look.dimTo(palette.text),
            ),
          ),
        ),
      ],
    );
  }
}

extension on LyricsLook {
  /// The same look with the other lines in [color], as Stage view's white
  /// lines over the tint.
  LyricsLook dimTo(Color color) => LyricsLook(
    size: size,
    activeSize: activeSize,
    gap: gap,
    unsyncedGap: unsyncedGap,
    height: height,
    letterSpacing: letterSpacing,
    dimColor: color,
    fade: fade,
    scrollAlignment: scrollAlignment,
  );
}

class _Queue extends StatelessWidget {
  const _Queue();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      constraints: const BoxConstraints(maxWidth: 480),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.panel),
        border: Border.all(color: palette.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: const DeskQueueTab(),
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final item = ref.watch(barMediaItemProvider);
    final song = ref.watch(barSongProvider);
    final active = ref.watch(barHasQueueProvider);
    final playing = ref.watch(barPlayingProvider);
    final shuffle = ref.watch(barShuffleProvider);
    final repeat = ref.watch(barRepeatProvider);
    final progress = ref.watch(barProgressProvider);
    final volume = ref.watch(volumeProvider);
    final side = ref.watch(stageSideProvider);
    final controls = ref.read(barControlsProvider);
    final heard = QualityExtras.heard(item?.extras);
    final codec = heard.codec;
    final quality = [
      if ((heard.bitRate ?? 0) > 0) '${(heard.bitRate! / 1000).round()} kbps',
      if ((heard.sampleRate ?? 0) > 0)
        '${(heard.sampleRate! / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} kHz',
    ].join(' / ');
    final favourite = song?.userData.isFavorite ?? false;
    final total = progress.duration.inMilliseconds;
    final soft = DeskText.caption.copyWith(
      fontWeight: FontWeight.w700,
      color: palette.heroSoft,
    );
    VoidCallback? when(VoidCallback action) => active ? action : null;
    Duration at(double fraction) =>
        Duration(milliseconds: (total * fraction).round());

    Widget sideButton(DeskIcons icon, String label, StageSide value) {
      final on = side == value;
      return DeskIconButton(
        icon: icon,
        label: label,
        radius: DeskRadius.button,
        toggled: on,
        color: on ? palette.accent : palette.text,
        background: on ? palette.heroButton : null,
        onPressed: () => ref.read(stageSideProvider.notifier).state = on
            ? StageSide.none
            : value,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item?.title ?? s.nothingPlaying,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.pageTitle.copyWith(
                      fontSize: 30,
                      height: 1.35,
                      letterSpacing: 0,
                      color: palette.text,
                    ),
                  ),
                  if (item?.artist case final artist? when artist.isNotEmpty)
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.body.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: palette.heroSoft,
                      ),
                    ),
                  if (song?.octoExternal ?? false)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: NotInLibraryBadge(fontSize: 11, onCover: true),
                    ),
                ],
              ),
            ),
            if (codec != null && codec.isNotEmpty) ...[
              DeskBadge(codec.toUpperCase()),
              const SizedBox(width: 8),
            ],
            if (quality.isNotEmpty)
              Text(quality, style: soft.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 12,
          children: [
            Text(total == 0 ? '' : playerTime(progress.position), style: soft),
            Expanded(
              child: DeskSlider(
                label: s.playbackPosition,
                value: total == 0
                    ? 0
                    : progress.position.inMilliseconds / total,
                step: total == 0 ? 0 : 5000 / total,
                track: 6,
                knob: 14,
                color: palette.text,
                trackColor: palette.text.withValues(alpha: 0.16),
                semanticValue: (v) => playerTime(at(v)),
                onChanged: total == 0 ? null : (_) {},
                onChangeEnd: (v) => unawaited(controls.seek(at(v))),
              ),
            ),
            Text(
              total == 0 ? '' : '-${playerTime(progress.remaining)}',
              style: soft,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Row(
                spacing: 4,
                children: [
                  if (song != null) ...[
                    DeskIconButton(
                      icon: favourite ? DeskIcons.heartFilled : DeskIcons.heart,
                      label: favourite ? s.removeFavourite : s.addFavourite,
                      iconSize: 20,
                      toggled: favourite,
                      color: favourite ? palette.favourite : palette.text,
                      onPressed: () =>
                          unawaited(controls.toggleFavourite(song)),
                    ),
                    if (hasItemAction(
                      context,
                      ref,
                      song,
                      ContextMenuEntry.addToPlaylist,
                      scope: ContextMenuScope.nowPlaying,
                    ))
                      DeskIconButton(
                        icon: DeskIcons.save,
                        label: s.addToPlaylist,
                        iconSize: 20,
                        onPressed: () => runItemAction(
                          context,
                          ref,
                          song,
                          ContextMenuEntry.addToPlaylist,
                          scope: ContextMenuScope.nowPlaying,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            Row(
              spacing: 22,
              children: [
                DeskIconButton(
                  icon: DeskIcons.shuffle,
                  label: s.shuffle,
                  iconSize: 20,
                  toggled: shuffle,
                  color: shuffle ? palette.accent : palette.text,
                  onPressed: when(
                    () => unawaited(controls.setShuffle(enabled: !shuffle)),
                  ),
                ),
                DeskIconButton(
                  icon: DeskIcons.previous,
                  label: s.previousTrack,
                  size: 44,
                  iconSize: 28,
                  onPressed: when(() => unawaited(controls.previous())),
                ),
                DeskIconButton(
                  icon: playing ? DeskIcons.pause : DeskIcons.play,
                  label: playing ? s.pause : s.play,
                  size: 68,
                  iconSize: 30,
                  color: palette.background,
                  background: palette.text,
                  onPressed: when(() => unawaited(controls.togglePlay())),
                ),
                DeskIconButton(
                  icon: DeskIcons.next,
                  label: s.nextTrack,
                  size: 44,
                  iconSize: 28,
                  onPressed: when(() => unawaited(controls.next())),
                ),
                DeskIconButton(
                  icon: repeat == LoopMode.one
                      ? DeskIcons.repeatOne
                      : DeskIcons.repeat,
                  label: s.repeat,
                  iconSize: 20,
                  toggled: repeat != LoopMode.off,
                  color: repeat == LoopMode.off ? palette.text : palette.accent,
                  onPressed: when(
                    () => unawaited(
                      controls.setRepeat(switch (repeat) {
                        LoopMode.off => LoopMode.all,
                        LoopMode.all => LoopMode.one,
                        LoopMode.one => LoopMode.off,
                      }),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 4,
                children: [
                  sideButton(
                    DeskIcons.lyrics,
                    side == StageSide.lyrics ? s.hideLyrics : s.lyrics,
                    StageSide.lyrics,
                  ),
                  sideButton(
                    DeskIcons.queue,
                    side == StageSide.queue ? s.hideQueue : s.queue,
                    StageSide.queue,
                  ),
                  DeskIconButton(
                    icon: DeskIcons.playOn,
                    label: s.playOn,
                    radius: DeskRadius.button,
                    onPressed: null,
                  ),
                  Builder(
                    builder: (anchor) => DeskIconButton(
                      icon: DeskIcons.moon,
                      label: s.sleepTimer,
                      radius: DeskRadius.button,
                      toggled: ref.watch(sleepTimerProvider) != null,
                      color: ref.watch(sleepTimerProvider) != null
                          ? palette.accent
                          : palette.text,
                      onPressed: () => unawaited(showSleepTimerPopover(anchor)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DeskIconButton(
                    icon: volume.isSilent
                        ? DeskIcons.volumeOff
                        : DeskIcons.volume,
                    label: volume.muted ? s.unmute : s.mute,
                    size: 28,
                    iconSize: 18,
                    onPressed: ref.read(volumeProvider.notifier).toggleMute,
                  ),
                  SizedBox(
                    width: 90,
                    child: DeskSlider(
                      label: s.volume,
                      value: volume.effectiveLevel,
                      color: palette.text,
                      knob: 12,
                      onChanged: (v) => ref
                          .read(volumeProvider.notifier)
                          .setLevel(v, persist: false),
                      onChangeEnd: ref.read(volumeProvider.notifier).setLevel,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
