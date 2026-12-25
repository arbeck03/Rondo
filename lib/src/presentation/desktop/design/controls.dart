import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The wash drawn over a control under the pointer.
Color hoverFill(AppPalette palette) => palette.text.withValues(alpha: 0.06);

/// A control that can't be used now: quieter than a second line, but still
/// there to see.
Color disabledInk(AppPalette palette) => palette.muted.withValues(alpha: 0.6);

/// A round or rounded icon-only button. [label] is its accessible name and
/// tooltip.
class DeskIconButton extends StatelessWidget {
  const DeskIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 36,
    this.iconSize = 20,
    this.radius,
    this.color,
    this.background,
    this.toggled,
    super.key,
  });

  final DeskIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final double? radius;
  final Color? color;
  final Color? background;
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final radius = this.radius ?? size / 2;
    final foreground = color ?? palette.text;
    return DeskPressable(
      onPressed: onPressed,
      label: label,
      tooltip: label,
      radius: radius,
      toggled: toggled,
      builder: (context, hovered) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: !hovered
              ? background
              : background == null
              ? palette.raised
              : Color.alphaBlend(hoverFill(palette), background!),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            DeskIcon(
              icon,
              size: iconSize,
              color: onPressed == null ? disabledInk(palette) : foreground,
            ),
            if ((toggled ?? false) &&
                icon != DeskIcons.heartFilled &&
                accentLooksLikeText(palette))
              Positioned(
                bottom: -6,
                child: Container(
                  key: onDotKey,
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: foreground,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The dot under a button that is on, where the colour can't say so.
  static const onDotKey = Key('desk-on-dot');
}

/// Whether the scheme's accent is too close to its text (Black & Bone) for
/// colour alone to show that something is on.
bool accentLooksLikeText(AppPalette palette) {
  final (a, b) = (palette.accent, palette.text);
  return (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs() < 0.3;
}

/// [neutral] is the quiet button, [primary] the one main button of a page or
/// dialog, [danger] an outline in the error colour.
enum PillStyle { neutral, primary, danger, ghost }

/// A fully rounded button with a label and an optional icon.
class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = PillStyle.neutral,
    this.height = 36,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final DeskIcons? icon;
  final PillStyle style;
  final double height;

  /// Fill the width it is given.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final (fill, ink) = switch (style) {
      PillStyle.neutral => (palette.raised, palette.text),
      PillStyle.primary => (palette.text, palette.background),
      PillStyle.danger => (Colors.transparent, palette.error),
      PillStyle.ghost => (Colors.transparent, palette.text),
    };
    final enabled = onPressed != null;
    return DeskPressable(
      onPressed: onPressed,
      radius: height / 2,
      builder: (context, hovered) => Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(
            horizontal: height >= 44
                ? 20
                : height >= 40
                ? 18
                : 16,
          ),
          decoration: BoxDecoration(
            color: hovered
                ? Color.alphaBlend(
                    style == PillStyle.primary
                        ? palette.background.withValues(alpha: 0.12)
                        : hoverFill(palette),
                    fill,
                  )
                : fill,
            border: style == PillStyle.danger
                ? Border.all(
                    color: palette.error.withValues(alpha: 0.4),
                    width: 1.5,
                  )
                : null,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              if (icon != null) DeskIcon(icon!, size: 18, color: ink),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.button.copyWith(
                    color: ink,
                    fontSize: height >= 44 ? 15 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A filter chip. [pressed] draws it as on.
class DeskChip extends StatelessWidget {
  const DeskChip({
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.pressed = false,
    this.height = 36,
    super.key,
  });

  /// 36 on a page, 34 in menus and panels.
  final double height;
  final String label;
  final VoidCallback? onPressed;
  final DeskIcons? icon;

  /// An icon after the label, such as a chevron for a chip that opens a menu.
  final DeskIcons? trailing;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final fill = pressed ? palette.text : palette.raised;
    final ink = pressed ? palette.background : palette.text;
    return DeskPressable(
      onPressed: onPressed,
      radius: height / 2,
      toggled: pressed,
      builder: (context, hovered) => Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: height >= 36 ? 16 : 15),
        decoration: BoxDecoration(
          color: hovered && !pressed
              ? Color.alphaBlend(hoverFill(palette), fill)
              : fill,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (icon != null) DeskIcon(icon!, size: 17, color: ink),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.chip.copyWith(color: ink),
              ),
            ),
            if (trailing != null) DeskIcon(trailing!, size: 14, color: ink),
          ],
        ),
      ),
    );
  }
}

/// A rectangular field that opens a list, such as "All genres".
class DeskSelect extends StatelessWidget {
  const DeskSelect({
    required this.label,
    required this.onPressed,
    this.width,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      radius: 14,
      builder: (context, hovered) => Container(
        height: 40,
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: hovered
              ? Color.alphaBlend(hoverFill(palette), palette.raised)
              : palette.raised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: width == null ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.chip.copyWith(color: palette.text),
              ),
            ),
            DeskIcon(DeskIcons.chevronDown, size: 15, color: palette.text),
          ],
        ),
      ),
    );
  }
}

class DeskSwitch extends StatelessWidget {
  const DeskSwitch({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      label: label,
      toggled: value,
      radius: 13,
      builder: (context, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(4),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? palette.accent : palette.dim,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: value ? palette.onAccent : palette.text,
          ),
        ),
      ),
    );
  }
}

/// Choices as separate pills, the chosen one white.
class DeskChips<T> extends StatelessWidget {
  const DeskChips({
    required this.options,
    required this.value,
    required this.onChanged,
    this.height = 36,
    super.key,
  });

  final double height;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(:key, value: label) in options.entries)
          DeskPressable(
            onPressed: () => onChanged(key),
            selected: key == value,
            radius: height / 2,
            builder: (context, hovered) => Container(
              height: height,
              padding: EdgeInsets.symmetric(horizontal: height / 2 - 2),
              decoration: BoxDecoration(
                color: key == value
                    ? palette.text
                    : hovered
                    ? Color.alphaBlend(hoverFill(palette), palette.raised)
                    : palette.raised,
                borderRadius: BorderRadius.circular(height / 2),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: DeskText.menu.copyWith(
                    color: key == value ? palette.background : palette.text,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Two to four exclusive choices in one pill.
class DeskSegmented<T> extends StatelessWidget {
  const DeskSegmented({
    required this.segments,
    required this.value,
    required this.onChanged,
    this.expand = false,
    this.wrap = false,
    this.height = 34,
    super.key,
  });

  final Map<T, String> segments;
  final T value;
  final ValueChanged<T> onChanged;

  /// Share the available width equally.
  final bool expand;

  /// Flow onto more lines when the choices don't fit one.
  final bool wrap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(height / 2 + 3),
      ),
      child: _layout(
        children: [
          for (final MapEntry(:key, value: label) in segments.entries)
            _wrap(
              DeskPressable(
                onPressed: () => onChanged(key),
                selected: key == value,
                radius: height / 2,
                builder: (context, hovered) => Container(
                  height: height,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: key == value
                        ? palette.text
                        : hovered
                        ? hoverFill(palette)
                        : null,
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: DeskText.chip.copyWith(
                        color: key == value ? palette.background : palette.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _layout({required List<Widget> children}) => wrap
      ? Wrap(spacing: 2, runSpacing: 2, children: children)
      : Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          spacing: 2,
          children: children,
        );

  Widget _wrap(Widget child) => expand ? Expanded(child: child) : child;
}

/// A plain text button in the muted colour, with room for an icon before and
/// after it: the sort of a list, "All genres", "See more".
class QuietButton extends StatelessWidget {
  const QuietButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.tooltip,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final DeskIcons? icon;
  final DeskIcons? trailing;

  /// Says more than [label], and names the button when given.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      label: tooltip,
      tooltip: tooltip,
      radius: 10,
      builder: (context, hovered) {
        final ink = onPressed == null
            ? disabledInk(palette)
            : hovered
            ? palette.text
            : palette.muted;
        return SizedBox(
          height: 36,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (icon != null) DeskIcon(icon!, size: 18, color: ink),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.chip.copyWith(color: ink),
                ),
              ),
              if (trailing != null) DeskIcon(trailing!, size: 15, color: ink),
            ],
          ),
        );
      },
    );
  }
}

/// Exclusive choices drawn as icons, such as covers or rows.
class DeskIconSegmented<T> extends StatelessWidget {
  const DeskIconSegmented({
    required this.segments,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, (DeskIcons, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final MapEntry(:key, value: (icon, label)) in segments.entries)
            DeskPressable(
              onPressed: () => onChanged(key),
              selected: key == value,
              label: label,
              tooltip: label,
              builder: (context, hovered) => Container(
                width: 40,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: key == value
                      ? palette.text
                      : hovered
                      ? hoverFill(palette)
                      : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DeskIcon(
                  icon,
                  size: 17,
                  color: key == value ? palette.background : palette.text,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A thin track with a knob: the seek and volume bars. Arrow keys step it.
class DeskSlider extends StatefulWidget {
  const DeskSlider({
    required this.value,
    required this.label,
    required this.onChanged,
    this.onChangeEnd,
    this.color,
    this.knob = 12,
    this.showKnob = false,
    this.track = 5,
    this.trackColor,
    this.step = 0.05,
    this.semanticValue,
    super.key,
  });

  /// From 0 to 1.
  final double value;
  final String label;

  /// Null draws an inactive track.
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final Color? color;
  final double knob;

  /// Always; otherwise with the pointer or the focus.
  final bool showKnob;

  /// The bar's thickness, and its colour behind the filled part.
  final double track;
  final Color? trackColor;
  final double step;
  final String Function(double value)? semanticValue;

  @override
  State<DeskSlider> createState() => _DeskSliderState();
}

class _DeskSliderState extends State<DeskSlider> {
  double? _dragging;
  var _focused = false;
  final _release = FocusRelease();
  var _hovered = false;

  void _set(double value, {bool end = false}) {
    final clamped = value.clamp(0.0, 1.0);
    widget.onChanged?.call(clamped);
    if (end) widget.onChangeEnd?.call(clamped);
  }

  @override
  void dispose() {
    if (_focused) _release.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final enabled = widget.onChanged != null;
    final value = (_dragging ?? widget.value).clamp(0.0, 1.0);
    final color = widget.color ?? palette.text;
    final knob = widget.knob;
    final describe =
        widget.semanticValue ?? (double v) => '${(v * 100).round()}%';

    return Semantics(
      slider: true,
      enabled: enabled,
      label: widget.label,
      value: describe(value),
      increasedValue: describe((value + widget.step).clamp(0.0, 1.0)),
      decreasedValue: describe((value - widget.step).clamp(0.0, 1.0)),
      onIncrease: enabled ? () => _set(value + widget.step, end: true) : null,
      onDecrease: enabled ? () => _set(value - widget.step, end: true) : null,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
        },
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) => _set(
              widget.value + intent.direction * widget.step,
              end: true,
            ),
          ),
        },
        onShowFocusHighlight: (value) {
          _release.update(focused: value);
          setState(() => _focused = value);
        },
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            double at(Offset p) => (p.dx / width).clamp(0.0, 1.0);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: enabled
                  ? (d) => _set(at(d.localPosition), end: true)
                  : null,
              onHorizontalDragStart: enabled
                  ? (d) => setState(() => _dragging = at(d.localPosition))
                  : null,
              onHorizontalDragUpdate: enabled
                  ? (d) {
                      setState(() => _dragging = at(d.localPosition));
                      _set(_dragging!);
                    }
                  : null,
              onHorizontalDragEnd: enabled
                  ? (_) {
                      final end = _dragging;
                      setState(() => _dragging = null);
                      if (end != null) _set(end, end: true);
                    }
                  : null,
              child: SizedBox(
                height: 16,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: widget.track,
                      decoration: BoxDecoration(
                        color: widget.trackColor ?? palette.dim,
                        borderRadius: BorderRadius.circular(widget.track / 2),
                      ),
                    ),
                    Container(
                      height: widget.track,
                      width: width * value,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(widget.track / 2),
                      ),
                    ),
                    // The boards draw plain bars: the knob comes with the
                    // pointer, the keyboard or a drag.
                    if (enabled &&
                        (widget.showKnob ||
                            _hovered ||
                            _focused ||
                            _dragging != null))
                      Positioned(
                        left: width * value - knob / 2,
                        child: Container(
                          width: knob,
                          height: knob,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                            border: _focused
                                ? Border.all(
                                    color: palette.accent,
                                    width: 2,
                                    strokeAlign: BorderSide.strokeAlignOutside,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StepIntent extends Intent {
  const _StepIntent(this.direction);

  final int direction;
}

/// A keyboard key, as in the search field and the shortcut list.
class KeyCap extends StatelessWidget {
  const KeyCap(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: palette.dim,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: DeskText.small.copyWith(
            color: palette.text,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// The small label on the accent or raised fill: counts and codecs.
class DeskBadge extends StatelessWidget {
  const DeskBadge(
    this.label, {
    this.accent = false,
    this.onArt = false,
    super.key,
  });

  final String label;
  final bool accent;

  /// Over a tinted hero: a translucent fill of the text colour.
  final bool onArt;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: accent
            ? palette.accent
            : onArt
            ? palette.text.withValues(alpha: 0.14)
            : palette.raised,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: DeskText.badge.copyWith(
            color: accent ? palette.onAccent : palette.text,
          ),
        ),
      ),
    );
  }
}

/// The 22 px square tick of a checkable row. The row itself takes the
/// focus and the click, so this only draws.
class DeskCheckbox extends StatelessWidget {
  const DeskCheckbox({required this.value, super.key});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: value ? palette.accent : null,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: value ? palette.accent : palette.dim,
          width: 2,
        ),
      ),
      child: value
          ? Center(
              child: DeskIcon(
                DeskIcons.check,
                size: 14,
                color: palette.onAccent,
              ),
            )
          : null,
    );
  }
}
