import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/history.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Back, forward, search and the window buttons of the platform. The whole
/// strip drags the window.
class DeskTitleBar extends StatelessWidget {
  const DeskTitleBar({
    required this.window,
    required NavigationHistory this.history,
    required TextEditingController this.searchController,
    required FocusNode this.searchFocus,
    required ValueChanged<String> this.onSearch,
    required this.shortcutHint,
    this.onClear,
    super.key,
  }) : brand = true;

  /// The bar without history and search: before sign-in, and over the
  /// full-window player, which has its own buttons in the logo's place.
  const DeskTitleBar.bare({required this.window, this.brand = true, super.key})
    : history = null,
      searchController = null,
      searchFocus = null,
      onSearch = null,
      onClear = null,
      shortcutHint = const [];

  final DesktopWindow window;

  /// Whether the logo shows.
  final bool brand;
  final NavigationHistory? history;
  final TextEditingController? searchController;
  final FocusNode? searchFocus;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onClear;

  /// The keys that focus the search field, such as `['Ctrl', 'K']`.
  final List<String> shortcutHint;

  /// Where Back and Forward start: past the sidebar's column, or past window
  /// buttons on the left when those reach further.
  static double leadFor(DesktopWindow window, double windowWidth) {
    final sidebar = DeskMetrics.sidebarFor(windowWidth);
    final rail = sidebar == DeskMetrics.railWidth;
    return math.max(rail ? sidebar + 8 : sidebar, leftButtons(window) + 8);
  }

  /// The room window buttons on the left take, traffic lights included.
  static double leftButtons(DesktopWindow window) => switch (window.style) {
    TitleBarStyleKind.mac => 76,
    TitleBarStyleKind.linux when window.buttons.left.isNotEmpty =>
      16 + _WindowButtons.roundWidth(window.buttons.left.length),
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final ownBar = window.style != TitleBarStyleKind.system;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final rail = DeskMetrics.sidebarFor(windowWidth) == DeskMetrics.railWidth;
    final left = leftButtons(window);
    final lead = leadFor(window, windowWidth);

    return Container(
      height: DeskMetrics.titleBarHeight,
      color: palette.background,
      child: Stack(
        children: [
          if (ownBar)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (_) => window.startDragging(),
                onDoubleTap: window.toggleMaximise,
              ),
            ),
          if (history == null && brand)
            Positioned(
              left: left > 0 ? left + 18 : 26,
              top: 0,
              bottom: 0,
              child: IgnorePointer(
                child: Row(
                  spacing: 10,
                  children: [
                    if (left == 0) RondoMark(size: 28, color: palette.text),
                    Text(
                      'Rondo',
                      style: DeskText.brand.copyWith(color: palette.text),
                    ),
                  ],
                ),
              ),
            ),
          if (history case final history?) ...[
            // The mark and name; window buttons on the left take the mark's
            // place. Clicks fall through to the drag area.
            if (left == 0 || !rail)
              Positioned(
                left: left > 0 ? left + 18 : (rail ? 22 : 26),
                top: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Row(
                    spacing: 10,
                    children: [
                      if (left == 0) RondoMark(size: 28, color: palette.text),
                      if (!rail)
                        Text(
                          'Rondo',
                          style: DeskText.brand.copyWith(color: palette.text),
                        ),
                    ],
                  ),
                ),
              ),
            Positioned(
              left: lead,
              top: 0,
              bottom: 0,
              child: ListenableBuilder(
                listenable: history,
                builder: (context, _) => Row(
                  spacing: 4,
                  children: [
                    DeskIconButton(
                      icon: DeskIcons.back,
                      label: s.goBack,
                      onPressed: history.canGoBack ? history.back : null,
                    ),
                    DeskIconButton(
                      icon: DeskIcons.forward,
                      label: s.goForward,
                      onPressed: history.canGoForward ? history.forward : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (searchController case final searchController?)
            Positioned(
              left: lead + DeskMetrics.searchInset,
              top: 10,
              // As wide as its panel while it is in use.
              child: ListenableBuilder(
                listenable: Listenable.merge([searchController, searchFocus]),
                builder: (context, child) => AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : DeskMotion.quick,
                  curve: Curves.easeOutCubic,
                  width: searchFocus!.hasFocus || searchController.text != ''
                      ? math.min(
                          DeskMetrics.searchDropdownWidth,
                          windowWidth - lead - DeskMetrics.searchInset - 170,
                        )
                      : rail
                      ? DeskMetrics.searchWidthNarrow
                      : DeskMetrics.searchWidth,
                  child: child,
                ),
                child: _SearchField(
                  controller: searchController,
                  focusNode: searchFocus!,
                  onSubmitted: onSearch!,
                  onClear: onClear,
                  hint: shortcutHint,
                ),
              ),
            ),
          if (window.style == TitleBarStyleKind.windows)
            Positioned(
              right: 0,
              top: 0,
              child: _WindowButtons(
                window: window,
                buttons: WindowButton.values,
              ),
            ),
          if (window.style == TitleBarStyleKind.linux) ...[
            Positioned(
              left: 16,
              top: (DeskMetrics.titleBarHeight - _WindowButtons.roundSize) / 2,
              child: _WindowButtons(
                window: window,
                buttons: window.buttons.left,
                round: true,
              ),
            ),
            Positioned(
              right: 16,
              top: (DeskMetrics.titleBarHeight - _WindowButtons.roundSize) / 2,
              child: _WindowButtons(
                window: window,
                buttons: window.buttons.right,
                round: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    required this.hint,
    this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;
  final List<String> hint;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final style = DeskText.menu.copyWith(
      fontWeight: FontWeight.w400,
      color: palette.text,
    );
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => Container(
        height: 40,
        padding: const EdgeInsets.only(left: 13, right: 7),
        decoration: BoxDecoration(
          color: palette.raised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: focusNode.hasFocus ? palette.accent : palette.raised,
            width: 2,
          ),
        ),
        child: child,
      ),
      child: Row(
        spacing: 10,
        children: [
          DeskIcon(DeskIcons.search, size: 18, color: palette.muted),
          Expanded(
            child: Semantics(
              label: s.searchPlaceholder,
              textField: true,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onSubmitted: onSubmitted,
                style: style,
                cursorColor: palette.accent,
                // Every border set, or the app theme's focused border
                // draws a second ring inside the field's own.
                decoration: InputDecoration(
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  hintText: s.searchPlaceholder,
                  hintStyle: style.copyWith(color: palette.muted),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => controller.text.isEmpty
                ? KeyCap(hint.join(' '))
                : DeskIconButton(
                    icon: DeskIcons.close,
                    label: s.clearSearch,
                    size: 28,
                    iconSize: 14,
                    color: palette.muted,
                    onPressed: () {
                      controller.clear();
                      onClear?.call();
                      focusNode.requestFocus();
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _WindowButtons extends StatelessWidget {
  const _WindowButtons({
    required this.window,
    required this.buttons,
    this.round = false,
  });

  static const roundSize = 28.0;
  static const _roundGap = 10.0;

  static double roundWidth(int count) =>
      count * roundSize + (count - 1) * _roundGap;

  final DesktopWindow window;
  final List<WindowButton> buttons;

  /// Rondo's own round buttons on Linux; else Windows' tall ones, as high as
  /// the bar.
  final bool round;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final width = round ? roundSize : 46.0;
    final height = round ? roundSize : DeskMetrics.titleBarHeight;

    Widget button(
      DeskIcons icon,
      String label,
      VoidCallback onPressed, {
      bool closes = false,
    }) => DeskPressable(
      onPressed: onPressed,
      label: label,
      radius: round ? width / 2 : 0,
      builder: (context, hovered) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: round ? BoxShape.circle : BoxShape.rectangle,
          color: hovered && closes
              ? palette.error
              : round
              ? (hovered ? palette.dim : palette.raised)
              : (hovered ? palette.raised : null),
        ),
        child: DeskIcon(
          icon,
          size: round ? 14 : 16,
          color: hovered && closes ? palette.background : palette.text,
        ),
      ),
    );

    return ValueListenableBuilder(
      valueListenable: window.maximised,
      builder: (context, maximised, _) => Row(
        spacing: round ? _roundGap : 0,
        children: [
          for (final kind in buttons)
            switch (kind) {
              WindowButton.minimise => button(
                DeskIcons.minimize,
                s.minimiseWindow,
                window.minimise,
              ),
              WindowButton.maximise => button(
                maximised ? DeskIcons.restore : DeskIcons.maximize,
                maximised ? s.restoreWindow : s.maximiseWindow,
                window.toggleMaximise,
              ),
              WindowButton.close => button(
                DeskIcons.close,
                s.close,
                window.close,
                closes: true,
              ),
            },
        ],
      ),
    );
  }
}
