import 'dart:async';
import 'dart:math' as math;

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
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/shell/now_panel.dart';
import 'package:jplayer/src/presentation/desktop/shell/play_on_popover.dart';
import 'package:jplayer/src/presentation/desktop/shell/player_bar.dart';
import 'package:jplayer/src/presentation/desktop/shell/sleep_timer_popover.dart';
import 'package:jplayer/src/presentation/desktop/shell/title_bar.dart';
import 'package:jplayer/src/presentation/desktop/system/system_host.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/keep_screen_awake.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/presentation/widgets/playback_target_picker.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio/just_audio.dart';

/// Whether Stage view fills the window.
final stageViewProvider = StateProvider<bool>((ref) => false);

/// The full-window player: the cover, and beside it the song with its queue,
/// lyrics or file, on a solid dark tone of the cover. The right side is as
/// wide as the user drags it.
class DeskStageView extends ConsumerStatefulWidget {
  const DeskStageView({super.key});

  /// The board's margins, and the panel's own 20 px inside them.
  static const side = 72.0;
  static const panelInset = 20.0;
  static const double headerHeight = DeskMetrics.titleBarHeight;

  /// The cover's largest and smallest side.
  static const coverMax = 600.0;
  static const coverMin = 280.0;

  /// How wide the right side may be dragged in a window of [width].
  static double panelMaxFor(double width) =>
      (width - 3 * side + panelInset - coverMin).clamp(
        DeskMetrics.nowPanelMin,
        stagePanelMax,
      );

  @override
  ConsumerState<DeskStageView> createState() => _DeskStageViewState();
}

class _DeskStageViewState extends ConsumerState<DeskStageView> {
  /// While the right side's edge is dragged, so the width follows without
  /// easing.
  var _resizing = false;

  /// The last cover's colour, kept while the next one's is worked out, so a
  /// skip goes from one colour to the next and not through grey.
  Color? _lastColor;

  @override
  Widget build(BuildContext context) {
    final art = ref.watch(barMediaItemProvider.select((item) => item?.artUri));
    final tinted = ref.watch(settingProvider(AppSetting.albumArtTint));
    final color = art == null || !tinted
        ? null
        : ref.watch(artworkEdgeColorProvider(art));
    if (color == null || !color.isLoading) _lastColor = color?.valueOrNull;
    final ground = StageTones.ground(_lastColor);
    final palette = StageTones.palette(AppPalette.from(context), ground);
    final theme = Theme.of(context);
    final tab = ref.watch(stagePanelProvider);
    void leave() => ref.read(stageViewProvider.notifier).state = false;

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): leave},
      child: FocusScope(
        autofocus: true,
        child: Theme(
          data: theme.copyWith(
            extensions: [
              for (final extension in theme.extensions.values)
                if (extension is! AppPalette) extension,
              palette,
            ],
          ),
          child: AnimatedContainer(
            duration: DeskMotion.standard,
            curve: DeskMotion.curve,
            color: ground,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Settings › Player › Keep the screen on.
                const KeepScreenAwake(),
                _Header(onLeave: leave),
                Expanded(child: _body(tab)),
                const _Controls(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(NowTab? tab) => LayoutBuilder(
    builder: (context, constraints) {
      const side = DeskStageView.side;
      const inset = DeskStageView.panelInset;
      final maxWidth = DeskStageView.panelMaxFor(constraints.maxWidth);
      final panel = tab == null
          ? 0.0
          : ref
                .watch(stagePanelWidthProvider)
                .clamp(DeskMetrics.nowPanelMin, maxWidth);
      final room = tab == null
          ? constraints.maxWidth - 2 * side
          : constraints.maxWidth - 3 * side - panel + 2 * inset;
      // The song goes under the cover while nothing is beside it.
      final cover = [
        DeskStageView.coverMax,
        room,
        constraints.maxHeight - (tab == null ? 104 : 24),
      ].reduce(math.min).clamp(160.0, DeskStageView.coverMax);
      return Stack(
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: side,
                    right: tab == null ? side : side - inset,
                  ),
                  child: Center(
                    child: tab == null
                        ? SizedBox(
                            width: math.max(cover, 420),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 20,
                              children: [
                                _Cover(size: cover),
                                const _SongHeading(),
                              ],
                            ),
                          )
                        : _Cover(size: cover),
                  ),
                ),
              ),
              AnimatedSize(
                duration: _resizing ? Duration.zero : DeskMotion.standard,
                curve: DeskMotion.curve,
                alignment: Alignment.centerLeft,
                child: tab == null
                    ? const SizedBox(width: 0)
                    : Padding(
                        padding: const EdgeInsets.only(right: side - inset),
                        child: SizedBox(
                          width: panel,
                          child: _Side(tab: tab),
                        ),
                      ),
              ),
            ],
          ),
          if (tab != null)
            Positioned(
              right: side - inset + panel - DeskMetrics.floatGap / 2,
              top: 0,
              bottom: 0,
              width: DeskMetrics.floatGap,
              child: NowPanelResizeHandle(
                maxWidth: maxWidth,
                widthProvider: stagePanelWidthProvider,
                onResizing: (on) => setState(() => _resizing = on),
              ),
            ),
        ],
      );
    },
  );
}

/// The window's own bar, with the way out and what the music plays from.
class _Header extends ConsumerWidget {
  const _Header({required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final window = ref.watch(desktopWindowProvider);
    final source = ref.watch(playbackProvider.select((state) => state.album));
    final from = switch (source?.kind) {
      ItemKind.album => s.playingFromAlbum,
      ItemKind.playlist => s.playingFromPlaylist,
      ItemKind.artist => s.playingFromArtist,
      ItemKind.genre => s.playingFromGenre,
      _ => s.playingFrom,
    };
    // Lists made on this computer, such as a mix, have no page of their own.
    final hasPage =
        source != null && !EphemeralPlaylistId.isEphemeral(source.id);

    return SizedBox(
      height: DeskStageView.headerHeight,
      child: Stack(
        children: [
          if (window.style != TitleBarStyleKind.system)
            Positioned.fill(
              child: DeskTitleBar.bare(window: window, brand: false),
            ),
          Positioned(
            left: 24 + DeskTitleBar.leftButtons(window),
            top: 0,
            bottom: 0,
            child: Row(
              spacing: 4,
              children: [
                DeskIconButton(
                  icon: DeskIcons.chevronDown,
                  label: s.leaveStageView,
                  size: 40,
                  iconSize: 24,
                  onPressed: onLeave,
                ),
                DeskIconButton(
                  icon: DeskIcons.restore,
                  label: s.miniPlayer,
                  size: 40,
                  onPressed: () =>
                      ref.read(miniPlayerProvider.notifier).state = true,
                ),
              ],
            ),
          ),
          if (source != null)
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.4,
                ),
                child: DeskPressable(
                  label: '$from, ${source.name}',
                  radius: 12,
                  onPressed: hasPage
                      ? () {
                          onLeave();
                          openItem(context, source);
                        }
                      : null,
                  builder: (context, hovered) => ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          from,
                          style: DeskText.caption.copyWith(
                            fontSize: 12,
                            color: palette.muted,
                          ),
                        ),
                        Text(
                          source.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DeskText.menu.copyWith(
                            fontWeight: FontWeight.w600,
                            color: palette.text,
                            decoration: hovered && hasPage
                                ? TextDecoration.underline
                                : null,
                            decorationColor: palette.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The right side: the song, then its queue, lyrics or file.
class _Side extends ConsumerWidget {
  const _Side({required this.tab});

  final NowTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 40),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: DeskStageView.panelInset),
        child: _SongHeading(),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          DeskStageView.panelInset,
          26,
          DeskStageView.panelInset,
          12,
        ),
        child: NowTabs(
          tab: tab,
          height: 36,
          onChanged: ref.read(stagePanelProvider.notifier).show,
        ),
      ),
      Expanded(child: NowTabView(tab: tab)),
    ],
  );
}

/// The title and artist, with the heart and the song's menu.
class _SongHeading extends ConsumerWidget {
  const _SongHeading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final item = ref.watch(barMediaItemProvider);
    final song = ref.watch(barSongProvider);
    final favourite = song?.userData.isFavorite ?? false;
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Semantics(
                header: true,
                child: Text(
                  item?.title ?? s.nothingPlaying,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.hero.copyWith(
                    fontSize: 40,
                    letterSpacing: -1.6,
                    height: 1.1,
                    color: palette.text,
                  ),
                ),
              ),
              if (item?.artist case final artist? when artist.isNotEmpty)
                Text(
                  artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.body.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: palette.muted,
                  ),
                ),
              if (song?.octoExternal ?? false) const NotInLibraryBadge(),
            ],
          ),
        ),
        if (song != null) ...[
          DeskIconButton(
            icon: favourite ? DeskIcons.heartFilled : DeskIcons.heart,
            label: favourite ? s.removeFavourite : s.addFavourite,
            size: 48,
            iconSize: 26,
            toggled: favourite,
            color: favourite ? palette.accent : palette.text,
            onPressed: () => unawaited(
              ref.read(barControlsProvider).toggleFavourite(song),
            ),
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
              size: 48,
              iconSize: 24,
              onPressed: () => runItemAction(
                context,
                ref,
                song,
                ContextMenuEntry.addToPlaylist,
                scope: ContextMenuScope.nowPlaying,
              ),
            ),
          Builder(
            builder: (anchor) => DeskIconButton(
              icon: DeskIcons.more,
              label: s.moreOptions,
              size: 48,
              iconSize: 24,
              onPressed: () {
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
      ],
    );
  }
}

class _Cover extends ConsumerWidget {
  const _Cover({required this.size});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final art = ref.watch(barMediaItemProvider.select((item) => item?.artUri));
    return DeskCover(
      size: size,
      radius: 28,
      image: ref
          .watch(imageServiceProvider)
          .artworkImageOrNull(
            art,
            size: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          ),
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
    final panel = ref.watch(stagePanelProvider);
    final controls = ref.read(barControlsProvider);
    final heard = QualityExtras.heard(item?.extras);
    final format = [
      ?heard.codec?.toUpperCase(),
      if ((heard.bitRate ?? 0) > 0) '${(heard.bitRate! / 1000).round()} kbps',
    ].join(' ');
    final saved = song == null || song.octoExternal
        ? null
        : ref.watch(isSongDownloadedProvider(song.id)).valueOrNull;
    final total = progress.duration.inMilliseconds;
    final soft = DeskText.time.copyWith(fontSize: 13, color: palette.muted);
    VoidCallback? when(VoidCallback action) => active ? action : null;
    Duration at(double fraction) =>
        Duration(milliseconds: (total * fraction).round());

    Widget sideButton(DeskIcons icon, String label, NowTab value) {
      final on = panel == value;
      return DeskIconButton(
        icon: icon,
        label: label,
        size: 44,
        iconSize: 21,
        toggled: on,
        color: on ? palette.accent : palette.text,
        onPressed: () => ref.read(stagePanelProvider.notifier).toggle(value),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DeskStageView.side,
        14,
        DeskStageView.side,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 14,
            children: [
              Text(
                total == 0 ? '' : playerTime(progress.position),
                style: soft,
              ),
              Expanded(
                child: DeskSlider(
                  label: s.playbackPosition,
                  value: total == 0
                      ? 0
                      : progress.position.inMilliseconds / total,
                  step: total == 0 ? 0 : 5000 / total,
                  knob: 14,
                  color: palette.text,
                  trackColor: palette.dim,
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
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  format.isEmpty || saved == null
                      ? format
                      : saved
                      ? s.formatFromComputer(format)
                      : s.formatFromServer(format),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: soft,
                ),
              ),
              Row(
                spacing: 12,
                children: [
                  DeskIconButton(
                    icon: DeskIcons.shuffle,
                    label: s.shuffle,
                    size: 48,
                    iconSize: 22,
                    toggled: shuffle,
                    color: shuffle ? palette.accent : palette.text,
                    onPressed: when(
                      () => unawaited(controls.setShuffle(enabled: !shuffle)),
                    ),
                  ),
                  DeskIconButton(
                    icon: DeskIcons.previous,
                    label: s.previousTrack,
                    size: 48,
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
                    size: 48,
                    iconSize: 28,
                    onPressed: when(() => unawaited(controls.next())),
                  ),
                  DeskIconButton(
                    icon: repeat == LoopMode.one
                        ? DeskIcons.repeatOne
                        : DeskIcons.repeat,
                    label: s.repeat,
                    size: 48,
                    iconSize: 22,
                    toggled: repeat != LoopMode.off,
                    color: repeat == LoopMode.off
                        ? palette.text
                        : palette.accent,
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
                      panel == NowTab.lyrics ? s.hideLyrics : s.lyrics,
                      NowTab.lyrics,
                    ),
                    sideButton(
                      DeskIcons.queue,
                      panel == NowTab.queue ? s.hideQueue : s.queue,
                      NowTab.queue,
                    ),
                    Builder(
                      builder: (anchor) {
                        final away = ref.watch(activeDeviceProvider) != null;
                        return DeskIconButton(
                          icon: DeskIcons.playOn,
                          label: s.playOn,
                          size: 44,
                          iconSize: 21,
                          toggled: away,
                          color: away ? palette.accent : palette.text,
                          onPressed: () => unawaited(showPlayOnPopover(anchor)),
                        );
                      },
                    ),
                    Builder(
                      builder: (anchor) => DeskIconButton(
                        icon: DeskIcons.moon,
                        label: s.sleepTimer,
                        size: 44,
                        iconSize: 21,
                        toggled: ref.watch(sleepTimerProvider) != null,
                        color: ref.watch(sleepTimerProvider) != null
                            ? palette.accent
                            : palette.text,
                        onPressed: () =>
                            unawaited(showSleepTimerPopover(anchor)),
                      ),
                    ),
                    DeskVolume(
                      folded: MediaQuery.sizeOf(context).width < 1280,
                      size: 44,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
