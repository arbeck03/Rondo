import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/tablet/tablet_player_bar.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/file_facts.dart';
import 'package:jplayer/src/presentation/utils/open_artist.dart';
import 'package:jplayer/src/presentation/widgets/about_file_sheet.dart';
import 'package:jplayer/src/presentation/widgets/marquee_text.dart';
import 'package:jplayer/src/presentation/widgets/now_playing_edge.dart';
import 'package:jplayer/src/presentation/widgets/remove_saved_song.dart';
import 'package:jplayer/src/presentation/widgets/volume_control.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:responsive_builder/responsive_builder.dart';

/// Icons and words on the shaded top of the cover, in every palette.
const _onCover = Colors.white;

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
  final _tabletPanel = ValueNotifier<TabletPlayerPanel?>(null);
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
          : _isMobile
          ? _phoneSheet(context)
          : _uprightTabletSheet(context),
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
    // Nothing sets the icons again by itself once this page is gone.
    if (mounted) {
      SystemChrome.setSystemUIOverlayStyle(
        _overlayStyle(AppPalette.from(context), onCover: false),
      );
    }
    if (mounted) ref.read(lyricsVisibleProvider.notifier).state = false;
  }

  /// The player on a phone (`NowEdge`): the cover from edge to edge, the song
  /// at its foot, and the seek line, buttons and bar, which stay where they
  /// are while the lyrics are open (`Lyrics`).
  Widget _phoneSheet(BuildContext context) => Consumer(
    builder: (context, ref, _) {
      final coveredByLandscapePlayer =
          MediaQuery.orientationOf(context) == Orientation.landscape;
      if (coveredByLandscapePlayer || !ref.watch(barHasQueueProvider)) {
        return const SizedBox.shrink();
      }
      final p = AppPalette.from(context);
      final song = ref.watch(barMediaItemProvider);
      final next = ref.watch(barNextItemProvider);
      final lyricsShown = ref.watch(lyricsShownProvider);
      final casting = ref.watch(activeDeviceProvider) != null;
      final insets = MediaQuery.viewPaddingOf(context);
      final text = MediaQuery.textScalerOf(context);
      final duration = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300);
      final deck = PlayerDeck(
        playing: _isPlaying,
        extras: song?.extras,
        onQuality: _aboutCurrent,
      );
      // Below the header with the two lines it can have.
      final headerBottom = insets.top + 4 + math.max(48, text.scale(26) * 1.35);
      return ValueListenableBuilder<bool>(
        valueListenable: _queueShown,
        builder: (context, showQueue, _) {
          final onCover = !showQueue && !lyricsShown;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: _overlayStyle(p, onCover: onCover),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final layout = EdgeLayout.of(
                                  width: constraints.maxWidth,
                                  height: constraints.maxHeight,
                                  screenHeight: MediaQuery.sizeOf(
                                    context,
                                  ).height,
                                  headerBottom: headerBottom,
                                  text: text,
                                );
                                return Stack(
                                  children: [
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      right: 0,
                                      height: layout.cover,
                                      child: IgnorePointer(
                                        ignoring: !onCover,
                                        child: AnimatedOpacity(
                                          opacity: onCover ? 1 : 0,
                                          duration: duration,
                                          child: EdgeCover(
                                            song: song,
                                            next: next,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned.fill(
                                      child: AnimatedSwitcher(
                                        duration: duration,
                                        child: showQueue
                                            ? const SizedBox.shrink()
                                            : lyricsShown
                                            ? Padding(
                                                key: const ValueKey('lyrics'),
                                                padding: EdgeInsets.fromLTRB(
                                                  _side,
                                                  headerBottom,
                                                  _side,
                                                  0,
                                                ),
                                                child: _lyrics(),
                                              )
                                            : _songOnCover(
                                                context,
                                                song,
                                                next,
                                                layout,
                                                constraints.maxWidth,
                                              ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          ExcludeSemantics(excluding: showQueue, child: deck),
                          if (casting)
                            ExcludeSemantics(
                              excluding: showQueue,
                              child: const _CastVolume(),
                            ),
                        ],
                      ),
                      // The queue has no buttons of its own: it covers them.
                      Positioned.fill(
                        child: IgnorePointer(
                          ignoring: !showQueue,
                          child: AnimatedSwitcher(
                            duration: duration,
                            child: showQueue
                                ? ColoredBox(
                                    key: const ValueKey('queue'),
                                    color: p.background,
                                    child: NowPlayingQueueView(
                                      padding: EdgeInsets.fromLTRB(
                                        _side,
                                        10 + headerBottom,
                                        16,
                                        18,
                                      ),
                                    ),
                                  )
                                : const SizedBox.expand(),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: ColoredBox(
                          color: onCover ? Colors.transparent : p.background,
                          child: Padding(
                            padding: EdgeInsets.only(top: insets.top),
                            child: _sheetHeader(
                              context,
                              song,
                              showQueue: showQueue,
                              onCover: onCover,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _toolBar(compact: true),
                SizedBox(height: math.max(22, insets.bottom)),
              ],
            ),
          );
        },
      );
    },
  );

  /// White status bar icons over the cover; else those of the palette. The
  /// buttons below the app keep the palette's.
  static SystemUiOverlayStyle _overlayStyle(
    AppPalette p, {
    required bool onCover,
  }) {
    final page = p.brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return onCover
        ? page.copyWith(
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          )
        : page;
  }

  /// The title, artists, album and heart at the foot of the cover, and the
  /// next song under them.
  Widget _songOnCover(
    BuildContext context,
    MediaItem? song,
    MediaItem? next,
    EdgeLayout layout,
    double width,
  ) {
    final p = AppPalette.from(context);
    final text = MediaQuery.textScalerOf(context);
    final textWidth = math.max(0, width - _side - 48 - 16).toDouble();
    final external = ref.watch(barSongProvider)?.octoExternal ?? false;
    final (style, lines) = EdgeText.fit(
      song?.title ?? '',
      width: textWidth,
      height:
          layout.textHeight -
          EdgeText.below(text) -
          (external ? 4 + text.scale(11) * 1.35 + 8 : 0),
      text: text,
      base: DefaultTextStyle.of(context).style,
    );
    final openAlbum = _albumOpener(context, song);
    Widget words = SizedBox(
      width: width,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(width: _side),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  key: const ValueKey('player-title'),
                  behavior: HitTestBehavior.opaque,
                  onTap: openAlbum,
                  child: Text(
                    song?.title ?? '',
                    maxLines: lines,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(color: p.text),
                  ),
                ),
                const SizedBox(height: EdgeText.gap),
                ClickableWidget(
                  onPressed: _artistOpener(context, song),
                  textStyle: EdgeText.artist.copyWith(color: p.text),
                  child: Text(
                    song?.artist ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (song?.album case final album? when album.isNotEmpty)
                  ClickableWidget(
                    onPressed: openAlbum,
                    textStyle: EdgeText.album.copyWith(color: p.muted),
                    child: Text(
                      album,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                _externalMark(),
              ],
            ),
          ),
          _likeTrackButton(size: 23),
          const SizedBox(width: 16),
        ],
      ),
    );
    // Only in a window far too low for the text at its size.
    if (layout.textHeight <
        EdgeText.below(text) + EdgeText.line(EdgeText.smallTitle, text)) {
      words = FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: words,
      );
    }
    return Padding(
      key: const ValueKey('player'),
      padding: const EdgeInsets.only(bottom: EdgeLayout.bottomGap),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(child: words),
          if (layout.showsNext) ...[
            const SizedBox(height: EdgeLayout.nextGap),
            SizedBox(
              height: EdgeLayout.nextHeight(text),
              child: next == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _side),
                      child: NextSongRow(
                        next: next,
                        onTap: () => _queueShown.value = true,
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  /// The player on a tablet held upright: the cover, the lyrics or the queue
  /// between the header and the floating bar.
  Widget _uprightTabletSheet(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 518),
      child: Consumer(
        builder: (context, ref, _) {
          if (!ref.watch(barHasQueueProvider)) {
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
          child: _lyrics(),
        ),
      ),
      const SizedBox(height: 8),
      _transport(song, playIcon: 46, skipIcon: 34),
      const SizedBox(height: 14),
    ],
  );

  Widget _lyrics() => Stack(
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

  /// Close, what is shown, and the song menu. [onCover] it is white, and
  /// names only the speaker that plays.
  Widget _sheetHeader(
    BuildContext context,
    MediaItem? currentSong, {
    required bool showQueue,
    bool onCover = false,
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
          : album.isEmpty || onCover
          ? ('', '', false)
          : (s.playingFromAlbum, album, false);
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: _headerRow(
          context,
          currentSong,
          label: label,
          labelColor: onCover
              ? _onCover
              : on
              ? p.accent
              : p.muted,
          color: onCover ? _onCover : p.text,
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
    required Color color,
    required String value,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          RondoIconButton(
            icon: RondoIcons.chevronDown,
            size: 26,
            color: color,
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
                          color: color,
                        ),
                      ),
                    ],
                  ),
          ),
          Consumer(
            builder: (context, ref, _) => ref.watch(barSongProvider) == null
                ? const SizedBox.square(dimension: 48)
                : _moreButton(currentSong, color: color),
          ),
        ],
      ),
    );
  }

  VoidCallback? _albumOpener(BuildContext context, MediaItem? song) {
    final id = song?.extras?['albumId'] as String?;
    if (id == null) return null;
    return () async {
      final item = await ref
          .read(mediaServerClientProvider)
          .getItem(id, kind: ItemKind.album);
      if (!context.mounted) return;
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      router.goNamed(Routes.album.name, extra: {'album': item});
    };
  }

  VoidCallback? _artistOpener(BuildContext context, MediaItem? song) {
    final current = ref.read(barSongProvider);
    final id = (song?.extras?['artistId'] as String?)?.trim();
    final name =
        (song?.artist?.trim().isNotEmpty ?? false)
            ? song!.artist!.trim()
            : current?.effectiveArtists.firstOrNull?.name ??
                current?.albumArtist;
    if ((id == null || id.isEmpty) && (name == null || name.isEmpty)) {
      return null;
    }
    return () => unawaited(
      openArtistProfile(
        context,
        ref,
        artistId: id,
        artistName: name,
        external: current?.octoExternal ?? false,
        catalogSourceId: current?.externalAlbum?['source'] as String?,
        catalogArtistId:
            (current?.externalAlbum?['additionalData']
                as Map<String, dynamic>?)?['artistId']
                as String?,
        popFirst: true,
        useGo: true,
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
                      onTap: _albumOpener(context, currentSong),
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
                      onPressed: _artistOpener(context, currentSong),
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

  /// Lyrics, Play on, Sleep, Queue and Saved in the floating bar, 60 high
  /// when [compact], else 70.
  Widget _toolBar({bool compact = false}) {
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
              Expanded(child: _lyricsButton(compact: compact)),
              Expanded(child: _playOnButton(compact: compact)),
              Expanded(child: _sleepButton(compact: compact)),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _queueShown,
                  builder: (context, isShown, _) => _ActionTab(
                    icon: RondoIcons.queue,
                    label: s.queue,
                    active: isShown,
                    compact: compact,
                    onTap: () => _queueShown.value = !isShown,
                  ),
                ),
              ),
              Expanded(child: _downloadTrackButton(compact: compact)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _playOnButton({bool compact = false}) => Consumer(
    builder: (context, ref, _) => PlaybackTargetMenuAnchor(
      builder: (open) => _ActionTab(
        icon: RondoIcons.device,
        label: S.of(context).playOn,
        active: ref.watch(activeDeviceProvider) != null,
        compact: compact,
        onTap: open,
      ),
    ),
  );

  Widget _sleepButton({bool compact = false}) => Consumer(
    builder: (context, ref, _) => _ActionTab(
      icon: RondoIcons.moon,
      label: S.of(context).sleep,
      active: ref.watch(sleepTimerProvider) != null,
      compact: compact,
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
    ref.listenManual(openPlayerRequestProvider, (_, request) {
      if (!mounted || !ref.read(barHasQueueProvider)) return;
      if (request.queue) {
        _queueShown.value = true;
        _tabletPanel.value = TabletPlayerPanel.queue;
      }
      if (!(_sheetRoute?.isActive ?? false)) unawaited(_onExpand());
    });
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
        if (_imageProvider.value != image) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _imageProvider.value = image;
          });
        }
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
                  mark:
                      ref.watch(
                        barSongProvider.select((s) => s?.octoExternal ?? false),
                      )
                      ? const NotInLibraryBadge(fontSize: 9)
                      : null,
                  onOpen: (panel) {
                    _tabletPanel.value = panel;
                    unawaited(_onExpand());
                  },
                )
              : MiniPlayer(
                  mark:
                      ref.watch(
                        barSongProvider.select((s) => s?.octoExternal ?? false),
                      )
                      ? const NotInLibraryBadge(fontSize: 9)
                      : null,
                  title: currentSong?.title ?? '',
                  subtitle: device != null
                      ? device.name
                      : currentSong?.artist ?? '',
                  subtitleColor: device != null ? palette.accent : null,
                  progressLine: const _MiniProgressLine(),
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
  /// The player on a tablet (`TabletNow`): the cover left; the lyrics or the
  /// queue over the song and its controls right.
  Widget _tabletSheet(BuildContext context) => Consumer(
    builder: (context, ref, _) {
      if (!ref.watch(barHasQueueProvider)) return const SizedBox.shrink();
      final song = ref.watch(barMediaItemProvider);
      final p = AppPalette.from(context);
      final size = MediaQuery.sizeOf(context);
      final insets = MediaQuery.viewPaddingOf(context);
      final edge = size.width >= 1120 ? 72.0 : 40.0;
      final cover = math.min(
        size.height - insets.vertical - 208,
        (size.width - 3 * edge) / 2 + 24,
      );
      return ColoredBox(
        color: p.background,
        child: Padding(
          padding: insets,
          child: Stack(
            children: [
              Positioned(
                left: edge - 24,
                top: 32,
                child: RondoIconButton(
                  icon: RondoIcons.chevronDown,
                  size: 28,
                  label: S.of(context).closePlayer,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(edge, 0, edge, 32),
                child: Row(
                  spacing: edge,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 32),
                      child: SizedBox.square(
                        dimension: cover,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: _artwork(song),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 20),
                          _tabletTools(song),
                          const SizedBox(height: 14),
                          Expanded(child: _tabletPanelView()),
                          const SizedBox(height: 20),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: size.height * 0.55,
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _titleBlock(
                                    context,
                                    song,
                                    titleSize: size.width >= 1120 ? 44 : 34,
                                    artistSize: 20,
                                    stars: true,
                                  ),
                                  const SizedBox(height: 14),
                                  PlayerSeek(
                                    extras: song?.extras,
                                    onQuality: _aboutCurrent,
                                  ),
                                  const SizedBox(height: 6),
                                  PlayerTransport(
                                    playing: _isPlaying,
                                    playIcon: 66,
                                    skipIcon: 48,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// Lyrics when the song has some, else the queue, until one is picked.
  TabletPlayerPanel _panelOf(WidgetRef ref, TabletPlayerPanel? picked) =>
      picked ??
      (ref.watch(currentSongHasLyricsProvider)
          ? TabletPlayerPanel.lyrics
          : TabletPlayerPanel.queue);

  Widget _tabletTools(MediaItem? song) {
    final s = S.of(context);
    return ValueListenableBuilder<TabletPlayerPanel?>(
      valueListenable: _tabletPanel,
      builder: (context, picked, _) => Consumer(
        builder: (context, ref, _) {
          final panel = _panelOf(ref, picked);
          return Row(
            children: [
              Expanded(
                child: _ActionTab(
                  icon: RondoIcons.lyrics,
                  label: s.lyrics,
                  active: panel == TabletPlayerPanel.lyrics,
                  busy: ref.watch(lyricsLookupPendingProvider),
                  onTap: () => _tabletPanel.value = TabletPlayerPanel.lyrics,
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
              _moreButton(song),
            ],
          );
        },
      ),
    );
  }

  Widget _tabletPanelView() => ValueListenableBuilder<TabletPlayerPanel?>(
    valueListenable: _tabletPanel,
    builder: (context, picked, _) => Consumer(
      builder: (context, ref, _) => AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        child: switch (_panelOf(ref, picked)) {
          TabletPlayerPanel.lyrics => Stack(
            key: const ValueKey(TabletPlayerPanel.lyrics),
            fit: StackFit.expand,
            children: [
              const LyricsView(stage: true, padding: EdgeInsets.zero),
              if (supportsLandscapePlayer)
                KeepScreenAwake(
                  force: ref.watch(currentSongHasLyricsProvider),
                ),
            ],
          ),
          TabletPlayerPanel.queue => const NowPlayingQueueView(
            key: ValueKey(TabletPlayerPanel.queue),
          ),
        },
      ),
    ),
  );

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

  Widget _moreButton(MediaItem? currentSong, {Color? color}) => RondoIconButton(
    icon: RondoIcons.more,
    color: color,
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
      final stars = RatingStars(
        rating: song?.userData.rating ?? 0,
        size: size,
        spacing: spacing,
        touchPadding: touchPadding,
        color: AppPalette.from(context).text,
        emptyColor: AppPalette.from(context).muted,
        onChanged: song == null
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

  Widget _lyricsButton({bool compact = false}) => Consumer(
    builder: (context, ref, _) {
      final isShown = ref.watch(lyricsShownProvider);
      return ValueListenableBuilder<bool>(
        valueListenable: _queueShown,
        builder: (context, queueShown, _) => _ActionTab(
          icon: RondoIcons.lyrics,
          label: S.of(context).lyrics,
          active: isShown && !queueShown,
          compact: compact,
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

  Widget _downloadTrackButton({bool compact = false}) => Consumer(
    builder: (context, ref, _) {
      final s = S.of(context);
      final currentSong = ref.watch(currentSongProvider);
      if (currentSong == null ||
          currentSong.isRadioStream ||
          ref.watch(playingElsewhereProvider)) {
        return _ActionTab(
          icon: RondoIcons.download,
          label: s.save,
          compact: compact,
        );
      }
      final isDownloaded = ref
          .watch(isSongDownloadedProvider(currentSong.id))
          .valueOrNull;
      if (isDownloaded == true) {
        return _ActionTab(
          icon: RondoIcons.checkCircle,
          label: s.saved,
          active: true,
          compact: compact,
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
          compact: compact,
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
                  compact: compact,
                  progress: progress ?? 0,
                ),
              )
            : _ActionTab(
                icon: RondoIcons.download,
                label: s.save,
                compact: compact,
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

  Widget _likeTrackButton({double size = 27}) => Consumer(
    builder: (context, ref, _) {
      final song = ref.watch(barSongProvider);
      final liked = song?.userData.isFavorite ?? false;
      final palette = AppPalette.from(context);
      final s = S.of(context);
      return RondoIconButton(
        icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
        size: size,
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
/// accent while its panel or mode is on. [compact] is 60 high, icon 20.
class _ActionTab extends StatelessWidget {
  const _ActionTab({
    required this.icon,
    required this.label,
    this.onTap,
    this.active = false,
    this.busy = false,
    this.compact = false,
    this.progress,
  });

  final RondoIcons icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;
  final bool busy;
  final bool compact;

  /// Download progress 0–1, drawn as a ring around the icon.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final base = active ? palette.accent : palette.soft;
    final color = onTap == null && !active ? base.withValues(alpha: 0.4) : base;
    final value = progress;
    final ringed = value != null || busy;
    final iconSize = compact ? 20.0 : 22.0;
    Widget glyph = RondoIcon(icon, size: ringed ? 14 : iconSize, color: color);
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
          constraints: BoxConstraints(minHeight: compact ? 60 : 70),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: compact ? 20 : 24,
                child: OverflowBox(
                  maxWidth: 34,
                  maxHeight: 34,
                  child: Center(child: glyph),
                ),
              ),
              SizedBox(height: compact ? 3 : 4),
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

/// Thin playback progress strip isolated from [BottomPlayer] so 200ms progress
/// updates only repaint the bar instead of rebuilding the entire mini player.
class _MiniProgressLine extends ConsumerWidget {
  const _MiniProgressLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(barProgressProvider);
    final total = progress.duration.inMilliseconds;
    return RepaintBoundary(
      child: ProgressLine(
        value: total <= 0 ? 0 : progress.position.inMilliseconds / total,
      ),
    );
  }
}
