import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/cover_tile.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/design/states.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// One destination of [RondoTabBar].
class RondoTab {
  const RondoTab({required this.icon, required this.label});

  final RondoIcons icon;
  final String label;
}

/// The bottom tab bar (`ice-H-Full`): 56 px tabs, 22 px icons, an accent
/// bar above the active tab, labels 11 px (700 active, 500 idle).
class RondoTabBar extends StatelessWidget {
  const RondoTabBar({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<RondoTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.background,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 0, 8, bottom),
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
      ),
    );
  }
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
    final color = active ? p.text : p.muted;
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
          height: 56,
          child: Column(
            children: [
              Container(
                width: 20,
                height: 3,
                margin: const EdgeInsets.only(bottom: 5),
                decoration: BoxDecoration(
                  color: active ? p.accent : Colors.transparent,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(3),
                  ),
                ),
              ),
              RondoIcon(tab.icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.3),
                style: RondoText.nav.copyWith(
                  color: color,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mini player above the tab bar (`ice-H-Full`): a 2 px progress line,
/// 44 px cover, title and artist, then previous, play/pause and next.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.playing,
    required this.onOpen,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
    this.cover,
    this.subtitleColor,
    this.mark,
    super.key,
  });

  final String title;

  /// The artist, or "Playing on …" while casting.
  final String subtitle;
  final Color? subtitleColor;

  /// A chip after the subtitle.
  final Widget? mark;

  /// 0–1.
  final double progress;
  final bool playing;
  final ImageProvider? cover;

  final VoidCallback onOpen;
  final VoidCallback? onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ProgressLine(value: progress),
          Semantics(
            button: true,
            label: s.openPlayer,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 9, 8, 9),
                child: Row(
                  children: [
                    CoverArt(size: 44, image: cover),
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
                            style: RondoText.rowTitleStrong.copyWith(
                              fontSize: 14,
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
                                    height: 1.35,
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
                    const SizedBox(width: 12),
                    _Square(
                      tooltip: s.previousTrack,
                      icon: RondoIcons.previous,
                      size: 22,
                      color: p.text,
                      onTap: onPrevious,
                    ),
                    _Square(
                      tooltip: playing ? s.pause : s.play,
                      icon: playing ? RondoIcons.pause : RondoIcons.play,
                      size: 24,
                      color: p.text,
                      onTap: onPlayPause,
                    ),
                    _Square(
                      tooltip: s.nextTrack,
                      icon: RondoIcons.next,
                      size: 22,
                      color: p.text,
                      onTap: onNext,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A 44 px icon button of the design.
class _Square extends StatelessWidget {
  const _Square({
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.color,
    this.onTap,
  });

  final String tooltip;
  final RondoIcons icon;
  final double size;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: tooltip,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    icon: RondoIcon(
      icon,
      size: size,
      color: onTap == null ? color.withValues(alpha: 0.4) : color,
    ),
  );
}
