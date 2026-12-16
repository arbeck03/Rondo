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

/// `D-SystemExtras`' mini player. The whole window becomes the player:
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
      color: palette.background,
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
    final palette = AppPalette.from(context);
    final item = ref.watch(barMediaItemProvider);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        spacing: 12,
        children: [
          _Cover(size: 60, onOpen: onOpen),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Titles(
                  title: item?.title ?? s.nothingPlaying,
                  artist: item?.artist,
                ),
                const SizedBox(height: 8),
                const _Progress(),
              ],
            ),
          ),
          const _Transport(playSize: 40),
          DeskIconButton(
            icon: DeskIcons.expand,
            label: s.openRondo,
            size: 30,
            iconSize: 16,
            color: palette.muted,
            onPressed: onOpen,
          ),
        ],
      ),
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
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DeskIconButton(
                icon: DeskIcons.close,
                label: s.openRondo,
                size: 28,
                iconSize: 14,
                color: palette.muted,
                onPressed: onOpen,
              ),
              const Spacer(),
              DeskIconButton(
                icon: DeskIcons.pin,
                label: s.keepMiniOnTop,
                size: 28,
                iconSize: 14,
                toggled: onTop,
                color: onTop ? palette.accent : palette.muted,
                background: onTop ? palette.raised : null,
                onPressed: () => unawaited(
                  ref
                      .read(desktopSettingsProvider.notifier)
                      .setMiniOnTop(value: !onTop),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: _Cover(size: null, onOpen: onOpen, radius: 16),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _Titles(
            title: item?.title ?? s.nothingPlaying,
            artist: item?.artist,
            large: true,
          ),
          const SizedBox(height: 12),
          const _Progress(),
          const SizedBox(height: 10),
          Row(
            children: [
              DeskIconButton(
                icon: favourite ? DeskIcons.heartFilled : DeskIcons.heart,
                label: favourite ? s.removeFavourite : s.addFavourite,
                size: 32,
                iconSize: 18,
                color: favourite ? palette.favourite : palette.text,
                toggled: favourite,
                onPressed: song == null
                    ? null
                    : () => ref.read(barControlsProvider).toggleFavourite(song),
              ),
              const Expanded(
                child: Center(child: _Transport(playSize: 46)),
              ),
              DeskIconButton(
                icon: DeskIcons.queue,
                label: s.openRondo,
                size: 32,
                iconSize: 18,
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
  const _Cover({required this.size, required this.onOpen, this.radius = 10});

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
          style: (large ? DeskText.emptyTitle : DeskText.bodyStrong).copyWith(
            color: palette.text,
          ),
        ),
        if (artist != null && artist!.isNotEmpty)
          Text(
            artist!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (large ? DeskText.menu : DeskText.caption).copyWith(
              fontWeight: FontWeight.w500,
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
  const _Progress();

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
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 3,
          color: palette.accent,
          backgroundColor: palette.raised,
        ),
      ),
    );
  }
}

class _Transport extends ConsumerWidget {
  const _Transport({required this.playSize});

  final double playSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final active = ref.watch(barHasQueueProvider);
    final playing = ref.watch(barPlayingProvider);
    final controls = ref.read(barControlsProvider);
    VoidCallback? when(VoidCallback action) => active ? action : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        DeskIconButton(
          icon: DeskIcons.previous,
          label: s.previousTrack,
          size: 32,
          iconSize: 16,
          onPressed: when(controls.previous),
        ),
        DeskIconButton(
          icon: playing ? DeskIcons.pause : DeskIcons.play,
          label: playing ? s.pause : s.play,
          size: playSize,
          iconSize: 18,
          color: palette.background,
          background: active ? palette.text : palette.raised,
          onPressed: when(controls.togglePlay),
        ),
        DeskIconButton(
          icon: DeskIcons.next,
          label: s.nextTrack,
          size: 32,
          iconSize: 16,
          onPressed: when(controls.next),
        ),
      ],
    );
  }
}
