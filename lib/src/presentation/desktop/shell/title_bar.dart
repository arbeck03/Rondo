import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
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
  });

  /// The bar of the windows before sign-in: no history and no search.
  const DeskTitleBar.bare({required this.window, super.key})
    : history = null,
      searchController = null,
      searchFocus = null,
      onSearch = null,
      onClear = null,
      shortcutHint = const [];

  final DesktopWindow window;
  final NavigationHistory? history;
  final TextEditingController? searchController;
  final FocusNode? searchFocus;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onClear;

  /// The keys that focus the search field, such as `['Ctrl', 'K']`.
  final List<String> shortcutHint;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final ownBar = window.style != TitleBarStyleKind.system;
    final buttons = switch (window.style) {
      TitleBarStyleKind.windows => 46.0 * 3,
      TitleBarStyleKind.linux => 24.0 * 3 + 10 * 2 + 12,
      TitleBarStyleKind.mac || TitleBarStyleKind.system => 0.0,
    };

    return Container(
      height: DeskMetrics.titleBarHeight,
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(bottom: BorderSide(color: palette.divider)),
      ),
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
          if (history case final history?)
            Positioned(
              left: DeskMetrics.sidebarWidth + 16,
              top: 6,
              child: ListenableBuilder(
                listenable: history,
                builder: (context, _) => Row(
                  spacing: 4,
                  children: [
                    DeskIconButton(
                      icon: DeskIcons.back,
                      label: s.goBack,
                      size: 32,
                      iconSize: 18,
                      background: history.canGoBack ? palette.raised : null,
                      onPressed: history.canGoBack ? history.back : null,
                    ),
                    DeskIconButton(
                      icon: DeskIcons.forward,
                      label: s.goForward,
                      size: 32,
                      iconSize: 18,
                      background: history.canGoForward ? palette.raised : null,
                      onPressed: history.canGoForward ? history.forward : null,
                    ),
                  ],
                ),
              ),
            ),
          if (searchController case final searchController?)
            Positioned(
              // Centred over the content, clear of the history buttons and the
              // window buttons.
              left: DeskMetrics.sidebarWidth,
              right: 0,
              top: 6,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: buttons > 92 ? buttons + 8 : 92,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: DeskMetrics.searchWidth,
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
              ),
            ),
          if (window.style == TitleBarStyleKind.windows)
            Positioned(
              right: 0,
              top: 0,
              child: _WindowButtons(window: window, width: 46, height: 43),
            ),
          if (window.style == TitleBarStyleKind.linux)
            Positioned(
              right: 12,
              top: 10,
              child: _WindowButtons(
                window: window,
                width: 24,
                height: 24,
                round: true,
              ),
            ),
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
    final style = DeskText.menu.copyWith(color: palette.text);
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => Container(
        height: 32,
        padding: const EdgeInsets.only(left: 12, right: 6),
        decoration: BoxDecoration(
          color: palette.raised,
          borderRadius: BorderRadius.circular(DeskRadius.button),
          border: Border.all(
            color: focusNode.hasFocus ? palette.accent : palette.raised,
            width: 1.5,
          ),
        ),
        child: child,
      ),
      child: Row(
        spacing: 10,
        children: [
          DeskIcon(DeskIcons.search, size: 16, color: palette.muted),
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
                ? Row(
                    spacing: 3,
                    children: [for (final key in hint) KeyCap(key)],
                  )
                : DeskIconButton(
                    icon: DeskIcons.close,
                    label: s.clearSearch,
                    size: 24,
                    iconSize: 13,
                    radius: 6,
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
    required this.width,
    required this.height,
    this.round = false,
  });

  final DesktopWindow window;
  final double width;
  final double height;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);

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
              : (hovered ? hoverFill(palette) : null),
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
        spacing: round ? 10 : 0,
        children: [
          button(DeskIcons.minimize, s.minimiseWindow, window.minimise),
          button(
            maximised ? DeskIcons.restore : DeskIcons.maximize,
            maximised ? s.restoreWindow : s.maximiseWindow,
            window.toggleMaximise,
          ),
          button(DeskIcons.close, s.close, window.close, closes: true),
        ],
      ),
    );
  }
}
