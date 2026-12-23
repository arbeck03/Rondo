import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/tablet/tablet_player_bar.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/file_facts.dart';
import 'package:jplayer/src/presentation/widgets/about_file_sheet.dart';
import 'package:jplayer/src/presentation/widgets/marquee_text.dart';
import 'package:jplayer/src/presentation/widgets/remove_saved_song.dart';
import 'package:jplayer/src/presentation/widgets/volume_control.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:responsive_builder/responsive_builder.dart';

/// The side margin of everything on the player but the cover and the bar.
const _side = 28.0;

class BottomPlayer extends ConsumerStatefulWidget {
  const BottomPlayer({super.key});

  @override
  ConsumerState<BottomPlayer> createState() => _BottomPlayerState();
}

class _BottomPlayerState extends ConsumerState<BottomPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  final _imageProvider = ValueNotifier<ImageProvider?>(null);
  final _isPlaying = ValueNotifier<bool>(false);
  final _queueShown = ValueNotifier<bool>(false);

  /// What the tablet player shows beside the controls.
  final _tabletPanel = ValueNotifier<TabletPlayerPanel>(
    TabletPlayerPanel.queue,
  );
  late MaterialLocalizations _localizations;
  late Size _screenSize;
  late bool _isMobile;
  late bool _isLandscape;
  ModalSheetRoute<void>? _sheetRoute;

  Future<void> _onExpand() {
    if (_isMobile && _isLandscape) {
      ref.read(landscapePlayerCollapsedProvider.notifier).state = false;
      return Future<void>.value();
    }
    final route = _sheetRoute = ModalSheetRoute<void>(
      builder: (context) => TabletLayout.of(context)
          ? _tabletSheet(context)
          : _phoneSheet(context),
      containerBuilder: (context, animation, child) => LayoutBuilder(
        builder: (context, constraints) => BottomSheet(
          animationController: _animationController,
          onClosing: () {},
          enableDrag: false,
          showDragHandle: false,
          backgroundColor: AppPalette.from(context).background,
          shape: const RoundedRectangleBorder(),
          constraints: BoxConstraints(
            maxHeight: constraints.maxHeight,
            minWidth: constraints.maxWidth,
          ),
          builder: (context) => child,
        ),
      ),
      bounce: true,
      expanded: true,
      barrierLabel: _localizations.modalBarrierDismissLabel,
      duration: const Duration(milliseconds: 300),
    );
    return Navigator.of(
      context,
      rootNavigator: true,
    ).push(route).whenComplete(_onSheetClosed);
  }

  void _onSheetClosed() {
    _sheetRoute = null;
    _queueShown.value = false;
    if (mounted) ref.read(lyricsVisibleProvider.notifier).state = false;
  }

  /// The player on a phone: the cover, the lyrics or the queue between the
  /// header and the floating bar (`Now`, `Lyrics`, `Queue`, `Casting`).
  Widget _phoneSheet(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 518),
      child: Consumer(
        builder: (context, ref, _) {
          final coveredByLandscapePlayer =
              _isMobile &&
              MediaQuery.orientationOf(context) == Orientation.landscape;
          if (coveredByLandscapePlayer || !ref.watch(barHasQueueProvider)) {
            return const SizedBox.shrink();
          }
          final song = ref.watch(barMediaItemProvider);
          final lyricsShown = ref.watch(lyricsShownProvider);
          final still = MediaQuery.disableAnimationsOf(context);
          final insets = MediaQuery.viewPaddingOf(context);
          return ValueListenableBuilder<bool>(
            valueListenable: _queueShown,
            builder: (context, showQueue, _) => Padding(
              padding: EdgeInsets.fromLTRB(
                insets.left,
                insets.top,
                insets.right,
                math.max(22, insets.bottom),
              ),
              child: Column(
                children: [
                  _sheetHeader(context, song, showQueue: showQueue),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: still
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: showQueue
                          ? const NowPlayingQueueView(
                              key: ValueKey('queue'),
                              padding: EdgeInsets.fromLTRB(_side, 10, 16, 18),
                            )
                          : lyricsShown
                          ? KeyedSubtree(
                              key: const ValueKey('lyrics'),
                              child: _lyricsFace(song),
                            )
                          : KeyedSubtree(
                              key: const ValueKey('player'),
                              child: _coverFace(context, song),
                            ),
                    ),
                  ),
                  _toolBar(),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _coverFace(BuildContext context, MediaItem? song) => Consumer(
    builder: (context, ref, _) {
      final casting = ref.watch(activeDeviceProvider) != null;
      // The cover reaches a little further out than the text; while another
      // device plays it makes room for the volume.
      final margin = casting ? 40.0 : 20.0;
      return LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: EdgeInsets.only(top: 14, bottom: casting ? 8 : 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: math.max(0, constraints.maxWidth - 2 * margin),
                  ),
                  child: _artworkArea(margin),
                ),
              ),
              _titleBlock(
                context,
                song,
                padding: const EdgeInsets.fromLTRB(_side, 8, 16, 0),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _transport(song),
                  if (casting) const _CastVolume(),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _lyricsFace(MediaItem? song) => Column(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const LyricsView(),
              if (_isMobile && supportsLandscapePlayer)
                Consumer(
                  builder: (context, ref, _) => KeepScreenAwake(
                    force: ref.watch(currentSongHasLyricsProvider),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      _transport(song, playIcon: 46, skipIcon: 34),
      const SizedBox(height: 14),
    ],
  );

  Widget _artworkArea(double margin) => Consumer(
    builder: (context, ref, _) => ValueListenableBuilder<bool>(
      key: const ValueKey('artwork'),
      valueListenable: _isPlaying,
      builder: (context, isPlaying, child) => SwipeableArtwork(
        queue: ref.watch(barMediaQueueProvider),
        currentIndex: ref.watch(barQueueIndexProvider),
        borderRadius: 16,
        artworkBuilder: _artwork,
        horizontalPadding: margin,
        scale: isPlaying ? 1 : 0.82,
      ),
    ),
  );

  /// Close, what is shown, and the song menu.
  Widget _sheetHeader(
    BuildContext context,
    MediaItem? currentSong, {
    required bool showQueue,
  }) => Consumer(
    builder: (context, ref, _) {
      final p = AppPalette.from(context);
      final s = S.of(context);
      final album = currentSong?.album ?? '';
      final device = ref.watch(activeDeviceProvider);
      final (label, value, on) = showQueue
          ? (s.queue, queueSummary(s, ref), false)
          : ref.watch(lyricsShownProvider)
          ? (s.lyrics, currentSong?.title ?? '', false)
          : device != null
          ? (s.playingOn, device.name, true)
          : album.isEmpty
          ? ('', '', false)
          : (s.playingFromAlbum, album, false);
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: _headerRow(
          context,
          currentSong,
          label: label,
          labelColor: on ? p.accent : p.muted,
          value: value,
        ),
      );
    },
  );

  Widget _headerRow(
    BuildContext context,
    MediaItem? currentSong, {
    required String label,
    required Color labelColor,
    required String value,
  }) {
    final p = AppPalette.from(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          RondoIconButton(
            icon: RondoIcons.chevronDown,
            size: 26,
            label: S.of(context).closePlayer,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: value.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.caption.copyWith(
                          fontSize: 12,
                          height: 1.35,
                          color: labelColor,
                        ),
                      ),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.chip.copyWith(
                          fontSize: 14,
                          height: 1.35,
                          color: p.text,
                        ),
                      ),
                    ],
                  ),
          ),
          Consumer(
            builder: (context, ref, _) => ref.watch(barSongProvider) == null
                ? const SizedBox.square(dimension: 48)
                : _moreButton(currentSong),
          ),
        ],
      ),
    );
  }

  /// Title, artist and heart; with [stars] the rating under them (on a
  /// phone it is in the song's menu).
  Widget _titleBlock(
    BuildContext context,
    MediaItem? currentSong, {
    double titleSize = 28,
    double artistSize = 17,
    EdgeInsets padding = EdgeInsets.zero,
    bool stars = false,
  }) {
    final palette = AppPalette.from(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: padding,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      key: const ValueKey('player-title'),
                      behavior: HitTestBehavior.opaque,
                      onTap: currentSong?.extras?['albumId'] != null
                          ? () async {
                              final albumId =
                                  currentSong!.extras!['albumId'] as String;
                              final item = await ref
                                  .read(mediaServerClientProvider)
                                  .getItem(albumId, kind: ItemKind.album);
                              if (!context.mounted) return;
                              final router = GoRouter.of(context);
                              Navigator.of(context).pop();
                              router.goNamed(
                                Routes.album.name,
                                extra: {'album': item},
                              );
                            }
                          : null,
                      child: MarqueeText(
                        currentSong?.title ?? '',
                        bounce: true,
                        style: RondoText.heroTitle.copyWith(
                          fontSize: titleSize,
                          height: 1.25,
                          color: palette.text,
                        ),
                      ),
                    ),
                    ClickableWidget(
                      onPressed: currentSong?.extras?['artistId'] != null
                          ? () async {
                              final artistId =
                                  currentSong!.extras!['artistId'] as String;
                              final item = await ref
                                  .read(mediaServerClientProvider)
                                  .getItem(artistId, kind: ItemKind.artist);
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              context.goNamed(
                                Routes.artist.name,
                                extra: {'artist': item},
                              );
                            }
                          : null,
                      textStyle: RondoText.body.copyWith(
                        fontSize: artistSize,
                        height: 1.4,
                        color: palette.muted,
                      ),
                      child: Text(
                        currentSong?.artist ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _externalMark(),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _likeTrackButton(),
            ],
          ),
        ),
        if (stars)
          _ratingStars(
            size: 22,
            spacing: 18,
            padding: const EdgeInsets.only(top: 14),
            touchPadding: const EdgeInsets.symmetric(vertical: 9),
          ),
      ],
    );
  }

  /// Seek line, times, quality and the transport row.
  Widget _transport(
    MediaItem? song, {
    double playIcon = 58,
    double skipIcon = 44,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PlayerSeek(
        extras: song?.extras,
        onQuality: _aboutCurrent,
        padding: const EdgeInsets.symmetric(horizontal: _side),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: PlayerTransport(
          playing: _isPlaying,
          playIcon: playIcon,
          skipIcon: skipIcon,
        ),
      ),
    ],
  );

  void _aboutCurrent() {
    final song = _currentQueueSong;
    if (song != null) unawaited(showAboutFile(context, song));
  }

  /// Lyrics, Play on, Sleep, Queue and Saved in the floating bar.
  Widget _toolBar() {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Material(
        color: AppPalette.from(context).surface,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Expanded(child: _lyricsButton()),
              Expanded(child: _playOnButton()),
              Expanded(child: _sleepButton()),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _queueShown,
                  builder: (context, isShown, _) => _ActionTab(
                    icon: RondoIcons.queue,
                    label: s.queue,
                    active: isShown,
                    onTap: () => _queueShown.value = !isShown,
                  ),
                ),
              ),
              Expanded(child: _downloadTrackButton()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _playOnButton() => Consumer(
    builder: (context, ref, _) => PlaybackTargetMenuAnchor(
      builder: (open) => _ActionTab(
        icon: RondoIcons.device,
        label: S.of(context).playOn,
        active: ref.watch(activeDeviceProvider) != null,
        onTap: open,
      ),
    ),
  );

  Widget _sleepButton() => Consumer(
    builder: (context, ref, _) => _ActionTab(
      icon: RondoIcons.moon,
      label: S.of(context).sleep,
      active: ref.watch(sleepTimerProvider) != null,
      onTap: () => unawaited(showSleepTimerModal(context)),
    ),
  );

  @override
  void initState() {
    super.initState();
    _animationController = BottomSheet.createAnimationController(this);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _imageProvider.value = const AssetImage(Images.songSample),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _localizations = MaterialLocalizations.of(context);
    _screenSize = MediaQuery.sizeOf(context);

    _isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;

    final deviceType = getDeviceType(_screenSize);
    _isMobile = deviceType == DeviceScreenType.mobile;

    final route = _sheetRoute;
    if (_isMobile && _isLandscape && route != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && route.isActive) {
          Navigator.of(context, rootNavigator: true).removeRoute(route);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = ref.watch(barPlayingProvider);
    if (_isPlaying.value != isPlaying) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _isPlaying.value = isPlaying;
      });
    }
    return Consumer(
      builder: (context, ref, _) {
        final isEmpty = !ref.watch(barHasQueueProvider);
        final device = ref.watch(activeDeviceProvider);
        final currentSong = ref.watch(barMediaItemProvider);
        final image = ref
            .read(imageServiceProvider)
            .artworkImage(currentSong?.artUri);
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _imageProvider.value = image,
        );
        final progress = ref.watch(barProgressProvider);
        final total = progress.duration.inMilliseconds;
        final palette = AppPalette.from(context);
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            axisAlignment: -1,
            child: child,
          ),
          child: isEmpty
              ? const SizedBox(width: double.infinity)
              : TabletLayout.of(context)
              ? TabletPlayerBar(
                  song: currentSong,
                  cover: image,
                  playing: _isPlaying,
                  subtitle: device?.name,
                  subtitleColor: device != null ? palette.accent : null,
                  mark: ref.watch(barSongProvider)?.octoExternal ?? false
                      ? const NotInLibraryBadge(fontSize: 9)
                      : null,
                  onOpen: (panel) {
                    if (panel != null) _tabletPanel.value = panel;
                    unawaited(_onExpand());
                  },
                )
              : MiniPlayer(
                  mark: ref.watch(barSongProvider)?.octoExternal ?? false
                      ? const NotInLibraryBadge(fontSize: 9)
                      : null,
                  title: currentSong?.title ?? '',
                  subtitle: device != null
                      ? device.name
                      : currentSong?.artist ?? '',
                  subtitleColor: device != null ? palette.accent : null,
                  progress: total <= 0
                      ? 0
                      : progress.position.inMilliseconds / total,
                  playing: isPlaying,
                  cover: image,
                  onOpen: _onExpand,
                  onPlayPause: ref.read(barControlsProvider).togglePlay,
                  onNext: ref.read(barControlsProvider).next,
                ),
        );
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _imageProvider.dispose();
    _isPlaying.dispose();
    _queueShown.dispose();
    _tabletPanel.dispose();
    super.dispose();
  }

  /// The full player on a tablet in landscape (`NowPlayingQueue`,
  /// `NowPlayingLyrics` boards): the cover, the controls, and the lyrics or
  /// the queue in a panel on the right.
  Widget _tabletSheet(BuildContext context) => Consumer(
    builder: (context, ref, _) {
      if (!ref.watch(barHasQueueProvider)) return const SizedBox.shrink();
      final song = ref.watch(barMediaItemProvider);
      final palette = AppPalette.from(context);
      final s = S.of(context);
      final album = song?.album ?? '';
      final padding = MediaQuery.paddingOf(context);
      return ColoredBox(
        color: palette.background,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            padding.left + 28,
            padding.top + 16,
            padding.right + 28,
            padding.bottom + 32,
          ),
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: _headerRow(
                  context,
                  song,
                  label: s.playingFromAlbum,
                  labelColor: palette.muted,
                  value: album,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // 380 px cover, 372 px controls and a 388 px panel on
                    // the 1280 x 800 board; the panel and the cover give
                    // way on smaller screens.
                    final panel = (constraints.maxWidth * 0.32).clamp(
                      300.0,
                      420.0,
                    );
                    const controls = 372.0;
                    final cover = [
                      constraints.maxWidth - panel - controls - 2 * 36 - 12,
                      constraints.maxHeight - 32,
                      420.0,
                    ].reduce((a, b) => a < b ? a : b).clamp(160.0, 420.0);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(width: 12),
                        Center(
                          child: SizedBox.square(
                            dimension: cover,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: _artwork(song),
                            ),
                          ),
                        ),
                        const SizedBox(width: 36),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              child: _tabletControls(context, song),
                            ),
                          ),
                        ),
                        const SizedBox(width: 36),
                        SizedBox(width: panel, child: _tabletPanelBox()),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _tabletControls(BuildContext context, MediaItem? song) {
    final s = S.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _titleBlock(
          context,
          song,
          titleSize: 36,
          artistSize: 18,
          stars: true,
        ),
        const SizedBox(height: 14),
        PlayerSeek(extras: song?.extras, onQuality: _aboutCurrent),
        PlayerTransport(playing: _isPlaying),
        const SizedBox(height: 28),
        ValueListenableBuilder<TabletPlayerPanel>(
          valueListenable: _tabletPanel,
          builder: (context, panel, _) => Row(
            children: [
              Expanded(
                child: Consumer(
                  builder: (context, ref, _) => _ActionTab(
                    icon: RondoIcons.lyrics,
                    label: s.lyrics,
                    active: panel == TabletPlayerPanel.lyrics,
                    busy: ref.watch(lyricsLookupPendingProvider),
                    onTap: () => _tabletPanel.value = TabletPlayerPanel.lyrics,
                  ),
                ),
              ),
              Expanded(child: _playOnButton()),
              Expanded(child: _sleepButton()),
              Expanded(
                child: _ActionTab(
                  icon: RondoIcons.queue,
                  label: s.queue,
                  active: panel == TabletPlayerPanel.queue,
                  onTap: () => _tabletPanel.value = TabletPlayerPanel.queue,
                ),
              ),
              Expanded(child: _downloadTrackButton()),
            ],
          ),
        ),
      ],
    );
  }

  /// The rounded panel with the Lyrics and Queue tabs.
  Widget _tabletPanelBox() {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ValueListenableBuilder<TabletPlayerPanel>(
          valueListenable: _tabletPanel,
          builder: (context, panel, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    for (final (value, label) in [
                      (TabletPlayerPanel.lyrics, s.lyrics),
                      (TabletPlayerPanel.queue, s.queue),
                    ]) ...[
                      _PanelTab(
                        label: label,
                        active: panel == value,
                        onTap: () => _tabletPanel.value = value,
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: switch (panel) {
                    TabletPlayerPanel.lyrics => Padding(
                      key: const ValueKey(TabletPlayerPanel.lyrics),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const LyricsView(),
                          if (supportsLandscapePlayer)
                            Consumer(
                              builder: (context, ref, _) => KeepScreenAwake(
                                force: ref.watch(
                                  currentSongHasLyricsProvider,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    TabletPlayerPanel.queue => const NowPlayingQueueView(
                      key: ValueKey(TabletPlayerPanel.queue),
                      padding: EdgeInsets.fromLTRB(16, 4, 8, 12),
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _artwork(MediaItem? currentSong) {
    return SizedBox.expand(
      key: ValueKey(currentSong?.id),
      child: Image(
        image: ref.read(imageServiceProvider).artworkImage(currentSong?.artUri),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: AppPalette.from(context).raised,
          child: Center(
            child: RondoIcon(
              RondoIcons.disc,
              size: 64,
              color: AppPalette.from(context).muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _moreButton(MediaItem? currentSong) => RondoIconButton(
    icon: RondoIcons.more,
    label: S.of(context).songOptions,
    onPressed: () => _onMorePressed(currentSong),
  );

  LibraryItem? get _currentQueueSong => ref.read(barSongProvider);

  Widget _ratingStars({
    required double size,
    required double spacing,
    required EdgeInsets padding,
    EdgeInsets touchPadding = EdgeInsets.zero,
    Alignment? alignment,
  }) => Consumer(
    builder: (context, ref, _) {
      final song = ref.watch(barSongProvider);
      if (!ref.watch(ratingsEnabledProvider) || (song?.octoExternal ?? false)) {
        return const SizedBox.shrink();
      }
      final isOffline = ref.watch(isOfflineProvider);
      final stars = RatingStars(
        rating: song?.userData.rating ?? 0,
        size: size,
        spacing: spacing,
        touchPadding: touchPadding,
        color: AppPalette.from(context).text,
        emptyColor: AppPalette.from(context).muted,
        onChanged: song == null || isOffline
            ? null
            : (rating) => _onRateCurrent(song, rating),
      );
      return Padding(
        padding: padding,
        child: alignment == null
            ? stars
            : Align(alignment: alignment, child: stars),
      );
    },
  );

  Future<void> _onRateCurrent(LibraryItem song, int rating) async {
    final saved = await ref.read(barControlsProvider).rate(song, rating);
    if (saved) return;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This action needs a connection')),
      );
    }
    throw StateError('Rating not saved');
  }

  Future<void> _onLikeCurrent(LibraryItem song) async {
    final saved = await ref.read(barControlsProvider).toggleFavourite(song);
    if (!saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This action needs a connection')),
      );
    }
  }

  Future<void> _onMorePressed(MediaItem? currentSong) async {
    final song = _currentQueueSong;
    if (song == null) return;
    final actions = contextMenuActions(
      context,
      ref,
      song,
      scope: ContextMenuScope.nowPlaying,
      onLike: _onLikeCurrent,
    );
    await showContextMenuSheet(
      context,
      actions: actions,
      header: ContextMenuHeader(
        title: currentSong?.title ?? song.name,
        subtitle: songMenuSubtitle(currentSong),
        image: ref.read(imageServiceProvider).artworkImage(currentSong?.artUri),
      ),
    );
  }

  Widget _lyricsButton() => Consumer(
    builder: (context, ref, _) {
      final isShown = ref.watch(lyricsShownProvider);
      return ValueListenableBuilder<bool>(
        valueListenable: _queueShown,
        builder: (context, queueShown, _) => _ActionTab(
          icon: RondoIcons.lyrics,
          label: S.of(context).lyrics,
          active: isShown && !queueShown,
          busy: ref.watch(lyricsLookupPendingProvider),
          onTap: () {
            _queueShown.value = false;
            ref.read(lyricsVisibleProvider.notifier).state =
                !isShown || queueShown;
          },
        ),
      );
    },
  );

  Widget _downloadTrackButton() => Consumer(
    builder: (context, ref, _) {
      final s = S.of(context);
      final currentSong = ref.watch(currentSongProvider);
      if (currentSong == null ||
          currentSong.isRadioStream ||
          ref.watch(playingElsewhereProvider)) {
        return _ActionTab(icon: RondoIcons.download, label: s.save);
      }
      final isDownloaded = ref
          .watch(isSongDownloadedProvider(currentSong.id))
          .valueOrNull;
      if (isDownloaded == true) {
        return _ActionTab(
          icon: RondoIcons.checkCircle,
          label: s.saved,
          active: true,
          onTap: () =>
              unawaited(confirmRemoveSavedSong(context, ref, currentSong)),
        );
      }
      void download() =>
          ref.read(downloadManagerProvider).downloadSong(currentSong);
      final task = ref.watch(songDownloadTaskProvider(currentSong.id));
      if (task == null) {
        return _ActionTab(
          icon: RondoIcons.download,
          label: s.save,
          onTap: download,
        );
      }
      return ValueListenableBuilder<DownloadStatus>(
        valueListenable: task.status,
        builder: (context, status, _) => task.isDownloadingNow
            ? ValueListenableBuilder<double?>(
                valueListenable: task.progress,
                builder: (context, progress, _) => _ActionTab(
                  icon: RondoIcons.download,
                  label: s.save,
                  active: true,
                  progress: progress ?? 0,
                ),
              )
            : _ActionTab(
                icon: RondoIcons.download,
                label: s.save,
                onTap: download,
              ),
      );
    },
  );

  Widget _externalMark() => Consumer(
    builder: (context, ref, _) =>
        ref.watch(barSongProvider)?.octoExternal ?? false
        ? const Padding(
            padding: EdgeInsets.only(top: 4),
            child: NotInLibraryBadge(),
          )
        : const SizedBox.shrink(),
  );

  Widget _likeTrackButton() => Consumer(
    builder: (context, ref, _) {
      final song = ref.watch(barSongProvider);
      final liked = song?.userData.isFavorite ?? false;
      final palette = AppPalette.from(context);
      final s = S.of(context);
      return RondoIconButton(
        icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
        size: 27,
        label: liked ? s.removeFavourite : s.addFavourite,
        color: liked ? palette.favourite : palette.muted,
        onPressed: song == null ? null : () => _onLikeCurrent(song),
      );
    },
  );
}

/// "Artist, Album" over the menu of the song that plays.
String songMenuSubtitle(MediaItem? song) => [
  song?.artist,
  song?.album,
].nonNulls.where((part) => part.isNotEmpty).join(', ');

/// "10 songs, 38 min left": the queue's length and what is still to play.
String queueSummary(S s, WidgetRef ref) {
  final songs = ref.watch(barQueueProvider);
  final index = math.max(0, ref.watch(barQueueIndexProvider) ?? 0);
  var left = Duration.zero;
  for (final song in songs.skip(index)) {
    // One without a length would make the total wrong.
    if (song.duration <= Duration.zero) return s.songCount(songs.length);
    left += song.duration;
  }
  final played = ref.watch(
    barProgressProvider.select((progress) => progress.position.inMinutes),
  );
  left -= Duration(minutes: played);
  return songs.isEmpty || left <= Duration.zero
      ? s.songCount(songs.length)
      : '${s.songCount(songs.length)}, ${s.minutesLeft(formatMinutes(left))}';
}

/// The volume of the speaker that plays, and the way to another one.
class _CastVolume extends StatelessWidget {
  const _CastVolume();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(_side, 0, 16, 0),
      child: DeviceVolumeSlider(
        leading: Padding(
          padding: const EdgeInsets.only(right: 14),
          child: RondoIcon(RondoIcons.device, size: 22, color: p.accent),
        ),
        trailing: PlaybackTargetMenuAnchor(
          builder: (open) => TextButton(
            onPressed: open,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              foregroundColor: p.text,
            ),
            child: Text(
              S.of(context).change,
              style: RondoText.chip.copyWith(fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the five tools of the player: a 22 px icon over a 12 px label;
/// accent while its panel or mode is on.
class _ActionTab extends StatelessWidget {
  const _ActionTab({
    required this.icon,
    required this.label,
    this.onTap,
    this.active = false,
    this.busy = false,
    this.progress,
  });

  final RondoIcons icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;
  final bool busy;

  /// Download progress 0–1, drawn as a ring around the icon.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final base = active ? palette.accent : palette.soft;
    final color = onTap == null && !active ? base.withValues(alpha: 0.4) : base;
    final value = progress;
    final ringed = value != null || busy;
    Widget glyph = RondoIcon(icon, size: ringed ? 14 : 22, color: color);
    if (ringed) {
      glyph = Stack(
        alignment: Alignment.center,
        children: [
          glyph,
          if (busy)
            WaitingRing(size: 34, color: palette.accent)
          else
            ProgressRing(value: value!, size: 34, color: palette.accent),
        ],
      );
    }
    return Semantics(
      button: true,
      selected: active,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 70),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 24,
                child: OverflowBox(
                  maxWidth: 34,
                  maxHeight: 34,
                  child: Center(child: glyph),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.3),
                style: RondoText.label.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lyrics or Queue at the top of the tablet player's panel: 14 px, 800
/// active on a raised pill, 700 muted otherwise.
class _PanelTab extends StatelessWidget {
  const _PanelTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? palette.raised : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: active ? FontWeight.w800 : FontWeight.w700,
                color: active ? palette.text : palette.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
