import 'dart:async';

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
import 'package:jplayer/src/presentation/widgets/marquee_text.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:responsive_builder/responsive_builder.dart';

const _sheetHorizontalPadding = 32.0;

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
  late ThemeData _theme;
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
          : SafeArea(
              minimum: EdgeInsets.only(
                top: _isMobile ? 0 : 20,
                bottom: _isMobile ? 20 : 60,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 518),
                child: Consumer(
                  builder: (context, ref, _) {
                    final coveredByLandscapePlayer =
                        _isMobile &&
                        MediaQuery.orientationOf(context) ==
                            Orientation.landscape;
                    if (coveredByLandscapePlayer ||
                        !ref.watch(barHasQueueProvider)) {
                      return const SizedBox.shrink();
                    }
                    final currentSong = ref.watch(barMediaItemProvider);
                    final lyricsExpanded =
                        _isMobile && ref.watch(lyricsShownProvider);
                    return Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        _sheetHeader(context, currentSong),
                        Expanded(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _queueShown,
                            builder: (context, showQueue, _) => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: KeyedSubtree(
                                key: ValueKey(
                                  showQueue
                                      ? 'queue'
                                      : lyricsExpanded
                                      ? 'lyrics'
                                      : 'player',
                                ),
                                child: Column(
                                  children: [
                                    if (showQueue)
                                      const Expanded(
                                        child: NowPlayingQueueView(),
                                      )
                                    else if (lyricsExpanded)
                                      Expanded(child: _artworkArea())
                                    else ...[
                                      // The cover sits under the header (326 px on
                                      // a 390 px phone) and shrinks on short
                                      // screens; spare room goes below the controls.
                                      Flexible(
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxHeight:
                                                MediaQuery.sizeOf(
                                                  context,
                                                ).width -
                                                2 * _sheetHorizontalPadding +
                                                16,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 12,
                                            ),
                                            child: _artworkArea(),
                                          ),
                                        ),
                                      ),
                                      _titleBlock(context, currentSong),
                                    ],
                                    _transport(currentSong),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        _extraControls(),
                      ],
                    );
                  },
                ),
              ),
            ),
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

  Widget _artworkArea() => Consumer(
    builder: (context, ref, child) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: ref.watch(lyricsShownProvider)
          ? Padding(
              key: const ValueKey('lyrics'),
              padding: const EdgeInsets.symmetric(
                horizontal: _sheetHorizontalPadding,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LyricsView(color: AppColors.from(context).text),
                  if (_isMobile && supportsLandscapePlayer)
                    const KeepScreenAwake(force: true),
                ],
              ),
            )
          : child,
    ),
    child: ValueListenableBuilder<bool>(
      key: const ValueKey('artwork'),
      valueListenable: _isPlaying,
      builder: (context, isPlaying, child) => SwipeableArtwork(
        queue: ref.watch(barMediaQueueProvider),
        currentIndex: ref.watch(barQueueIndexProvider),
        borderRadius: 14,
        artworkBuilder: _artwork,
        horizontalPadding: _sheetHorizontalPadding,
        scale: isPlaying ? 1 : 0.82,
      ),
    ),
  );

  /// Close, "Playing from album" and the song menu (`ice-N-Playing`).
  Widget _sheetHeader(BuildContext context, MediaItem? currentSong) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final album = currentSong?.album ?? '';
    return ValueListenableBuilder<bool>(
      valueListenable: _queueShown,
      builder: (context, showQueue, _) => Consumer(
        builder: (context, ref, _) {
          final lyricsShown = ref.watch(lyricsShownProvider);
          final (label, value) = showQueue
              ? (s.queue, s.songCount(ref.watch(barMediaQueueProvider).length))
              : lyricsShown
              ? (s.lyrics, currentSong?.title ?? '')
              : album.isEmpty
              ? ('', '')
              : (s.playingFromAlbum, album);
          return _headerRow(context, palette, s, currentSong, label, value);
        },
      ),
    );
  }

  Widget _headerRow(
    BuildContext context,
    AppPalette palette,
    S s,
    MediaItem? currentSong,
    String label,
    String value,
  ) {
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            _square(
              icon: RondoIcons.chevronDown,
              size: 24,
              tooltip: s.closePlayer,
              color: palette.text,
              onTap: () => Navigator.of(context).maybePop(),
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
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            color: palette.muted,
                          ),
                        ),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            height: 1.35,
                            color: palette.text,
                          ),
                        ),
                      ],
                    ),
            ),
            Consumer(
              builder: (context, ref, _) => ref.watch(barSongProvider) == null
                  ? const SizedBox.square(dimension: 44)
                  : _moreButton(currentSong),
            ),
          ],
        ),
      ),
    );
  }

  /// A 44 px (or [box]) icon button in the design's style.
  Widget _square({
    required RondoIcons icon,
    required String tooltip,
    required Color color,
    VoidCallback? onTap,
    double size = 22,
    double box = 44,
  }) => IconButton(
    onPressed: onTap,
    tooltip: tooltip,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(width: box, height: box),
    icon: RondoIcon(
      icon,
      size: size,
      color: onTap == null ? color.withValues(alpha: 0.4) : color,
    ),
  );

  /// Title, artist, heart and stars (`ice-N-Playing`).
  Widget _titleBlock(
    BuildContext context,
    MediaItem? currentSong, {
    double titleSize = 23,
    double artistSize = 14,
    EdgeInsets padding = const EdgeInsets.fromLTRB(24, 10, 16, 0),
    bool starsAtStart = false,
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
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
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
                      textStyle: TextStyle(
                        fontSize: artistSize,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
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
        if (starsAtStart)
          _ratingStars(
            size: 22,
            spacing: 18,
            padding: const EdgeInsets.only(top: 14),
            touchPadding: const EdgeInsets.symmetric(vertical: 9),
          )
        else
          _sheetRatingStars(),
      ],
    );
  }

  /// Seek bar, times, quality and the transport row; shown in every mode.
  Widget _transport(MediaItem? currentSong) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerSeek(extras: currentSong?.extras),
        SizedBox(
          height: 88,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PlayerTransport(playing: _isPlaying),
          ),
        ),
      ],
    );
  }

  /// Lyrics, Play on, Sleep, Queue and Save (`ice-N-Playing`).
  Widget _extraControls() {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(child: _lyricsButton()),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final target = ref.watch(playbackTargetProvider);
                return PlaybackTargetMenuAnchor(
                  builder: (open) => _ActionTab(
                    icon: RondoIcons.device,
                    label: s.playOn,
                    active: target.kind != PlaybackTargetKind.local,
                    onTap: open,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) => _ActionTab(
                icon: RondoIcons.moon,
                label: s.sleep,
                active: ref.watch(sleepTimerProvider) != null,
                onTap: () => unawaited(showSleepTimerModal(context)),
              ),
            ),
          ),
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
    );
  }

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
    _theme = Theme.of(context);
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
                  onPrevious: ref.read(barControlsProvider).previous,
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
                child: Row(
                  children: [
                    _square(
                      icon: RondoIcons.chevronDown,
                      size: 24,
                      box: 48,
                      tooltip: s.closePlayer,
                      color: palette.text,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: album.isEmpty
                          ? const SizedBox.shrink()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  s.playingFromAlbum,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                    color: palette.muted,
                                  ),
                                ),
                                Text(
                                  album,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    height: 1.4,
                                    color: palette.text,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    if (ref.watch(barSongProvider) == null)
                      const SizedBox.square(dimension: 48)
                    else
                      _moreButton(song),
                  ],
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
          padding: EdgeInsets.zero,
          starsAtStart: true,
        ),
        const SizedBox(height: 14),
        // PlayerSeek pads itself by 24 px; this one lines up with the title.
        _SeekWithoutInset(extras: song?.extras),
        const SizedBox(height: 20),
        PlayerTransport(
          playing: _isPlaying,
          playSize: 84,
          playRadius: 24,
          skipBox: 52,
        ),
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
              Expanded(
                child: Consumer(
                  builder: (context, ref, _) {
                    final target = ref.watch(playbackTargetProvider);
                    return PlaybackTargetMenuAnchor(
                      builder: (open) => _ActionTab(
                        icon: RondoIcons.device,
                        label: s.playOn,
                        active: target.kind != PlaybackTargetKind.local,
                        onTap: open,
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: Consumer(
                  builder: (context, ref, _) => _ActionTab(
                    icon: RondoIcons.moon,
                    label: s.sleep,
                    active: ref.watch(sleepTimerProvider) != null,
                    onTap: () => unawaited(showSleepTimerModal(context)),
                  ),
                ),
              ),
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
                          LyricsView(color: palette.text),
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
                      padding: EdgeInsets.fromLTRB(0, 4, 0, 12),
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

  Widget _moreButton(MediaItem? currentSong) => _square(
    icon: RondoIcons.more,
    tooltip: S.of(context).songOptions,
    color: AppPalette.from(context).text,
    onTap: () => _onMorePressed(currentSong),
  );

  LibraryItem? get _currentQueueSong => ref.read(barSongProvider);

  Widget _sheetRatingStars() => _ratingStars(
    size: 22,
    spacing: 20,
    padding: EdgeInsets.zero,
    touchPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
    alignment: Alignment.center,
  );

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
        color: _theme.colorScheme.primary,
        emptyColor: AppPalette.from(context).raised,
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
        subtitle: currentSong?.artist,
        image: ref.read(imageServiceProvider).artworkImage(currentSong?.artUri),
      ),
    );
  }

  Widget _lyricsButton() => Consumer(
    builder: (context, ref, _) {
      final hasLyrics = ref.watch(currentSongHasLyricsProvider);
      final isShown = ref.watch(lyricsShownProvider);
      final isLookingUp = ref.watch(lyricsLookupPendingProvider);
      final s = S.of(context);
      return Tooltip(
        message: switch ((hasLyrics, isShown)) {
          (_, true) => s.hideLyrics,
          (true, false) => s.lyrics,
          (false, false) when isLookingUp => s.lookingForLyrics,
          (false, false) => s.noLyrics,
        },
        child: _ActionTab(
          icon: RondoIcons.lyrics,
          label: s.lyrics,
          active: isShown,
          busy: isLookingUp,
          onTap: hasLyrics || isShown
              ? () {
                  _queueShown.value = false;
                  ref.read(lyricsVisibleProvider.notifier).state = !isShown;
                }
              : null,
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
      return _square(
        icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
        size: 26,
        tooltip: liked ? s.removeFavourite : s.addFavourite,
        color: liked ? palette.favourite : palette.muted,
        onTap: song == null ? null : () => _onLikeCurrent(song),
      );
    },
  );
}

/// One of the five actions under the player controls: 22 px icon over an
/// 11 px label, muted; accent while its panel or mode is on.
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
    final base = active ? palette.accent : palette.muted;
    final color = onTap == null && !active ? base.withValues(alpha: 0.4) : base;
    Widget glyph = RondoIcon(icon, size: 22, color: color);
    final value = progress;
    if (value != null || busy) {
      glyph = Stack(
        alignment: Alignment.center,
        children: [
          glyph,
          SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(
              value: busy ? null : value,
              strokeWidth: 2,
              color: palette.accent,
            ),
          ),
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
        child: SizedBox(
          height: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(dimension: 28, child: Center(child: glyph)),
              const SizedBox(height: 1),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.3),
                style: TextStyle(
                  fontSize: 11,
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

/// [PlayerSeek] without its 24 px side inset, to line up with the title.
class _SeekWithoutInset extends StatelessWidget {
  const _SeekWithoutInset({required this.extras});

  final Map<String, dynamic>? extras;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox(height: 12, child: PositionSlider.bar()),
      const SizedBox(height: 6),
      Stack(
        alignment: Alignment.center,
        children: [
          const PositionLabels.bar(fontSize: 12),
          AudioQualityBadge.heard(extras),
        ],
      ),
    ],
  );
}
