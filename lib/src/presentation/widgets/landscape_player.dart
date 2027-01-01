import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/lyrics_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/open_artist.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/about_file_sheet.dart';
import 'package:jplayer/src/presentation/widgets/clickable_widget.dart';
import 'package:jplayer/src/presentation/widgets/bottom_player.dart'
    show songMenuSubtitle;
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/keep_screen_awake.dart';
import 'package:jplayer/src/presentation/widgets/lyrics_overlay.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/presentation/widgets/now_playing_queue_view.dart';
import 'package:jplayer/src/presentation/widgets/player_controls.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

const List<DeviceOrientation> _systemOrientations = [];

bool get supportsLandscapePlayer =>
    !kIsWeb && (Platform.isAndroid || Platform.isIOS);

bool isPhoneSize(Size size) => DeviceType.fromScreenSize(size).isMobile;

final landscapePlayerCollapsedProvider = StateProvider<bool>((ref) => false);

enum _Panel { player, lyrics, queue }

/// What the controls need: shuffle, previous, play, next and repeat side by
/// side, 300 px, and a little air.
const double _minPlayerWidth = 312;

class LandscapePlayerScope extends ConsumerStatefulWidget {
  const LandscapePlayerScope({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LandscapePlayerScope> createState() =>
      _LandscapePlayerScopeState();
}

class _LandscapePlayerScopeState extends ConsumerState<LandscapePlayerScope>
    with WidgetsBindingObserver {
  List<DeviceOrientation>? _appliedOrientations;
  bool _showsPlayer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    if (!_showsPlayer) return false;
    ref.read(landscapePlayerCollapsedProvider.notifier).state = true;
    return true;
  }

  void _applyOrientations(List<DeviceOrientation> orientations) {
    if (identical(_appliedOrientations, orientations)) return;
    _appliedOrientations = orientations;
    unawaited(SystemChrome.setPreferredOrientations(orientations));
  }

  void _expandAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      ref.read(landscapePlayerCollapsedProvider.notifier).state = false;
    }
  });

  @override
  Widget build(BuildContext context) {
    if (!isPhoneSize(MediaQuery.sizeOf(context))) {
      _applyOrientations(_systemOrientations);
      _showsPlayer = false;
      return widget.child;
    }

    final hasSong = ref.watch(
      barMediaItemProvider.select((song) => song != null),
    );
    _applyOrientations(_systemOrientations);

    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final collapsed = ref.watch(landscapePlayerCollapsedProvider);
    if (collapsed && !(hasSong && isLandscape)) _expandAfterFrame();
    _showsPlayer = hasSong && isLandscape && !collapsed;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_showsPlayer) const Positioned.fill(child: LandscapePlayer()),
      ],
    );
  }
}

class LandscapePlayer extends StatelessWidget {
  const LandscapePlayer({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
    builder: (context, opacity, child) =>
        Opacity(opacity: opacity, child: child),
    child: HeroControllerScope.none(
      child: Navigator(
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) =>
              const _LandscapePlayerView(),
        ),
      ),
    ),
  );
}

class _LandscapePlayerView extends ConsumerStatefulWidget {
  const _LandscapePlayerView();

  @override
  ConsumerState<_LandscapePlayerView> createState() =>
      _LandscapePlayerViewState();
}

class _LandscapePlayerViewState extends ConsumerState<_LandscapePlayerView> {
  final _isPlaying = ValueNotifier<bool>(false);
  _Panel _panel = _Panel.player;

  @override
  void initState() {
    super.initState();
    _isPlaying.value = ref.read(barPlayingProvider);
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
  }

  @override
  void dispose() {
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      ),
    );
    _isPlaying.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      barPlayingProvider,
      (_, isPlaying) => _isPlaying.value = isPlaying,
    );
    final song = ref.watch(barMediaItemProvider);
    final palette = AppPalette.from(context);

    final lyrics = _panel == _Panel.lyrics;
    return ColoredBox(
      color: palette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          KeepScreenAwake(
            force: lyrics && ref.watch(currentSongHasLyricsProvider),
          ),
          Material(
            type: MaterialType.transparency,
            child: lyrics ? _lyricsFace(song) : _playerFace(song),
          ),
          if (lyrics)
            const Align(
              alignment: Alignment.bottomCenter,
              child: _ThinProgress(),
            ),
        ],
      ),
    );
  }

  /// The cover beside the controls or the queue (`Land`).
  Widget _playerFace(MediaItem? song) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(32, 28, 36, 28),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final cover = math
            .min(
              constraints.maxHeight,
              constraints.maxWidth - _minPlayerWidth - 36,
            )
            .clamp(0.0, 347.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _artwork(song, cover, 16)),
            const SizedBox(width: 36),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _topRow(song),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: _panel == _Panel.queue
                          ? const NowPlayingQueueView(
                              key: ValueKey(_Panel.queue),
                              padding: EdgeInsets.only(top: 8),
                            )
                          : KeyedSubtree(
                              key: const ValueKey(_Panel.player),
                              child: _controls(song),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _artwork(MediaItem? song, double size, double radius) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox.square(
      dimension: size,
      child: Image(
        key: ValueKey(song?.id),
        image: ref.watch(imageServiceProvider).artworkImage(song?.artUri),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Image.asset(Images.album, fit: BoxFit.cover),
      ),
    ),
  );

  void _showPanel(_Panel panel) =>
      setState(() => _panel = _panel == panel ? _Panel.player : panel);

  void _collapse() =>
      ref.read(landscapePlayerCollapsedProvider.notifier).state = true;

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
    return () => unawaited(() async {
      _collapse();
      await openArtistProfile(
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
        useGo: true,
      );
    }());
  }

  Future<void> _openMenu(MediaItem? shown) async {
    final song = ref.read(barSongProvider);
    if (song == null) return;
    await showContextMenuSheet(
      context,
      actions: contextMenuActions(
        context,
        ref,
        song,
        scope: ContextMenuScope.nowPlaying,
        onLike: _like,
      ),
      header: ContextMenuHeader(
        title: shown?.title ?? song.name,
        subtitle: songMenuSubtitle(shown),
        image: ref.read(imageServiceProvider).artworkImage(shown?.artUri),
      ),
    );
  }

  Future<void> _like(LibraryItem song) async {
    await ref.read(barControlsProvider).toggleFavourite(song);
  }

  /// The album, and the ways to the lyrics, the queue, the song's menu and
  /// back to the app.
  Widget _topRow(MediaItem? song) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            _panel == _Panel.queue ? s.queue : song?.album ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: RondoText.caption.copyWith(fontSize: 14, color: p.muted),
          ),
        ),
        Consumer(
          builder: (context, ref, _) => ref.watch(lyricsLookupPendingProvider)
              ? InkResponse(
                  onTap: () => _showPanel(_Panel.lyrics),
                  child: SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: WaitingRing(
                        size: 24,
                        semanticLabel: s.lookingForLyrics,
                      ),
                    ),
                  ),
                )
              : RondoIconButton(
                  icon: RondoIcons.lyrics,
                  label: s.lyrics,
                  onPressed: () => _showPanel(_Panel.lyrics),
                ),
        ),
        Semantics(
          toggled: _panel == _Panel.queue,
          child: RondoIconButton(
            icon: RondoIcons.queue,
            label: s.queue,
            color: _panel == _Panel.queue ? p.accent : p.text,
            onPressed: () => _showPanel(_Panel.queue),
          ),
        ),
        RondoIconButton(
          icon: RondoIcons.more,
          label: s.songOptions,
          onPressed: () => unawaited(_openMenu(song)),
        ),
        RondoIconButton(
          icon: RondoIcons.chevronDown,
          label: s.closePlayer,
          onPressed: _collapse,
        ),
      ],
    );
  }

  Widget _controls(MediaItem? song) {
    final p = AppPalette.from(context);
    return LayoutBuilder(
      // Spread over the height; with large text or a low screen it scrolls.
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song?.title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RondoText.heroTitle.copyWith(
                            height: 1.25,
                            color: p.text,
                          ),
                        ),
                        ClickableWidget(
                          onPressed: _artistOpener(context, song),
                          textStyle: RondoText.body.copyWith(
                            fontSize: 17,
                            height: 1.4,
                            color: p.muted,
                          ),
                          child: Text(
                            song?.artist ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (ref.watch(barSongProvider)?.octoExternal ?? false)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: NotInLibraryBadge(),
                          ),
                      ],
                    ),
                  ),
                  _likeButton(),
                ],
              ),
              PlayerSeek(
                extras: song?.extras,
                onQuality: () {
                  final current = ref.read(barSongProvider);
                  if (current != null) {
                    unawaited(showAboutFile(context, current));
                  }
                },
              ),
              PlayerTransport(playing: _isPlaying, playIcon: 52, skipIcon: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// The words over the whole screen, the song in a line under them
  /// (`LandLyrics`).
  Widget _lyricsFace(MediaItem? song) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final controls = ref.read(barControlsProvider);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(48, 28, 40, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(
            child: LyricsView(
              stage: true,
              padding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _artwork(song, 48, 10),
              const SizedBox(width: 14),
              Expanded(
                child: TitleLines(
                  title: song?.title ?? '',
                  subtitle: song?.artist,
                ),
              ),
              PlayerIconButton(
                icon: RondoIcons.previous,
                size: 30,
                tooltip: s.previousTrack,
                color: p.text,
                onTap: controls.previous,
              ),
              const SizedBox(width: 14),
              PlayPauseShape(playing: _isPlaying, size: 34, box: 48),
              const SizedBox(width: 14),
              PlayerIconButton(
                icon: RondoIcons.next,
                size: 30,
                tooltip: s.nextTrack,
                color: p.text,
                onTap: controls.next,
              ),
              const SizedBox(width: 14),
              RondoIconButton(
                icon: RondoIcons.close,
                label: s.closeLyrics,
                color: p.muted,
                onPressed: () => _showPanel(_Panel.lyrics),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _likeButton() => Consumer(
    builder: (context, ref, _) {
      final song = ref.watch(barSongProvider);
      if (song == null) return const SizedBox.shrink();
      final liked = song.userData.isFavorite;
      final palette = AppPalette.from(context);
      final s = S.of(context);
      return PlayerIconButton(
        icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
        size: 27,
        tooltip: liked ? s.removeFavourite : s.addFavourite,
        color: liked ? palette.favourite : palette.muted,
        onTap: () => ref.read(barControlsProvider).toggleFavourite(song),
      );
    },
  );
}

/// How far the song is, along the bottom edge of the lyrics.
class _ThinProgress extends ConsumerWidget {
  const _ThinProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(barProgressProvider);
    final total = progress.duration.inMilliseconds;
    return SizedBox(
      height: 3,
      width: double.infinity,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: total <= 0
            ? 0
            : (progress.position.inMilliseconds / total).clamp(0.0, 1.0),
        child: ColoredBox(color: AppPalette.from(context).text),
      ),
    );
  }
}
