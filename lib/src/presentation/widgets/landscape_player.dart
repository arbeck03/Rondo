import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/providers/lyrics_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/keep_screen_awake.dart';
import 'package:jplayer/src/presentation/widgets/lyrics_overlay.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/presentation/widgets/now_playing_queue_view.dart';
import 'package:jplayer/src/presentation/widgets/player_controls.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio_background/just_audio_background.dart';

const List<DeviceOrientation> _systemOrientations = [];

bool get supportsLandscapePlayer => !kIsWeb && Platform.isAndroid;

bool isPhoneSize(Size size) => DeviceType.fromScreenSize(size).isMobile;

final landscapePlayerCollapsedProvider = StateProvider<bool>((ref) => false);

enum _Panel { player, lyrics, queue }

/// Transport row (264 px: shuffle and repeat get 48 px tap targets) plus
/// the player column's side padding.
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

    // ice-N-Landscape: the cover centred in a square column as tall as the
    // screen, the player on the right.
    return ColoredBox(
      color: palette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          KeepScreenAwake(
            force:
                _panel == _Panel.lyrics &&
                ref.watch(currentSongHasLyricsProvider),
          ),
          Material(
            type: MaterialType.transparency,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // A square column as tall as the screen (390 px on an
                  // 844 x 390 phone, 300 px cover), narrowed so the player
                  // keeps the 312 px its transport row needs.
                  final side = min(
                    constraints.maxHeight,
                    constraints.maxWidth - _minPlayerWidth,
                  ).clamp(0.0, double.infinity);
                  final cover = min(
                    constraints.maxHeight * 0.77,
                    side - 32,
                  ).clamp(0.0, double.infinity);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: side,
                        child: Center(child: _artwork(song, cover)),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 16, 40, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _panelButtons(),
                              Expanded(child: _body(song)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _artwork(MediaItem? song, double size) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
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

  Widget _body(MediaItem? song) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 200),
    child: switch (_panel) {
      _Panel.player => KeyedSubtree(
        key: const ValueKey(_Panel.player),
        child: _nowPlayingFace(song),
      ),
      _Panel.lyrics => LyricsView(
        key: const ValueKey(_Panel.lyrics),
        padding: const EdgeInsets.symmetric(vertical: 8),
        color: AppPalette.from(context).text,
      ),
      _Panel.queue => const NowPlayingQueueView(
        key: ValueKey(_Panel.queue),
        padding: EdgeInsets.symmetric(vertical: 8),
      ),
    },
  );

  Widget _nowPlayingFace(MediaItem? song) {
    final palette = AppPalette.from(context);
    final subtitle = [
      song?.artist,
      song?.album,
    ].whereType<String>().where((part) => part.isNotEmpty).join(' · ');
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Text(
            song?.title ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.45,
              color: palette.text,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.45,
              color: palette.muted,
            ),
          ),
          Consumer(
            builder: (context, ref, _) =>
                ref.watch(barSongProvider)?.octoExternal ?? false
                ? const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: NotInLibraryBadge(),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          PlayerSeek(extras: song?.extras),
          const SizedBox(height: 12),
          PlayerTransport(
            playing: _isPlaying,
            playSize: 64,
            playRadius: 22,
            skipBox: 52,
          ),
          const SizedBox(height: 12),
          Center(child: _likeButton()),
        ],
      ),
    );
  }

  Widget _panelButtons() {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    Color toggle(_Panel panel) =>
        _panel == panel ? palette.accent : palette.muted;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Consumer(
          builder: (context, ref, _) {
            final hasLyrics = ref.watch(currentSongHasLyricsProvider);
            final isLookingUp = ref.watch(lyricsLookupPendingProvider);
            final button = PlayerIconButton(
              icon: RondoIcons.lyrics,
              tooltip: switch ((hasLyrics, isLookingUp)) {
                (true, _) => s.lyrics,
                (false, true) => s.lookingForLyrics,
                (false, false) => s.noLyrics,
              },
              color: toggle(_Panel.lyrics),
              onTap: hasLyrics || _panel == _Panel.lyrics
                  ? () => _showPanel(_Panel.lyrics)
                  : null,
            );
            return Semantics(
              toggled: _panel == _Panel.lyrics,
              child: isLookingUp ? LyricsLookupIndicator(icon: button) : button,
            );
          },
        ),
        PlayerIconButton(
          icon: RondoIcons.chevronDown,
          size: 24,
          tooltip: s.closePlayer,
          color: palette.text,
          onTap: () =>
              ref.read(landscapePlayerCollapsedProvider.notifier).state = true,
        ),
        Semantics(
          toggled: _panel == _Panel.queue,
          child: PlayerIconButton(
            icon: RondoIcons.queue,
            tooltip: s.queue,
            color: toggle(_Panel.queue),
            onTap: () => _showPanel(_Panel.queue),
          ),
        ),
      ],
    );
  }

  Widget _likeButton() => Consumer(
    builder: (context, ref, _) {
      final song = ref.watch(barSongProvider);
      if (song == null) return const SizedBox.shrink();
      final isOffline = ref.watch(isOfflineProvider);
      final liked = song.userData.isFavorite;
      final palette = AppPalette.from(context);
      final s = S.of(context);
      return PlayerIconButton(
        icon: liked ? RondoIcons.heartFilled : RondoIcons.heart,
        tooltip: liked ? s.removeFavourite : s.addFavourite,
        color: liked ? palette.favourite : palette.muted,
        onTap: isOffline
            ? null
            : () => ref.read(barControlsProvider).toggleFavourite(song),
      );
    },
  );
}
