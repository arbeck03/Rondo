import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/widgets/marquee_text.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:just_audio/just_audio.dart';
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
      builder: (context) => SafeArea(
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
                  MediaQuery.orientationOf(context) == Orientation.landscape;
              if (coveredByLandscapePlayer || !ref.watch(barHasQueueProvider)) {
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
                                const Expanded(child: NowPlayingQueueView())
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
                                          MediaQuery.sizeOf(context).width -
                                          2 * _sheetHorizontalPadding +
                                          16,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 12),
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
  Widget _titleBlock(BuildContext context, MediaItem? currentSong) {
    final palette = AppPalette.from(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MarqueeText(
                      currentSong?.title ?? '',
                      bounce: true,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                        color: palette.text,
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
                        fontSize: 14,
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
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _likeTrackButton(),
            ],
          ),
        ),
        _sheetRatingStars(),
      ],
    );
  }

  /// Seek bar, times, quality and the transport row; shown in every mode.
  Widget _transport(MediaItem? currentSong) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
          child: Column(
            children: [
              const SizedBox(height: 12, child: PositionSlider.bar()),
              const SizedBox(height: 6),
              Stack(
                alignment: Alignment.center,
                children: [
                  const PositionLabels.bar(fontSize: 12),
                  AudioQualityBadge.heard(currentSong?.extras),
                ],
              ),
            ],
          ),
        ),
        SizedBox(
          height: 88,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _randomQueueButton(),
                _prevTrackButton(),
                _playPauseButton(),
                _nextTrackButton(),
                _repeatTrackButton(),
              ],
            ),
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
              : MiniPlayer(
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
                  deviceButton: _miniDeviceButton(casting: device != null),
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
    super.dispose();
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
      if (!ref.watch(ratingsEnabledProvider)) {
        return const SizedBox.shrink();
      }
      final song = ref.watch(barSongProvider);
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

  Widget _miniDeviceButton({required bool casting}) {
    final palette = AppPalette.from(context);
    return PlaybackTargetMenuAnchor(
      builder: (open) => IconButton(
        onPressed: open,
        tooltip: S.of(context).playOnDevice,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        icon: RondoIcon(
          RondoIcons.device,
          size: 20,
          color: casting ? palette.accent : palette.muted,
        ),
      ),
    );
  }

  Widget _playPauseButton() => ValueListenableBuilder<bool>(
    valueListenable: _isPlaying,
    builder: (context, playing, _) {
      final palette = AppPalette.from(context);
      final s = S.of(context);
      return Semantics(
        button: true,
        label: playing ? s.pause : s.play,
        excludeSemantics: true,
        onTap: ref.read(barControlsProvider).togglePlay,
        child: Material(
          color: palette.accent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: ref.read(barControlsProvider).togglePlay,
            borderRadius: BorderRadius.circular(24),
            child: SizedBox.square(
              dimension: 76,
              child: Center(
                child: RondoIcon(
                  playing ? RondoIcons.pause : RondoIcons.play,
                  size: 32,
                  color: palette.onAccent,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _prevTrackButton() => _square(
    icon: RondoIcons.previous,
    size: 32,
    box: 56,
    tooltip: S.of(context).previousTrack,
    color: AppPalette.from(context).text,
    onTap: ref.read(barControlsProvider).previous,
  );

  Widget _nextTrackButton() => _square(
    icon: RondoIcons.next,
    size: 32,
    box: 56,
    tooltip: S.of(context).nextTrack,
    color: AppPalette.from(context).text,
    onTap: ref.read(barControlsProvider).next,
  );

  Widget _randomQueueButton() => Consumer(
    builder: (context, ref, child) {
      final enabled = ref.watch(barShuffleProvider);
      final palette = AppPalette.from(context);
      return Semantics(
        toggled: enabled,
        child: _square(
          icon: RondoIcons.shuffle,
          tooltip: S.of(context).shuffle,
          color: enabled ? palette.accent : palette.text,
          onTap: () =>
              ref.read(barControlsProvider).setShuffle(enabled: !enabled),
        ),
      );
    },
  );

  Widget _repeatTrackButton() => Consumer(
    builder: (context, ref, _) {
      final mode = ref.watch(barRepeatProvider);
      final palette = AppPalette.from(context);
      return Semantics(
        toggled: mode != LoopMode.off,
        child: _square(
          icon: mode == LoopMode.one ? RondoIcons.repeatOne : RondoIcons.repeat,
          tooltip: S.of(context).repeat,
          color: mode == LoopMode.off ? palette.text : palette.accent,
          onTap: () => ref.read(barControlsProvider).setRepeat(
            switch (mode) {
              LoopMode.off => LoopMode.all,
              LoopMode.all => LoopMode.one,
              LoopMode.one => LoopMode.off,
            },
          ),
        ),
      );
    },
  );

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
