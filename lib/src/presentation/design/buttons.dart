import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The accent button ("Sign in", "Yes"): 48 px full width by default,
/// 44 px when [expand] is false. Shows a spinner while [busy].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.expand = true,
    this.color,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool expand;

  /// Fill colour instead of the accent (the error colour for deletes).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final fill = color ?? p.accent;
    final fg = color == null ? p.onAccent : AppColors.readableOn(fill);
    return _RondoButton(
      label: label,
      icon: icon,
      busy: busy,
      expand: expand,
      fill: fill,
      foreground: fg,
      onPressed: busy ? null : onPressed,
    );
  }
}

/// The raised neutral button ("No", "Cancel").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return _RondoButton(
      label: label,
      icon: icon,
      busy: false,
      expand: expand,
      fill: p.raised,
      foreground: p.text,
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
    required this.fill,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final IconData? icon;
  final bool busy;
  final bool expand;
  final Color fill;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: fill,
        foregroundColor: foreground,
        disabledBackgroundColor: fill.withValues(alpha: busy ? 1 : 0.4),
        disabledForegroundColor: foreground.withValues(alpha: busy ? 1 : 0.6),
        minimumSize: Size(44, expand ? 48 : 44),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        textStyle: RondoText.button.copyWith(
          fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(label, textAlign: TextAlign.center),
                ),
              ],
            ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
