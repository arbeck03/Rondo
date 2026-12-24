import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A labelled text field: a 14/500 muted label above a 54 px raised field
/// with 16 px corners. [error] shows below it in the error colour.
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

  /// A 48 px button inside the field (show password, scan).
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
    final field = BorderRadius.circular(16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: RondoText.label.copyWith(
            color: p.muted,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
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
            hintStyle: RondoText.input.copyWith(color: p.placeholder),
            isDense: true,
            filled: true,
            fillColor: p.raised,
            constraints: const BoxConstraints(minHeight: 54),
            contentPadding: const EdgeInsets.fromLTRB(16, 16, 6, 16),
            suffixIcon: trailing,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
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

/// A [RondoTextField] for a password, with an eye that shows it.
class RondoPasswordField extends StatefulWidget {
  const RondoPasswordField({
    required this.label,
    required this.controller,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  State<RondoPasswordField> createState() => _RondoPasswordFieldState();
}

class _RondoPasswordFieldState extends State<RondoPasswordField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    return RondoTextField(
      label: widget.label,
      controller: widget.controller,
      error: widget.error,
      obscureText: !_shown,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      trailing: RondoIconButton(
        icon: RondoIcons.eye,
        label: _shown ? s.hidePassword : s.showPassword,
        size: 21,
        color: _shown ? p.accent : p.muted,
        onPressed: () => setState(() => _shown = !_shown),
      ),
    );
  }
}
