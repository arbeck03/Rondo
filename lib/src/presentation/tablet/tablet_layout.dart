import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The tablet landscape layout (`TabletHome`, `TabletNow`): the places on the
/// left, the player bar floating below everything, and two-pane pages.
/// Phones, and tablets held upright, keep the phone layout.
abstract final class TabletLayout {
  /// Width of the places with their names beside the icons, and of the
  /// narrow kind with the names below, for smaller tablets.
  static const double railWidth = 216;
  static const double narrowRailWidth = 96;

  /// Height of the player bar, without its margins.
  static const double playerBarHeight = 84;

  /// Width of the queue next to a page, its margins included.
  static const double queueWidth = 344;

  /// Width of the left pane of a two-pane page (cover, title, actions), its
  /// divider included.
  static const double sidePaneWidth = 381;

  /// Padding of a page's content from the places.
  static const double edge = 20;

  /// A tablet in landscape: both sides at least 600 dp and wider than tall.
  static bool of(BuildContext context) => matches(MediaQuery.sizeOf(context));

  static bool matches(Size size) =>
      size.shortestSide >= 600 && size.width > size.height;

  /// Whether the names of the places fit beside their icons.
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1120;

  /// Whether a page keeps enough room with the queue next to it.
  static bool queueFits(BuildContext context) =>
      MediaQuery.sizeOf(context).width -
          (isWide(context) ? railWidth : narrowRailWidth) -
          queueWidth >=
      640;
}

/// One destination of [TabletNavRail].
class TabletRailItem {
  const TabletRailItem({required this.icon, required this.label});

  final RondoIcons icon;
  final String label;
}

/// The places (`TabletHome`): the mark, the places with their names, and
/// [footer] at the bottom. Small tablets get the icons with the names below.
class TabletNavRail extends StatelessWidget {
  const TabletNavRail({
    required this.items,
    required this.selected,
    required this.onSelected,
    this.footer,
    super.key,
  });

  final List<TabletRailItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  /// The server in use, on wide tablets.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final padding = MediaQuery.paddingOf(context);
    final wide = TabletLayout.isWide(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        width:
            (wide ? TabletLayout.railWidth : TabletLayout.narrowRailWidth) +
            padding.left,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            padding.left + (wide ? 24 : 8),
            padding.top + (wide ? 40 : 24),
            wide ? 16 : 8,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (wide)
                        Padding(
                          padding: const EdgeInsets.only(left: 12, bottom: 26),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: RondoMark(size: 40, color: p.text),
                          ),
                        ),
                      for (final (i, item) in items.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: _RailButton(
                            item: item,
                            active: i == selected,
                            wide: wide,
                            onTap: () => onSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (wide) ?footer,
            ],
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
    required this.wide,
    required this.onTap,
  });

  final TabletRailItem item;
  final bool active;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final color = active ? p.text : p.muted;
    final icon = RondoIcon(item.icon, size: 23, color: color);
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: active ? p.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: wide ? 52 : 64),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 14 : 2,
                vertical: 6,
              ),
              child: wide
                  ? Row(
                      spacing: 14,
                      children: [
                        icon,
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: RondoText.rowTitle.copyWith(
                              fontSize: 16,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        icon,
                        Text(
                          item.label,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: RondoText.caption.copyWith(
                            fontSize: 12,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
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
