import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The one main button of a screen: the text colour with a label in the
/// background colour. 48 px high; [large] is the 56 px one of the first run.
/// Shows a spinner while [busy].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.expand = true,
    this.large = false,
    this.height,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final RondoIcons? icon;
  final bool busy;
  final bool expand;
  final bool large;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return _RondoButton(
      label: label,
      icon: icon,
      busy: busy,
      expand: expand,
      height: height ?? (large ? 56 : 48),
      fill: p.text,
      foreground: p.background,
      onPressed: busy ? null : onPressed,
    );
  }
}

/// The quiet button next to the main one ("Shuffle", "Cancel").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.expand = false,
    this.large = false,
    this.height,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final RondoIcons? icon;
  final bool busy;
  final bool expand;
  final bool large;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return _RondoButton(
      label: label,
      icon: icon,
      busy: busy,
      expand: expand,
      height: height ?? (large ? 56 : 48),
      fill: p.raised,
      foreground: p.text,
      onPressed: busy ? null : onPressed,
    );
  }
}

/// A button that removes something: a label in the error colour inside a
/// thin outline, never a filled one.
class DestructiveButton extends StatelessWidget {
  const DestructiveButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.height = 48,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final RondoIcons? icon;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return _RondoButton(
      label: label,
      icon: icon,
      busy: false,
      expand: expand,
      height: height,
      fill: Colors.transparent,
      foreground: p.error,
      outline: p.errorOutline,
      onPressed: onPressed,
    );
  }
}

class _RondoButton extends StatelessWidget {
  const _RondoButton({
    required this.label,
    required this.icon,
    required this.busy,
    required this.expand,
    required this.height,
    required this.fill,
    required this.foreground,
    required this.onPressed,
    this.outline,
  });

  final String label;
  final RondoIcons? icon;
  final bool busy;
  final bool expand;
  final double height;
  final Color fill;
  final Color foreground;
  final Color? outline;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final border = outline;
    final glyph = icon;
    final solid = glyph?.filled ?? false;
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: fill,
        foregroundColor: foreground,
        disabledBackgroundColor: fill.withValues(
          alpha: fill.a * (busy ? 1 : 0.4),
        ),
        disabledForegroundColor: foreground.withValues(alpha: busy ? 1 : 0.6),
        minimumSize: Size(48, height),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.symmetric(
          horizontal: expand ? 12 : 22,
          vertical: 6,
        ),
        textStyle: RondoText.button.copyWith(
          fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
        ),
        side: border == null
            ? BorderSide.none
            : BorderSide(color: border, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
      child: busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: foreground,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (glyph != null) ...[
                  RondoIcon(
                    glyph,
                    size: solid ? 18 : 20,
                    stroke: solid ? null : 2,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// The main button and the one beside it. Under each other when the letters
/// are too large for half a phone.
class ButtonPair extends StatelessWidget {
  const ButtonPair({required this.first, required this.second, super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(16) > 24) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [first, second],
      );
    }
    return Row(
      spacing: 10,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
  }
}

/// A 48 px icon button: no fill, 24 px icon, always with a spoken label.
class RondoIconButton extends StatelessWidget {
  const RondoIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = 24,
    this.stroke,
    this.color,
    this.box = 48,
    super.key,
  });

  final RondoIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final double size;
  final double? stroke;

  /// The text colour when null.
  final Color? color;
  final double box;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppPalette.from(context).text;
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: box, height: box),
      style: IconButton.styleFrom(
        minimumSize: Size.square(box),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: RondoIcon(
        icon,
        size: size,
        stroke: stroke,
        color: onPressed == null ? tint.withValues(alpha: 0.4) : tint,
      ),
    );
  }
}
