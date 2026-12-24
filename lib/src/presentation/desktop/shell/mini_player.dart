import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/system_host.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The mini player. The whole window becomes the player:
/// compact when short, the cover view when the window is made taller. Drag
/// anywhere to move it; the cover opens Rondo again.
class DeskMiniPlayer extends ConsumerWidget {
  const DeskMiniPlayer({super.key});

  /// Taller than this shows the cover view.
  static const coverViewFrom = 220.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final window = ref.watch(desktopWindowProvider);
    void open() => ref.read(miniPlayerProvider.notifier).state = false;
    return ColoredBox(
      color: palette.surface,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (_) => unawaited(window.startDragging()),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxHeight >= coverViewFrom
              ? _CoverView(onOpen: open)
              : _Compact(onOpen: open),
        ),
      ),
    );
  }
}

class _Compact extends ConsumerWidget {
  const _Compact({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final item = ref.watch(barMediaItemProvider);
    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 10, 0),
            child: Row(
              children: [
                _Cover(size: 60, onOpen: onOpen),
                const SizedBox(width: 12),
                Expanded(
                  child: _Titles(
                    title: item?.title ?? s.nothingPlaying,
                    artist: item?.artist,
                  ),
                ),
                const SizedBox(width: 12),
                const _Transport(),
              ],
            ),
          ),
        ),
        const Positioned(
          left: 28,
          right: 28,
          bottom: 0,
          child: _Progress(height: 3),
        ),
      ],
    );
  }
}

class _CoverView extends ConsumerWidget {
  const _CoverView({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final item = ref.watch(barMediaItemProvider);
    final song = ref.watch(barSongProvider);
    final onTop = ref.watch(desktopSettingsProvider.select((d) => d.miniOnTop));
    final favourite = song?.userData.isFavorite ?? false;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: _Cover(size: null, onOpen: onOpen, radius: 18),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 0, 0),
            child: Row(
              children: [
                Expanded(
                  child: _Titles(
                    title: item?.title ?? s.nothingPlaying,
                    artist: item?.artist,
                    large: true,
                  ),
                ),
                DeskIconButton(
                  icon: favourite ? DeskIcons.heartFilled : DeskIcons.heart,
                  label: favourite ? s.removeFavourite : s.addFavourite,
                  size: 40,
                  iconSize: 20,
                  color: favourite ? palette.favourite : palette.text,
                  toggled: favourite,
                  onPressed: song == null
                      ? null
                      : () =>
                            ref.read(barControlsProvider).toggleFavourite(song),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 12, 6, 8),
            child: _Progress(height: 5),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DeskIconButton(
                icon: DeskIcons.pin,
                label: s.keepMiniOnTop,
                size: 40,
                iconSize: 20,
                toggled: onTop,
                color: onTop ? palette.accent : palette.text,
                onPressed: () => unawaited(
                  ref
                      .read(desktopSettingsProvider.notifier)
                      .setMiniOnTop(value: !onTop),
                ),
              ),
              const _Transport(),
              DeskIconButton(
                icon: DeskIcons.expand,
                label: s.openRondo,
                size: 40,
                iconSize: 20,
                onPressed: onOpen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cover extends ConsumerWidget {
  const _Cover({required this.size, required this.onOpen, this.radius = 16});

  final double? size;
  final double radius;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(barMediaItemProvider);
    final images = ref.watch(imageServiceProvider);
    return DeskPressable(
      label: S.of(context).openRondo,
      radius: radius,
      onPressed: onOpen,
      builder: (context, _) => DeskCover(
        size: size,
        radius: radius,
        image: item == null
            ? null
            : images.artworkImageOrNull(
                item.artUri,
                size: (300 * MediaQuery.devicePixelRatioOf(context)).round(),
              ),
      ),
    );
  }
}

class _Titles extends ConsumerWidget {
  const _Titles({required this.title, this.artist, this.large = false});

  final String title;
  final String? artist;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final external = ref.watch(barSongProvider)?.octoExternal ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DeskText.body.copyWith(
            fontSize: large ? 18 : null,
            color: palette.text,
          ),
        ),
        if (artist != null && artist!.isNotEmpty)
          Text(
            artist!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (large ? DeskText.menu : DeskText.caption).copyWith(
              fontWeight: FontWeight.w400,
              height: 1.45,
              color: palette.muted,
            ),
          ),
        if (external)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: NotInLibraryBadge(fontSize: 9),
          ),
      ],
    );
  }
}

class _Progress extends ConsumerWidget {
  const _Progress({required this.height});

  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final progress = ref.watch(barProgressProvider);
    final total = progress.duration.inMilliseconds;
    final value = total == 0
        ? 0.0
        : (progress.position.inMilliseconds / total).clamp(0.0, 1.0);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: LinearProgressIndicator(
          value: value,
          minHeight: height,
          color: palette.text,
          backgroundColor: palette.dim,
        ),
      ),
    );
  }
}

class _Transport extends ConsumerWidget {
  const _Transport();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final active = ref.watch(barHasQueueProvider);
    final playing = ref.watch(barPlayingProvider);
    final controls = ref.read(barControlsProvider);
    VoidCallback? when(VoidCallback action) => active ? action : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DeskIconButton(
          icon: DeskIcons.previous,
          label: s.previousTrack,
          size: 40,
          iconSize: 24,
          onPressed: when(controls.previous),
        ),
        DeskIconButton(
          icon: playing ? DeskIcons.pause : DeskIcons.play,
          label: playing ? s.pause : s.play,
          size: 48,
          iconSize: 32,
          onPressed: when(controls.togglePlay),
        ),
        DeskIconButton(
          icon: DeskIcons.next,
          label: s.nextTrack,
          size: 40,
          iconSize: 24,
          onPressed: when(controls.next),
        ),
      ],
    );
  }
}
