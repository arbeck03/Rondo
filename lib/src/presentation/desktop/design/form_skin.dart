import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/form_skin.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

/// Shows one of the app's shared forms with the desktop's title, fields and
/// buttons. Enter in the last field presses the form's button.
class DeskFormSkin extends StatefulWidget {
  const DeskFormSkin({required this.child, super.key});

  final Widget child;

  @override
  State<DeskFormSkin> createState() => _DeskFormSkinState();
}

class _DeskFormSkinState extends State<DeskFormSkin> {
  final _skin = _DeskSkin();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return TextButtonTheme(
      data: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: palette.text,
              textStyle: DeskText.menu.copyWith(
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                decoration: TextDecoration.underline,
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? BorderSide(color: palette.accent, width: 2)
                    : null,
              ),
            ),
      ),
      child: DefaultTextStyle.merge(
        style: DeskText.menu.copyWith(fontWeight: FontWeight.w400),
        child: FormSkinScope(skin: _skin, child: widget.child),
      ),
    );
  }
}

class _DeskSkin extends FormSkin {
  VoidCallback? _submit;

  @override
  Widget header(BuildContext context, ModalFormHeader header) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            header.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DeskText.dialogTitle.copyWith(
              color: AppPalette.from(context).text,
            ),
          ),
        ),
      ),
      DeskIconButton(
        icon: DeskIcons.close,
        label: S.of(context).close,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );

  @override
  Widget field(BuildContext context, LabeledTextField field) => DeskTextField(
    label: field.label ?? S.of(context).itsAddress,
    showLabel: field.label != null,
    controller: field.controller!,
    hint: field.placeholder == field.label ? null : field.placeholder,
    obscure: field.obscureText,
    autofocus: field.autofocus,
    focusNode: field.focusNode,
    textInputAction: field.textInputAction,
    onSubmitted: field.textInputAction == TextInputAction.next
        ? null
        : (_) => _submit?.call(),
  );

  @override
  Widget actions(BuildContext context, ModalFormActions actions) {
    _submit = actions.busy ? null : actions.onSubmit;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 10,
      children: [
        PillButton(
          label: S.of(context).cancel,
          height: 44,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PillButton(
          label: actions.busy ? S.of(context).checking : actions.submitLabel,
          height: 44,
          style: PillStyle.primary,
          onPressed: actions.busy ? null : actions.onSubmit,
        ),
      ],
    );
  }
}
