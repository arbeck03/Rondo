import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/design/cover_tile.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/design/states.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The measures of the bar (`design/v2`, "Sizes and colours").
abstract final class RondoBarMetrics {
  static const double sideMargin = 12;
  static const double bottomMargin = 22;
  static const double radius = 26;
  static const double miniHeight = 64;
  static const double tabsHeight = 58;

  /// Space between the end of a list and the bar.
  static const double listGap = 34;

  /// The bar's distance from the bottom edge: its margin, or the system's
  /// navigation bar when that is taller.
  static double bottomOf(BuildContext context) =>
      max(bottomMargin, MediaQuery.viewPaddingOf(context).bottom);
}

/// How much of the screen's bottom the bar covers right now (0 without a
/// bar). Notices sit right above it.
final ValueNotifier<double> rondoBarExtent = ValueNotifier(0);

/// The bottom padding a page's list needs to scroll clear of the bar.
double barInset(
  BuildContext context, {
  double gap = RondoBarMetrics.listGap,
}) => MediaQuery.paddingOf(context).bottom + gap;

/// The last sliver of a page: room for the bar.
class SliverBarInset extends StatelessWidget {
  const SliverBarInset({this.gap = RondoBarMetrics.listGap, super.key});

  final double gap;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(height: barInset(context, gap: gap)),
  );
}

/// One destination of [RondoTabs].
class RondoTab {
  const RondoTab({required this.icon, required this.label});

  final RondoIcons icon;
  final String label;
}

/// The bar: one rounded block above the bottom edge, with the mini player
/// ([player]) on top of the tabs while something plays.
class RondoBar extends StatelessWidget {
  const RondoBar({required this.tabs, this.player, super.key});

  final Widget tabs;
  final Widget? player;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final sides = MediaQuery.viewPaddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        RondoBarMetrics.sideMargin + sides.left,
        0,
        RondoBarMetrics.sideMargin + sides.right,
        RondoBarMetrics.bottomOf(context),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Material(
            color: p.surface,
            borderRadius: BorderRadius.circular(RondoBarMetrics.radius),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [?player, tabs],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades the page out behind the bar: from clear to the background over the
/// first third.
class RondoBarFade extends StatelessWidget {
  const RondoBarFade({super.key});

  /// How far the fade reaches above the bar.
  static const double above = 44;

  @override
  Widget build(BuildContext context) {
    final background = AppPalette.from(context).background;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.32],
            colors: [background.withValues(alpha: 0), background],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// The three tabs of the bar: icon and label side by side, 58 px high.
class RondoTabs extends StatelessWidget {
  const RondoTabs({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<RondoTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: RondoBarMetrics.tabsHeight,
    child: Row(
      children: [
        for (final (i, tab) in tabs.indexed)
          Expanded(
            child: _TabButton(
              tab: tab,
              active: i == selected,
              onTap: () => onSelected(i),
            ),
          ),
      ],
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  final RondoTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final color = active ? p.text : p.placeholder;
    return Semantics(
      button: true,
      selected: active,
      label: tab.label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: SizedBox(
          height: RondoBarMetrics.tabsHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RondoIcon(
                    tab.icon,
                    size: 21,
                    stroke: active ? 2 : 1.8,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    tab.label,
                    maxLines: 1,
                    style: RondoText.chip.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The mini player on top of the bar: cover, title and artist, pause and
/// next, with the song's progress as a thin line under it.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    required this.title,
    required this.subtitle,
    required this.playing,
    required this.onOpen,
    required this.onPlayPause,
    required this.onNext,
    this.progress = 0,
    this.progressLine,
    this.cover,
    this.subtitleColor,
    this.mark,
    super.key,
  });

  final String title;

  /// The artist, or the speaker while playing somewhere else.
  final String subtitle;
  final Color? subtitleColor;

  /// A chip after the subtitle.
  final Widget? mark;

  /// 0–1, used when [progressLine] is null.
  final double progress;

  /// Optional self-updating progress widget so ticking playback does not
  /// rebuild the entire mini player.
  final Widget? progressLine;
  final bool playing;
  final ImageProvider? cover;

  final VoidCallback onOpen;
  final VoidCallback onPlayPause;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: s.openPlayer,
          child: InkWell(
            onTap: onOpen,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: RondoBarMetrics.miniHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                child: Row(
                  children: [
                    CoverArt(size: 44, image: cover, radius: 10),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RondoText.tileTitle.copyWith(
                              color: p.text,
                              height: 1.35,
                            ),
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: RondoText.caption.copyWith(
                                    color: subtitleColor ?? p.muted,
                                  ),
                                ),
                              ),
                              if (mark != null) ...[
                                const SizedBox(width: 6),
                                mark!,
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    RondoIconButton(
                      icon: playing ? RondoIcons.pause : RondoIcons.play,
                      label: playing ? s.pause : s.play,
                      onPressed: onPlayPause,
                    ),
                    RondoIconButton(
                      icon: RondoIcons.next,
                      label: s.nextTrack,
                      stroke: 2,
                      onPressed: onNext,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        progressLine ?? ProgressLine(value: progress),
      ],
    );
  }
}
