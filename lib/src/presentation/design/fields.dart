import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A labelled text field: a 12/700 muted label above a 46 px raised field
/// with 12 px corners. [error] shows below it in the error colour.
class RondoTextField extends StatelessWidget {
  const RondoTextField({
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.error,
    this.trailing,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.inputFormatters,
    this.enabled = true,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? error;

  /// A 44 px button inside the field (show password, scan).
  final Widget? trailing;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final message = error;
    final field = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: RondoText.label.copyWith(color: p.muted)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onTap: onTap,
          inputFormatters: inputFormatters,
          enabled: enabled,
          autofocus: autofocus,
          style: RondoText.input.copyWith(color: p.text),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            filled: true,
            fillColor: p.raised,
            constraints: const BoxConstraints(minHeight: 46),
            contentPadding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            suffixIcon: trailing,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 44,
            ),
            border: OutlineInputBorder(
              borderRadius: field,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: field,
              borderSide: message == null
                  ? BorderSide.none
                  : BorderSide(color: p.error, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: field,
              borderSide: BorderSide(
                color: message == null ? p.accent : p.error,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: RondoText.caption.copyWith(color: p.error),
              ),
            ),
          ),
      ],
    );
  }
}
