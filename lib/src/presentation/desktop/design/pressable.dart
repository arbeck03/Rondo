import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Lets go of a control's keyboard focus at the next mouse click, so its ring
/// goes away and Space plays and pauses again instead of pressing it.
class FocusRelease {
  var _listening = false;

  /// Call with whether the control shows its focus ring.
  void update({required bool focused}) {
    if (focused == _listening) return;
    _listening = focused;
    final router = GestureBinding.instance.pointerRouter;
    focused ? router.addGlobalRoute(_onPointer) : dispose();
  }

  void dispose() {
    _listening = false;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
  }

  void _onPointer(PointerEvent event) {
    if (event is! PointerDownEvent) return;
    final focus = FocusManager.instance.primaryFocus;
    if (focus is! FocusScopeNode) focus?.unfocus();
  }
}

/// Every clickable desktop surface: reachable by Tab, activated with Enter or
/// Space, with a visible focus ring and an accessible name.
class DeskPressable extends StatefulWidget {
  const DeskPressable({
    required this.builder,
    required this.onPressed,
    this.label,
    this.tooltip,
    this.radius = DeskRadius.button,
    this.selected,
    this.toggled,
    this.checked,
    this.autofocus = false,
    this.focusNode,
    this.onSecondaryTap,
    super.key,
  });

  final Widget Function(BuildContext context, bool hovered) builder;

  /// Null disables the control.
  final VoidCallback? onPressed;

  /// The accessible name, when the child has no text of its own.
  final String? label;
  final String? tooltip;
  final double radius;
  final bool? selected;
  final bool? toggled;

  /// For a row that works as a checkbox.
  final bool? checked;
  final bool autofocus;
  final FocusNode? focusNode;

  /// Right click, with the global position of the pointer.
  final void Function(Offset position)? onSecondaryTap;

  @override
  State<DeskPressable> createState() => _DeskPressableState();
}

class _DeskPressableState extends State<DeskPressable> {
  var _hovered = false;
  var _focused = false;
  final _release = FocusRelease();

  @override
  void dispose() {
    if (_focused) _release.dispose();
    super.dispose();
  }

  // Local bindings, so the window-wide Space shortcut (play/pause) does not
  // take the key from a focused control.
  static const _activation = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final palette = AppPalette.from(context);

    Widget child = CustomPaint(
      foregroundPainter: _focused
          ? FocusRingPainter(color: palette.accent, radius: widget.radius)
          : null,
      child: widget.builder(context, enabled && _hovered),
    );

    child = FocusableActionDetector(
      enabled: enabled,
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      shortcuts: _activation,
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onPressed?.call(),
        ),
      },
      onShowHoverHighlight: (value) => setState(() => _hovered = value),
      onShowFocusHighlight: (value) {
        _release.update(focused: value);
        setState(() => _focused = value);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onSecondaryTapUp: widget.onSecondaryTap == null
            ? null
            : (details) => widget.onSecondaryTap!(details.globalPosition),
        child: child,
      ),
    );

    child = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      toggled: widget.toggled,
      checked: widget.checked,
      label: widget.label,
      child: child,
    );

    final tooltip = widget.tooltip;
    if (tooltip == null) return child;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      waitDuration: Themes.tooltipDelay,
      child: child,
    );
  }
}

/// The focus ring: 2 px wide and 2 px away from a control with rounded
/// corners of [radius].
class FocusRingPainter extends CustomPainter {
  const FocusRingPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(3),
      Radius.circular(radius + 3),
    ),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );

  @override
  bool shouldRepaint(FocusRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
