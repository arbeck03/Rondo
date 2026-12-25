import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/input_mode.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

sealed class DeskMenuEntry {
  const DeskMenuEntry();
}

/// A row. With [children] it opens a submenu instead of closing.
final class DeskMenuItem extends DeskMenuEntry {
  const DeskMenuItem({
    required this.label,
    this.icon,
    this.onSelected,
    this.checked,
    this.children,
    this.hint,
    this.danger = false,
  });

  final String label;
  final DeskIcons? icon;
  final VoidCallback? onSelected;

  /// Non-null reserves the icon column for a check mark.
  final bool? checked;
  final List<DeskMenuEntry>? children;

  /// The keys that do the same, such as "Ctrl N".
  final String? hint;
  final bool danger;
}

final class DeskMenuHeader extends DeskMenuEntry {
  const DeskMenuHeader(this.label);

  final String label;
}

final class DeskMenuDivider extends DeskMenuEntry {
  const DeskMenuDivider();
}

/// Shows a menu with its top-left corner at [position] (global), kept inside
/// the window. Arrow keys move, Enter chooses, Left and Escape go back.
Future<void> showDeskMenu(
  BuildContext context, {
  required Offset position,
  required List<DeskMenuEntry> entries,
  double width = 260,
}) async {
  final chosen = await Navigator.of(context, rootNavigator: true).push(
    _DeskMenuRoute(
      position: position,
      entries: entries,
      width: width,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    ),
  );
  chosen?.call();
}

/// The global point just under the widget of [context], for a menu opened by a
/// button.
Offset menuAnchorBelow(BuildContext context, {double gap = 4}) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset(0, box.size.height + gap));
}

/// The point under [context] at which a menu [width] wide lines up with
/// its right edge.
Offset menuAnchorBelowEnd(
  BuildContext context, {
  required double width,
  double gap = 4,
}) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(
    Offset(box.size.width - width, box.size.height + gap),
  );
}

/// Shows [builder]'s panel above [anchor] (a widget's context), its right
/// edge [endInset] past the anchor's, kept inside the window. Escape and a
/// click outside close it; focus moves into it. With [left], its left edge
/// sits there instead.
Future<void> showDeskPopover(
  BuildContext anchor, {
  required WidgetBuilder builder,
  double gap = 12,
  double endInset = 0,
  double? left,
  String? label,
}) {
  final box = anchor.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero) & box.size;
  // Inside a bar, the popover stands clear of the bar, not the button.
  final shelf =
      anchor
              .findAncestorStateOfType<_DeskPopoverShelfState>()
              ?.context
              .findRenderObject()
          as RenderBox?;
  final top = shelf == null
      ? rect.top - gap
      : shelf.localToGlobal(Offset.zero).dy - DeskPopoverShelf.gap;
  return Navigator.of(anchor, rootNavigator: true).push(
    _DeskPopoverRoute(
      right: rect.right + endInset,
      left: left,
      bottom: top,
      builder: builder,
      label: label,
      barrierLabel: MaterialLocalizations.of(
        anchor,
      ).modalBarrierDismissLabel,
    ),
  );
}

/// A bar whose buttons open popovers: they stand [gap] above its top edge,
/// as on the D-Sleep and D-PlayOn boards.
class DeskPopoverShelf extends StatefulWidget {
  const DeskPopoverShelf({required this.child, super.key});

  static const gap = 14.0;

  final Widget child;

  @override
  State<DeskPopoverShelf> createState() => _DeskPopoverShelfState();
}

class _DeskPopoverShelfState extends State<DeskPopoverShelf> {
  @override
  Widget build(BuildContext context) => widget.child;
}

class _DeskPopoverRoute extends PopupRoute<void> {
  _DeskPopoverRoute({
    required this.right,
    required this.bottom,
    required this.builder,
    required this.barrierLabel,
    this.left,
    this.label,
  });

  final double? left;
  final double right;
  final double bottom;
  final WidgetBuilder builder;
  final String? label;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => DeskMotion.quick;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 100);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => CustomSingleChildLayout(
    delegate: _AboveLayout(right: right, bottom: bottom, left: left),
    child: FadeTransition(
      opacity: animation,
      // Grows out of the button it hangs above.
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1).animate(
          CurvedAnimation(parent: animation, curve: DeskMotion.curve),
        ),
        alignment: left == null ? Alignment.bottomRight : Alignment.bottomLeft,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: label,
          child: FocusScope(autofocus: true, child: builder(context)),
        ),
      ),
    ),
  );
}

class _AboveLayout extends SingleChildLayoutDelegate {
  const _AboveLayout({required this.right, required this.bottom, this.left});

  final double? left;
  final double right;
  final double bottom;
  static const _margin = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest).deflate(
        const EdgeInsets.all(_margin),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (left ?? right - childSize.width).clamp(
      _margin,
      size.width - childSize.width - _margin,
    ),
    (bottom - childSize.height).clamp(
      _margin,
      size.height - childSize.height - _margin,
    ),
  );

  @override
  bool shouldRelayout(_AboveLayout oldDelegate) =>
      oldDelegate.right != right ||
      oldDelegate.left != left ||
      oldDelegate.bottom != bottom;
}

class _DeskMenuRoute extends PopupRoute<VoidCallback> {
  _DeskMenuRoute({
    required this.position,
    required this.entries,
    required this.width,
    required this.barrierLabel,
  });

  final Offset position;
  final List<DeskMenuEntry> entries;
  final double width;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 80);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => CustomSingleChildLayout(
    delegate: _MenuLayout(position),
    child: FadeTransition(
      opacity: animation,
      child: _MenuPanel(entries: entries, width: width),
    ),
  );
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.position);

  final Offset position;
  static const _margin = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest).deflate(
        const EdgeInsets.all(_margin),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    position.dx.clamp(_margin, size.width - childSize.width - _margin),
    position.dy.clamp(_margin, size.height - childSize.height - _margin),
  );

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      oldDelegate.position != position;
}

/// The menu surface; also used by popovers that hold menu rows.
class DeskPopoverSurface extends StatelessWidget {
  const DeskPopoverSurface({
    required this.child,
    this.width,
    this.padding = const EdgeInsets.all(8),
    this.radius = DeskRadius.menu,
    super.key,
  });

  final Widget child;
  final double? width;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: palette.elevated,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.divider),
        boxShadow: DeskShadow.floating(palette),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _MenuPanel extends StatefulWidget {
  const _MenuPanel({required this.entries, required this.width});

  final List<DeskMenuEntry> entries;
  final double width;

  @override
  State<_MenuPanel> createState() => _MenuPanelState();
}

class _MenuPanelState extends State<_MenuPanel> {
  /// The open submenu; it replaces the rows in place.
  DeskMenuItem? _submenu;

  /// The rows, for finding one by its first letters.
  final _nodes = <DeskMenuItem, FocusNode>{};
  var _typed = '';
  Timer? _forget;

  @override
  void dispose() {
    _forget?.cancel();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  /// Letters typed go to the first row that starts with them.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    final letter = event.character;
    if (event is KeyUpEvent ||
        letter == null ||
        letter.trim().isEmpty ||
        letter.codeUnitAt(0) < 32 ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    _forget?.cancel();
    _forget = Timer(const Duration(seconds: 1), () => _typed = '');
    _typed += letter.toLowerCase();
    final entries = _submenu?.children ?? widget.entries;
    for (final entry in entries) {
      if (entry is! DeskMenuItem ||
          !entry.label.toLowerCase().startsWith(_typed)) {
        continue;
      }
      final row = _nodes[entry];
      final context = row?.context;
      if (row == null || context == null) break;
      row.requestFocus();
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ),
      );
      break;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final submenu = _submenu;
    final entries = submenu?.children ?? widget.entries;
    var first = true;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            FocusManager.instance.primaryFocus?.nextFocus(),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            FocusManager.instance.primaryFocus?.previousFocus(),
        if (submenu != null)
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              setState(() => _submenu = null),
      },
      child: DeskPopoverSurface(
        width: widget.width,
        // A scope per level, so that each one focuses its first row.
        child: FocusScope(
          key: ValueKey(submenu?.label),
          onKeyEvent: _onKey,
          autofocus: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (submenu != null)
                  _row(
                    context,
                    label: submenu.label,
                    leading: DeskIcons.back,
                    autofocus: false,
                    onPressed: () => setState(() => _submenu = null),
                  ),
                for (final entry in entries)
                  switch (entry) {
                    DeskMenuHeader(:final label) => Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                      child: Text(
                        label,
                        style: DeskText.overline.copyWith(color: palette.muted),
                      ),
                    ),
                    DeskMenuDivider() => Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      color: palette.divider,
                    ),
                    DeskMenuItem() => _row(
                      context,
                      label: entry.label,
                      focusNode: _nodes.putIfAbsent(entry, FocusNode.new),
                      hint: entry.hint,
                      leading: entry.checked ?? false
                          ? DeskIcons.check
                          : entry.icon,
                      reserveLeading: entry.checked != null,
                      trailing: entry.children == null
                          ? null
                          : DeskIcons.chevronRight,
                      danger: entry.danger,
                      selected: entry.checked,
                      autofocus: () {
                        final wasFirst = first;
                        first = false;
                        return wasFirst && DeskInput.lastWasKeyboard;
                      }(),
                      onPressed: entry.children != null
                          ? () => setState(() => _submenu = entry)
                          : entry.onSelected == null
                          ? null
                          : () => Navigator.of(context).pop(entry.onSelected),
                    ),
                  },
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required String label,
    required VoidCallback? onPressed,
    required bool autofocus,
    FocusNode? focusNode,
    String? hint,
    DeskIcons? leading,
    DeskIcons? trailing,
    bool reserveLeading = false,
    bool danger = false,
    bool? selected,
  }) {
    final palette = AppPalette.from(context);
    final ink = onPressed == null
        ? palette.muted
        : danger
        ? palette.error
        : palette.text;
    return DeskPressable(
      onPressed: onPressed,
      autofocus: autofocus,
      focusNode: focusNode,
      selected: selected,
      radius: DeskRadius.item,
      builder: (context, hovered) => Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: hovered ? palette.raised : null,
          borderRadius: BorderRadius.circular(DeskRadius.item),
        ),
        child: Row(
          spacing: 12,
          children: [
            if (leading != null)
              DeskIcon(leading, size: 19, color: ink)
            else if (reserveLeading)
              const SizedBox(width: 19),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.menu.copyWith(color: ink),
              ),
            ),
            if (hint != null)
              Text(
                hint,
                style: DeskText.small.copyWith(
                  color: palette.muted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            if (trailing != null) DeskIcon(trailing, size: 15, color: ink),
          ],
        ),
      ),
    );
  }
}
