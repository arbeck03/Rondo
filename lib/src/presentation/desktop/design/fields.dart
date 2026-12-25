import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A labelled text field: 44 tall on the raised fill, red outline on error.
class DeskTextField extends StatelessWidget {
  const DeskTextField({
    required this.label,
    required this.controller,
    this.icon,
    this.hint,
    this.obscure = false,
    this.error = false,
    this.focusNode,
    this.autofocus = false,
    this.onSubmitted,
    this.autofillHints,
    this.textInputAction,
    this.large = false,
    this.showLabel = true,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final DeskIcons? icon;
  final String? hint;
  final bool obscure;
  final bool error;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;

  /// Off where the dialog's title already names the field.
  final bool showLabel;

  /// The tall fields of the first start.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final style = DeskText.body.copyWith(
      color: palette.text,
      fontSize: large ? 17 : null,
      fontWeight: large ? FontWeight.w400 : null,
    );
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(large ? 20 : 14),
      borderSide: BorderSide(color: color, width: width),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: large ? 8 : 6,
      children: [
        if (showLabel)
          ExcludeSemantics(
            child: Text(
              label,
              style: large
                  ? DeskText.menu.copyWith(
                      fontWeight: FontWeight.w400,
                      color: palette.muted,
                    )
                  : DeskText.columnHeader.copyWith(color: palette.muted),
            ),
          ),
        SizedBox(
          height: large ? 56 : 44,
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              obscureText: obscure,
              onSubmitted: onSubmitted,
              // Enter keeps the focus here, so a fix can be typed at once.
              onEditingComplete: onSubmitted == null ? null : () {},
              autofillHints: autofillHints,
              textInputAction: textInputAction,
              style: style,
              cursorColor: palette.accent,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: style.copyWith(color: palette.muted),
                filled: true,
                fillColor: palette.raised,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: large ? 20 : 14,
                  vertical: large ? 17 : 12,
                ),
                prefixIcon: icon == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(left: 14, right: 8),
                        child: DeskIcon(icon!, size: 16, color: palette.muted),
                      ),
                prefixIconConstraints: const BoxConstraints(),
                enabledBorder: error
                    ? border(palette.error, 1.5)
                    : border(palette.raised, 1.5),
                focusedBorder: border(
                  error ? palette.error : palette.accent,
                  1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A line of red text with a warning sign, under a form.
class DeskErrorLine extends StatelessWidget {
  const DeskErrorLine(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: DeskIcon(DeskIcons.warning, size: 16, color: palette.error),
          ),
          Expanded(
            child: Text(
              message,
              style: DeskText.menu.copyWith(color: palette.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small search box in a toolbar: 36 tall on the chip fill, no label
/// above. Escape clears it.
class DeskFilterField extends StatelessWidget {
  const DeskFilterField({
    required this.hint,
    required this.controller,
    required this.onChanged,
    this.width = 280,
    this.height = 36,
    this.autofocus = false,
    this.onSubmitted,
    super.key,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final double width;
  final double height;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final style = DeskText.menu.copyWith(color: palette.text);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(height / 2),
      borderSide: BorderSide(color: color, width: 1.5),
    );
    return SizedBox(
      width: width,
      height: height,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        // Escape clears the field; in an empty one it goes on to close the
        // dialog around it.
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent ||
              event.logicalKey != LogicalKeyboardKey.escape ||
              controller.text.isEmpty) {
            return KeyEventResult.ignored;
          }
          controller.clear();
          onChanged('');
          return KeyEventResult.handled;
        },
        child: Semantics(
          label: hint,
          textField: true,
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: style,
            cursorColor: palette.accent,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: style.copyWith(color: palette.muted),
              filled: true,
              fillColor: palette.raised,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: height / 2 - 8),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 14, right: 8),
                child: DeskIcon(
                  DeskIcons.search,
                  size: 15,
                  color: palette.muted,
                ),
              ),
              prefixIconConstraints: const BoxConstraints(),
              enabledBorder: border(palette.raised),
              focusedBorder: border(palette.accent),
            ),
          ),
        ),
      ),
    );
  }
}
