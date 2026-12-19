import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The tablet landscape layout (design "Rondo — tablet landscape layout",
/// boards in `design/tablet/`): a navigation rail on the left, a player bar
/// along the bottom, and two-pane pages. Phones, and tablets held upright,
/// keep the phone layout.
abstract final class TabletLayout {
  /// Width of the navigation rail.
  static const double railWidth = 96;

  /// Height of the player bar.
  static const double playerBarHeight = 88;

  /// Width of the left pane of a two-pane page (cover, title, actions), its
  /// divider included (1280 − 96 rail − 803 content on the design boards).
  static const double sidePaneWidth = 381;

  /// Padding of a page's content from the rail.
  static const double edge = 40;

  /// Width of a cover card in the rows of Home, Browse and Search.
  static const double cardWidth = 160;

  /// A tablet in landscape: both sides at least 600 dp and wider than tall.
  static bool of(BuildContext context) => matches(MediaQuery.sizeOf(context));

  static bool matches(Size size) =>
      size.shortestSide >= 600 && size.width > size.height;
}

/// One destination of [TabletNavRail].
class TabletRailItem {
  const TabletRailItem({required this.icon, required this.label});

  final RondoIcons icon;
  final String label;
}

/// The navigation rail (`NavRail.dc.html`): 96 px wide, 80×64 buttons, the
/// active one with a 56×32 pill behind an accent icon and a bold label.
class TabletNavRail extends StatelessWidget {
  const TabletNavRail({
    required this.items,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<TabletRailItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final padding = MediaQuery.paddingOf(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.background,
          border: Border(right: BorderSide(color: p.divider)),
        ),
        child: SizedBox(
          width: TabletLayout.railWidth + padding.left,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              padding.left,
              40 + padding.top,
              0,
              24,
            ),
            child: Column(
              children: [
                for (final (i, item) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _RailButton(
                    item: item,
                    active: i == selected,
                    onTap: () => onSelected(i),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final TabletRailItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: SizedBox(
          width: 80,
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 56,
                height: 32,
                decoration: BoxDecoration(
                  color: active ? p.raised : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: RondoIcon(
                  item.icon,
                  size: 22,
                  color: active ? p.accent : p.muted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? p.text : p.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A two-pane page (`Album`, `Playlist`, `Artist`, `Downloads`, `Settings`
/// boards): a fixed left pane, a 1 px divider inset 24 px from the top, and
/// the content on the right. Each pane scrolls on its own.
class TabletTwoPane extends StatelessWidget {
  const TabletTwoPane({
    required this.side,
    required this.content,
    this.sideWidth = TabletLayout.sidePaneWidth,
    super.key,
  });

  final Widget side;
  final Widget content;
  final double sideWidth;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final top = MediaQuery.paddingOf(context).top;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: sideWidth - 1, child: side),
        Padding(
          padding: EdgeInsets.only(top: 24 + top),
          child: SizedBox(width: 1, child: ColoredBox(color: p.divider)),
        ),
        Expanded(child: content),
      ],
    );
  }
}

/// The back and options row at the top of a two-pane page's left pane
/// (48 px buttons, 24 px from the top on the boards).
class TabletPaneTopBar extends StatelessWidget {
  const TabletPaneTopBar({
    this.onBack,
    this.trailing = const [],
    super.key,
  });

  final VoidCallback? onBack;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              padding: EdgeInsets.zero,
              icon: RondoIcon(RondoIcons.back, size: 22, color: p.text),
            ),
          const Spacer(),
          ...trailing,
        ],
      ),
    );
  }
}
