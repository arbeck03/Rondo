import 'package:flutter/widgets.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

/// Draws the parts of the shared forms in another look. The desktop puts one
/// around the forms it shows; without it they look as on the phone.
abstract class FormSkin {
  const FormSkin();

  static FormSkin? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FormSkinScope>()?.skin;

  Widget header(BuildContext context, ModalFormHeader header);
  Widget field(BuildContext context, LabeledTextField field);
  Widget actions(BuildContext context, ModalFormActions actions);
}

class FormSkinScope extends InheritedWidget {
  const FormSkinScope({required this.skin, required super.child, super.key});

  final FormSkin skin;

  @override
  bool updateShouldNotify(FormSkinScope oldWidget) => skin != oldWidget.skin;
}
